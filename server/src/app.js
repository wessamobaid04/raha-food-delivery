import { createServer } from 'node:http';
import { timingSafeEqual } from 'node:crypto';

import { ADMIN_HTML } from './admin_page.js';
import { DUMMY_HASH, hashPassword, verifyPassword } from './passwords.js';

const MAX_BODY_BYTES = 10 * 1024;
const PHONE = /^\+[1-9]\d{6,14}$/; // E.164
const EMAIL = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;
const ADMIN_REALM = 'Basic realm="Raha admin"';

class HttpError extends Error {
  constructor(status, code, message, headers) {
    super(message);
    this.status = status;
    this.code = code;
    this.headers = headers;
  }
}

/** Allows a handful of sign-in attempts per address, then asks to wait. */
function createRateLimiter({ limit, windowMs }) {
  const hits = new Map();
  return (key) => {
    const now = Date.now();
    const recent = (hits.get(key) ?? []).filter((t) => now - t < windowMs);
    recent.push(now);
    hits.set(key, recent);
    if (hits.size > 10_000) hits.clear();
    return recent.length <= limit;
  };
}

async function readJson(req) {
  let size = 0;
  const chunks = [];
  for await (const chunk of req) {
    size += chunk.length;
    if (size > MAX_BODY_BYTES) {
      throw new HttpError(413, 'invalid_input', 'Request body is too large.');
    }
    chunks.push(chunk);
  }
  try {
    const data = JSON.parse(Buffer.concat(chunks).toString('utf8') || '{}');
    if (data === null || typeof data !== 'object' || Array.isArray(data)) {
      throw new Error('not an object');
    }
    return data;
  } catch {
    throw new HttpError(400, 'invalid_input', 'Request body must be JSON.');
  }
}

const text = (value) => (typeof value === 'string' ? value.trim() : '');

const publicUser = (row) => ({
  id: row.id,
  name: row.name,
  phone: row.phone,
  email: row.email ?? null,
});

/** Constant-time string compare that also hides the expected length. */
function safeEqual(actual, expected) {
  const a = Buffer.from(String(actual));
  const b = Buffer.from(String(expected));
  if (a.length !== b.length) {
    timingSafeEqual(a, a); // keep the timing close to a real comparison
    return false;
  }
  return timingSafeEqual(a, b);
}

function requireAdmin(req, credentials) {
  if (!credentials) {
    throw new HttpError(503, 'admin_disabled', 'The admin dashboard is not configured.');
  }
  const header = req.headers['authorization'] ?? '';
  const match = /^Basic\s+(.+)$/.exec(header);
  const decoded = match ? Buffer.from(match[1], 'base64').toString('utf8') : '';
  const sep = decoded.indexOf(':');
  const user = sep === -1 ? decoded : decoded.slice(0, sep);
  const pass = sep === -1 ? '' : decoded.slice(sep + 1);
  if (!safeEqual(user, credentials.username) || !safeEqual(pass, credentials.password)) {
    throw new HttpError(401, 'unauthorized', 'Sign in to the admin dashboard.', {
      'WWW-Authenticate': ADMIN_REALM,
    });
  }
}

/**
 * Builds the HTTP server around a database from `openDatabase`.
 * Kept separate from `server.js` so tests can run it on a random port.
 */
export function createApp(db, { loginLimit = 10, adminCredentials } = {}) {
  const allowLogin = createRateLimiter({
    limit: loginLimit,
    windowMs: 5 * 60 * 1000,
  });

  async function register(req) {
    const body = await readJson(req);
    const name = text(body.name);
    const phone = text(body.phone);
    const email = text(body.email).toLowerCase() || null;
    const password = typeof body.password === 'string' ? body.password : '';

    if (name.length < 2 || name.length > 80) {
      throw new HttpError(400, 'invalid_input', 'Enter your full name.');
    }
    if (!PHONE.test(phone)) {
      throw new HttpError(400, 'invalid_phone', 'Enter a valid phone number.');
    }
    if (email && (!EMAIL.test(email) || email.length > 254)) {
      throw new HttpError(400, 'invalid_input', 'Enter a valid email.');
    }
    if (password.length < 6 || password.length > 200) {
      throw new HttpError(
        400,
        'invalid_input',
        'The password needs at least 6 characters.',
      );
    }
    if (db.findByPhone(phone)) {
      throw new HttpError(
        409,
        'phone_taken',
        'This phone number already has an account.',
      );
    }
    if (email && db.findByEmail(email)) {
      throw new HttpError(
        409,
        'email_taken',
        'This email already has an account.',
      );
    }

    const user = db.createUser({
      name,
      phone,
      email,
      passwordHash: await hashPassword(password),
    });
    return [201, { user: publicUser(user) }];
  }

  async function login(req) {
    const address = req.socket.remoteAddress ?? 'unknown';
    if (!allowLogin(address)) {
      throw new HttpError(
        429,
        'rate_limited',
        'Too many attempts. Try again in a few minutes.',
      );
    }
    const body = await readJson(req);
    // `identifier` is a phone number or an email; `email` is accepted for
    // older app versions.
    const identifier = text(body.identifier) || text(body.email);
    const password = typeof body.password === 'string' ? body.password : '';

    const row = identifier.includes('@')
      ? db.findByEmail(identifier.toLowerCase())
      : db.findByPhone(identifier);
    const matches = await verifyPassword(
      password,
      row?.password_hash ?? DUMMY_HASH,
    );
    if (!row || !matches) {
      // One message for both cases, so nobody can probe which numbers exist.
      throw new HttpError(
        401,
        'invalid_credentials',
        'The phone number, email or password is incorrect.',
      );
    }
    return [200, { user: publicUser(row) }];
  }

  async function adminPage(req) {
    requireAdmin(req, adminCredentials);
    return [200, ADMIN_HTML];
  }

  async function adminUsers(req) {
    requireAdmin(req, adminCredentials);
    const url = new URL(req.url, 'http://localhost');
    const q = (url.searchParams.get('q') ?? '').trim().slice(0, 100);
    const limit = Math.min(
      Math.max(parseInt(url.searchParams.get('limit') ?? '25', 10) || 25, 1),
      100,
    );
    const offset = Math.max(
      parseInt(url.searchParams.get('offset') ?? '0', 10) || 0,
      0,
    );
    return [
      200,
      {
        users: db.searchUsers({ q, limit, offset }),
        total: db.countUsers({ q }),
        stats: db.stats(),
      },
    ];
  }

  const routes = {
    'POST /api/user/register': register,
    'POST /api/user/login': login,
    'GET /api/health': async () => [200, { ok: true }],
    'GET /admin': adminPage,
    'GET /api/admin/users': adminUsers,
  };

  return createServer(async (req, res) => {
    const send = (status, payload, headers = {}) => {
      const isHtml = typeof payload === 'string';
      res.writeHead(status, {
        'Content-Type': isHtml
          ? 'text/html; charset=utf-8'
          : 'application/json; charset=utf-8',
        // The web build of the app runs on another origin during development.
        // No cookies are used, so any origin may call the API.
        'Access-Control-Allow-Origin': '*',
        'Access-Control-Allow-Headers': 'Content-Type, Accept, Authorization',
        'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
        ...headers,
      });
      res.end(
        payload === undefined ? '' : isHtml ? payload : JSON.stringify(payload),
      );
    };

    try {
      if (req.method === 'OPTIONS') return send(204);
      const path = new URL(req.url, 'http://localhost').pathname;
      const handler = routes[`${req.method} ${path}`];
      if (!handler) throw new HttpError(404, 'not_found', 'Not found.');
      const [status, payload] = await handler(req);
      send(status, payload);
    } catch (error) {
      if (error instanceof HttpError) {
        send(error.status, { code: error.code, msg: error.message }, error.headers);
      } else {
        console.error(error);
        send(500, { code: 'server_error', msg: 'Something went wrong.' });
      }
    }
  });
}
