// Prints every registered account (without password hashes).
// Usage: npm run users
import { fileURLToPath } from 'node:url';

import { openDatabase } from './db.js';

const databasePath =
  process.env.DATABASE_PATH ??
  fileURLToPath(new URL('../data/raha.sqlite', import.meta.url));

const db = openDatabase(databasePath);
const users = db.listUsers();
db.close();

if (users.length === 0) {
  console.log('No accounts yet.');
} else {
  console.table(users);
}
