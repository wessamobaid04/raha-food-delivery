# Raha (راحه)

An Arabic-first food and coffee delivery app for Damascus, built with Flutter, with a small Node.js server for user accounts. Right-to-left by default, with English as a second language and light and dark themes.

[النسخة العربية](README.ar.md)

| Login | Home | Store |
| --- | --- | --- |
| ![Login screen](docs/screenshots/login.png) | ![Home screen](docs/screenshots/home.png) | ![Store screen](docs/screenshots/store.png) |

## Features

- Browse stores by category and search in Arabic (letter forms and diacritics are normalised)
- Cart, checkout, order history, and cancelling an order or changing its address while it is being prepared
- Sign up and sign in with a phone number or email, or continue as a guest
- Admin page that lists registered accounts

## Stack

- **App:** Flutter, Dart, `InheritedWidget` + `ChangeNotifier` state, Flutter localization (ARB files)
- **Server:** Node.js with no external packages (`node:http`, `node:sqlite`, scrypt password hashing)
- **Tests:** 23 app tests and 12 server tests

## Run it

Server (Node.js 22.13 or newer):

```bash
cd server
npm start
```

App:

```bash
flutter pub get
flutter run
```

The app looks for the server at `http://10.0.2.2:5000` on the Android emulator and `http://127.0.0.1:5000` elsewhere. On a real device, pass your computer's address:

```bash
flutter run --dart-define=API_BASE_URL=http://<your-ip>:5000
```

Guest mode works without the server. The admin page is at `http://localhost:5000/admin`; its password is generated on first run and printed by the server.

## Tests

```bash
flutter test
cd server && npm test
```

## Status

In development. Stores, menus and prices are sample data inside the app, orders are saved on the device only, and order status is estimated from elapsed time.
