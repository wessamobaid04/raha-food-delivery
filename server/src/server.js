import { fileURLToPath } from 'node:url';

import { createApp } from './app.js';
import { loadAdminCredentials } from './admin_credentials.js';
import { openDatabase } from './db.js';

const port = Number(process.env.PORT ?? 5000);
const databasePath =
  process.env.DATABASE_PATH ??
  fileURLToPath(new URL('../data/raha.sqlite', import.meta.url));
const adminCredentialsPath = fileURLToPath(
  new URL('../data/admin-credentials.json', import.meta.url),
);

const db = openDatabase(databasePath);
const adminCredentials = loadAdminCredentials(adminCredentialsPath);
const server = createApp(db, { adminCredentials });

// 0.0.0.0 so the Android emulator (10.0.2.2) and phones on the same Wi-Fi
// can reach the server, not only this computer.
server.listen(port, '0.0.0.0', () => {
  console.log(`Raha server listening on http://localhost:${port}`);
  console.log(`Accounts database: ${databasePath}`);
  console.log('');
  console.log(`Admin dashboard: http://localhost:${port}/admin`);
  console.log(`  user: ${adminCredentials.username}`);
  console.log(`  pass: ${adminCredentials.password}`);
  console.log(
    `  (saved in ${adminCredentialsPath}; delete that file for a new password)`,
  );
});

function shutdown() {
  server.close(() => {
    db.close();
    process.exit(0);
  });
}
process.on('SIGINT', shutdown);
process.on('SIGTERM', shutdown);
