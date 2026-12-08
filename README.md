# Soprano Burger

Ordering site for Soprano Burger, a burger restaurant in Egypt. Built with Flutter Web, in Arabic and English with full RTL support.

**Live demo:** https://hussienelmorsy.github.io/soprano_burger/

The demo has no backend attached, so it shows the saved menu ("Showing a saved menu for now") and orders still open WhatsApp.

## Screenshots

Taken from the live demo at 390x844 (iPhone 12/13 size).

| Menu | Cart | Order | Owner login |
| --- | --- | --- | --- |
| ![Menu](docs/screenshots/menu.png) | ![Cart](docs/screenshots/cart.png) | ![Order](docs/screenshots/order.png) | ![Owner login](docs/screenshots/admin.png) |

The owner login is the admin entry point. The panel behind it needs the backend running, so the public demo stops at the sign-in screen.

## Features

- Menu, offers and categories loaded from the API, with a saved fallback menu when the API is unreachable
- Cart with quantities and customer details, and a delivery address taken from browser geolocation plus reverse geocoding
- The order reaches the restaurant as a formatted WhatsApp message; there is no online payment
- Owner admin page at `/admin`: email and password login, then create, edit and delete products and offers
- Arabic and English with RTL switching
- Responsive layout for phone and desktop

## Stack

Flutter (Dart SDK ^3.9), with `dio` for HTTP and `url_launcher` for WhatsApp and phone links. Browser geolocation is reached through a conditional import (`dart:html` on web). State is plain `StatefulWidget` plus an `InheritedWidget` for language, with no state-management package.

`backend/` is a small Node 18 API with no dependencies: `node:http`, a JSON file store in `backend/data/database.json`, and HMAC-signed bearer tokens.

## Run locally

```bash
flutter pub get
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8080
```

Without `--dart-define=API_BASE_URL` the app runs on its saved menu.

Backend:

```bash
cd backend
cp .env.example .env   # set OWNER_EMAIL, OWNER_PASSWORD and JWT_SECRET
npm start
```

## Tests

```bash
flutter test
```

## Project layout

```
lib/core/            theme, network config, localization, breakpoints
lib/features/home/   menu, cart, order draft, delivery location
lib/features/admin/  owner login and content management
backend/             Node API, env example, JSON data file
.github/workflows/   build and deploy to GitHub Pages
```

## Deployment

A push to `main` runs the workflow: `flutter pub get`, `flutter analyze --no-fatal-infos`, `flutter test`, then `flutter build web --release --base-href /soprano_burger/` and publishes `build/web` to GitHub Pages.

## Security note

Admin access is only as strong as the backend. `OWNER_PASSWORD` and `JWT_SECRET` come from the environment and fall back to placeholder values in the code, so both must be set before running it in public. The login route has no rate limiting, and the token is an HMAC-signed value rather than a standard JWT.
