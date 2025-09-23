# ManaFlow – Monthly Balanced Diet Calendar (Flutter + Laravel)

ManaFlow is a Flutter mobile and web app backed by a Laravel API that serves a balanced 30‑day meal schedule with spiritual detox days. It includes time‑aware logic so “Today’s Meal” returns breakfast, lunch, or dinner depending on current time, plus in‑app recipe editing with secure backend upsert.

- Breakfast → before 11:00
- Lunch → 11:00–16:00
- Dinner → after 16:00

---

## Screenshots

> From the Flutter app: Month view (horizontal dots), Day view (rich appointments), and Today screen.

<p align="center">
  <img src="manaflow_app/app_images/Screenshot 2025-09-22 at 21.42.12.png" alt="Month view" width="260"/>
  <img src="manaflow_app/app_images/Screenshot 2025-09-22 at 21.42.33.png" alt="Day view" width="260"/>
  <img src="manaflow_app/app_images/Screenshot 2025-09-22 at 21.42.45.png" alt="Today screen 1" width="260"/>
  <img src="manaflow_app/app_images/Screenshot 2025-09-22 at 21.42.54.png" alt="Today screen 2" width="260"/>
  
</p>

---

## Repository Structure
- `manaflow_app/` – Flutter app (Android, iOS, Web)
- `manaflow_backend/` – Laravel API with SQLite dev DB and seeders

---

## Prerequisites
- Flutter 3.35+ and Dart 3.9+
- PHP 8.2+ and Composer 2.6+
- macOS/Windows/Linux; Chrome for Flutter web

Optional:
- Android Studio / Xcode for running mobile targets

---

## Quick Start

### 1) Backend (Laravel API)

From `manaflow_backend/`:

```bash
composer install
php -r "file_exists('database/database.sqlite') || touch('database/database.sqlite');"
php artisan migrate --force
php artisan db:seed --force
php artisan serve
```

API base URL (dev): `http://127.0.0.1:8000`

Auth (for POST upserts): set a token in `.env` and use it when calling from the app

```env
# manaflow_backend/.env
API_TOKEN=REPLACE_WITH_A_STRONG_TOKEN
```

Clear caches after editing `.env`:

```bash
php artisan config:clear && php artisan route:clear && php artisan cache:clear && php artisan optimize:clear
```

CORS: Development CORS is enabled via `App\\Http\\Middleware\\Cors` registered in `bootstrap/app.php` for the `api` group.

Smoke test:
```bash
curl http://127.0.0.1:8000/api/today | jq
```

### 2) Frontend (Flutter Web/Mobile)

From `manaflow_app/`:

```bash
flutter pub get
flutter run -d chrome \
  --dart-define=API_BASE=http://127.0.0.1:8000/api \
  --dart-define=API_TOKEN=$API_TOKEN
```

Update the API base in `manaflow_app/lib/main.dart` when running on different environments:
- Android emulator: `http://10.0.2.2:8000/api`
- iOS simulator: `http://127.0.0.1:8000/api`
- Physical device (same Wi‑Fi): `http://<your-Mac-LAN-IP>:8000/api`
- Web (same machine): `http://127.0.0.1:8000/api`

The app shows a “Today’s Meal” button that calls the backend and displays: title, ingredients, steps, and detox badge.

#### Environment configuration (recommended)

Rather than committing production URLs, the app reads API settings from `--dart-define`:

```bash
# Local
flutter run --dart-define=API_BASE=http://127.0.0.1:8000/api

# Staging/Production (example)
flutter build apk --release \
  --dart-define=API_BASE=https://your_domain/api \
  --dart-define=API_TOKEN=$API_TOKEN
```

Default `API_BASE` and `API_TOKEN` can be supplied via `--dart-define`. See `manaflow_app/lib/Constants.dart`.

---

## API Reference

Base URL: `http://<host>:8000`

- GET `/api/today`
  - Description: Time‑aware meal for the current day and timeframe.
  - Response 200:
    ```json
    {
      "day_number": 1,
      "label": "Week 1 - Day 1 (Mon)",
      "type": "breakfast",
      "meal": {
        "id": 1,
        "meal_day_id": 1,
        "type": "breakfast",
        "title": "Porridge + Tea + Avocado",
        "ingredients": ["porridge", "tea", "avocado"],
        "steps": "...",
        "is_detox": false,
        "created_at": "...",
        "updated_at": "..."
      }
    }
    ```

- GET `/api/days`
  - Description: List all 30 days with their meals.

- GET `/api/days/{day}`
  - Params: `day` = 1..30

- GET `/api/week/{week}`
  - Params: `week` = 1..5 (week 5 has days 29–30)

- POST `/api/meals/import-one` (protected via Bearer token)
  - Auth: `Authorization: Bearer $API_TOKEN`
  - Body: `{ "date": "YYYY-MM-DD", "type": "breakfast|lunch|dinner", "title": "...", "is_detox": false, "ingredients": ["..."], "steps": "..." }`
  - Upserts a single meal (by computed `meal_day_id` + `type`).

- POST `/api/meals/import` (protected via Bearer token)
  - Auth: `Authorization: Bearer $API_TOKEN`
  - Body: `{ "items": [ {date, type, title, is_detox, ingredients, steps}, ... ] }`
  - Bulk upsert. Returns per‑item status.

---

## Implementation Details

-- Laravel
  - Models: `MealDay`, `Meal`
  - Migrations: `meal_days`, `meals`
  - Seeders: `MealSeeder` populates all 30 days × (breakfast, lunch, dinner) and marks detox breakfasts on Days 16, 24, 30.
  - Routes: `routes/api.php` wires endpoints as closures. `GET /api/days`, `GET /api/today`, and `POST /api/meals/*` for upsert.
  - Auth: POST routes check `Authorization: Bearer $API_TOKEN` against `.env`.
  - CORS: `app/Http/Middleware/Cors.php` appended to the `api` group via `bootstrap/app.php`.

- Flutter
  - `lib/main.dart` renders the UI and calls the API with `http`.
  - `lib/services/sync_repository.dart` implements offline‑first caching, GET `/days`, GET `/today`, and POST import for in‑app editing.
  - Time‑aware logic is server‑side; the app simply calls the endpoint.

---

## Tech Stack & Dependencies (shout‑outs)

- **Flutter** (Material 3)
- **syncfusion_flutter_calendar** – calendar UI (month/day views, appointments)
- **hive_flutter** – lightweight local storage for offline cache
- **http** – REST client
- **Laravel** – backend framework
- **Carbon** – date/time handling for time‑aware meal selection
- **MySQL/MariaDB** (prod) / **SQLite** (dev) – data storage
- Optional: **fruitcake/laravel-cors** (or built‑in CORS config) for web

---

---

## Troubleshooting

- If Flutter web cannot call the API due to CORS:
  - Ensure `php artisan serve` is running on `http://127.0.0.1:8000`.
  - Confirm the `Cors` middleware is registered in `bootstrap/app.php` under the `api` group.

- If running on mobile and requests fail:
  - Use the correct base URL per environment (see Quick Start).
  - Ensure device/emulator can reach your host (firewall, LAN IP).

- To reset the database:
  ```bash
  php artisan migrate:fresh --seed
  ```

---

## Roadmap (Phase 2)
- Monthly calendar view with week navigation
- Shopping list generator (weekly)
- Spiritual & wellness quotes/scripture
- Customization (swap meals, dietary prefs)
- Notifications & reminders (incl. detox alerts)
- Per‑date overrides table (optional) to preserve base 30‑day plan while allowing user customizations

---

## License
Proprietary – ManaFlow by request.
