import { mkdirSync } from 'node:fs';
import { dirname } from 'node:path';
import { DatabaseSync } from 'node:sqlite';

/**
 * Opens (and creates if needed) the accounts database.
 * Pass ':memory:' for a throwaway database in tests.
 */
export function openDatabase(path) {
  if (path !== ':memory:') mkdirSync(dirname(path), { recursive: true });
  const db = new DatabaseSync(path);
  db.exec(`
    PRAGMA journal_mode = WAL;
    CREATE TABLE IF NOT EXISTS users (
      id            INTEGER PRIMARY KEY AUTOINCREMENT,
      name          TEXT NOT NULL,
      phone         TEXT NOT NULL UNIQUE,
      email         TEXT UNIQUE,
      password_hash TEXT NOT NULL,
      created_at    TEXT NOT NULL DEFAULT (datetime('now'))
    );
  `);

  const insert = db.prepare(
    'INSERT INTO users (name, phone, email, password_hash) VALUES (?, ?, ?, ?)',
  );
  const byPhone = db.prepare('SELECT * FROM users WHERE phone = ?');
  const byEmail = db.prepare('SELECT * FROM users WHERE email = ?');
  const all = db.prepare(
    'SELECT id, name, phone, email, created_at FROM users ORDER BY id',
  );
  const search = db.prepare(`
    SELECT id, name, phone, email, created_at FROM users
    WHERE name LIKE ? OR phone LIKE ? OR email LIKE ?
    ORDER BY id DESC
    LIMIT ? OFFSET ?
  `);
  const countMatching = db.prepare(`
    SELECT COUNT(*) AS count FROM users
    WHERE name LIKE ? OR phone LIKE ? OR email LIKE ?
  `);
  const countAll = db.prepare('SELECT COUNT(*) AS count FROM users');
  const countToday = db.prepare(
    "SELECT COUNT(*) AS count FROM users WHERE date(created_at) = date('now')",
  );

  return {
    createUser({ name, phone, email, passwordHash }) {
      const result = insert.run(name, phone, email, passwordHash);
      return { id: Number(result.lastInsertRowid), name, phone, email };
    },
    findByPhone: (phone) => byPhone.get(phone),
    findByEmail: (email) => byEmail.get(email),
    listUsers: () => all.all(),
    /** Accounts matching `q` against name, phone or email, newest first. */
    searchUsers({ q, limit, offset }) {
      const like = `%${q}%`;
      return search.all(like, like, like, limit, offset);
    },
    countUsers({ q }) {
      const like = `%${q}%`;
      return countMatching.get(like, like, like).count;
    },
    stats: () => ({
      total: countAll.get().count,
      today: countToday.get().count,
    }),
    close: () => db.close(),
  };
}
