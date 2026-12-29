import { randomBytes } from 'node:crypto';
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { dirname } from 'node:path';

// Excludes visually ambiguous characters (0/O, 1/l/I).
const ALPHABET = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789';

function randomPassword(length = 14) {
  const bytes = randomBytes(length);
  let out = '';
  for (let i = 0; i < length; i++) out += ALPHABET[bytes[i] % ALPHABET.length];
  return out;
}

/**
 * Loads the admin dashboard's username and password. The first run
 * generates a random password and saves it next to the database; later
 * runs reuse it, so the dashboard keeps working across restarts without a
 * password hard-coded into the source.
 *
 * `ADMIN_PASSWORD` (and optionally `ADMIN_USER`) override the saved value,
 * for a deployed server.
 */
export function loadAdminCredentials(path) {
  let credentials;
  if (existsSync(path)) {
    credentials = JSON.parse(readFileSync(path, 'utf8'));
  } else {
    credentials = { username: 'admin', password: randomPassword() };
    mkdirSync(dirname(path), { recursive: true });
    writeFileSync(path, JSON.stringify(credentials, null, 2) + '\n', {
      mode: 0o600,
    });
  }
  if (process.env.ADMIN_PASSWORD) {
    credentials = {
      username: process.env.ADMIN_USER ?? credentials.username,
      password: process.env.ADMIN_PASSWORD,
    };
  }
  return credentials;
}
