import assert from 'node:assert/strict';
import { after, before, test } from 'node:test';

import { createApp } from '../src/app.js';
import { openDatabase } from '../src/db.js';

let server;
let base;
let db;

const adminCredentials = { username: 'admin', password: 'test-admin-pass' };
const adminAuthHeader =
  'Basic ' +
  Buffer.from(`${adminCredentials.username}:${adminCredentials.password}`).toString(
    'base64',
  );

before(async () => {
  db = openDatabase(':memory:');
  server = createApp(db, { loginLimit: 6, adminCredentials });
  await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
  base = `http://127.0.0.1:${server.address().port}`;
});

after(() => {
  server.close();
  db.close();
});

const post = async (path, body) => {
  const response = await fetch(base + path, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(body),
  });
  return { status: response.status, data: await response.json() };
};

const account = {
  name: 'وسام الدين',
  phone: '+963912345678',
  email: 'Wessam@Example.com',
  password: 'secret1',
};

test('registers an account and never returns the password', async () => {
  const { status, data } = await post('/api/user/register', account);
  assert.equal(status, 201);
  assert.equal(data.user.name, 'وسام الدين');
  assert.equal(data.user.phone, '+963912345678');
  assert.equal(data.user.email, 'wessam@example.com');
  assert.equal(JSON.stringify(data).includes('secret1'), false);
  assert.equal(JSON.stringify(data).includes('password'), false);
});

test('stores a hash, not the password', () => {
  const row = db.findByPhone('+963912345678');
  assert.ok(row.password_hash.startsWith('scrypt$'));
  assert.equal(row.password_hash.includes('secret1'), false);
});

test('rejects a phone number or email that is already registered', async () => {
  const samePhone = await post('/api/user/register', {
    ...account,
    email: 'other@example.com',
  });
  assert.equal(samePhone.status, 409);
  assert.equal(samePhone.data.code, 'phone_taken');

  const sameEmail = await post('/api/user/register', {
    ...account,
    phone: '+963955555555',
  });
  assert.equal(sameEmail.status, 409);
  assert.equal(sameEmail.data.code, 'email_taken');
});

test('email is optional; phone must be international', async () => {
  const noEmail = await post('/api/user/register', {
    name: 'Guest Two',
    phone: '+201001234567',
    password: 'secret1',
  });
  assert.equal(noEmail.status, 201);
  assert.equal(noEmail.data.user.email, null);

  const localPhone = await post('/api/user/register', {
    name: 'Guest Three',
    phone: '0912345678',
    password: 'secret1',
  });
  assert.equal(localPhone.status, 400);
  assert.equal(localPhone.data.code, 'invalid_phone');
});

test('signs in with phone or with email', async () => {
  const byPhone = await post('/api/user/login', {
    identifier: '+963912345678',
    password: 'secret1',
  });
  assert.equal(byPhone.status, 200);
  assert.equal(byPhone.data.user.name, 'وسام الدين');

  const byEmail = await post('/api/user/login', {
    identifier: 'WESSAM@example.com',
    password: 'secret1',
  });
  assert.equal(byEmail.status, 200);
});

test('wrong password and unknown account give the same answer', async () => {
  const wrong = await post('/api/user/login', {
    identifier: '+963912345678',
    password: 'nope-nope',
  });
  const unknown = await post('/api/user/login', {
    identifier: '+963900000000',
    password: 'secret1',
  });
  assert.equal(wrong.status, 401);
  assert.deepEqual(wrong.data, unknown.data);
});

test('too many sign-in attempts are slowed down', async () => {
  let last;
  for (let i = 0; i < 6; i++) {
    last = await post('/api/user/login', {
      identifier: '+963912345678',
      password: 'bad',
    });
  }
  assert.equal(last.status, 429);
  assert.equal(last.data.code, 'rate_limited');
});

test('the admin dashboard refuses a request with no credentials', async () => {
  const page = await fetch(base + '/admin');
  assert.equal(page.status, 401);
  assert.match(page.headers.get('www-authenticate') ?? '', /^Basic/);

  const api = await fetch(base + '/api/admin/users');
  assert.equal(api.status, 401);
});

test('the admin dashboard refuses the wrong password', async () => {
  const bad = 'Basic ' + Buffer.from('admin:wrong').toString('base64');
  const res = await fetch(base + '/api/admin/users', {
    headers: { Authorization: bad },
  });
  assert.equal(res.status, 401);
});

test('the admin API lists accounts once signed in', async () => {
  const res = await fetch(base + '/api/admin/users', {
    headers: { Authorization: adminAuthHeader },
  });
  assert.equal(res.status, 200);
  const data = await res.json();
  assert.ok(data.total >= 1);
  assert.ok(data.stats.total === data.total || data.stats.total >= data.total);
  assert.ok(data.users.some((u) => u.phone === '+963912345678'));
  // The password hash never leaves the server.
  assert.equal(JSON.stringify(data).includes('scrypt$'), false);
});

test('the admin API filters by search text', async () => {
  const res = await fetch(base + '/api/admin/users?q=963912', {
    headers: { Authorization: adminAuthHeader },
  });
  const data = await res.json();
  assert.equal(data.total, 1);
  assert.equal(data.users[0].phone, '+963912345678');
});

test('the admin page itself loads once signed in', async () => {
  const res = await fetch(base + '/admin', {
    headers: { Authorization: adminAuthHeader },
  });
  assert.equal(res.status, 200);
  assert.match(res.headers.get('content-type') ?? '', /text\/html/);
  const html = await res.text();
  assert.match(html, /لوحة تحكم راحه/);
});
