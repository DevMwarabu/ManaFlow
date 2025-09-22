# ManaFlow – Monthly Balanced Diet Calendar (Flutter + Laravel)

ManaFlow is a Flutter mobile and web app backed by a Laravel API that serves a balanced 30‑day meal schedule with spiritual detox days. It includes time‑aware logic so “Today’s Meal” returns breakfast, lunch, or dinner depending on current time.

- Breakfast → before 11:00
- Lunch → 11:00–16:00
- Dinner → after 16:00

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

CORS: Development CORS is enabled via `App\\Http\\Middleware\\Cors` registered in `bootstrap/app.php` for the `api` group.

Smoke test:
```bash
curl http://127.0.0.1:8000/api/today | jq
```

### 2) Frontend (Flutter Web/Mobile)

From `manaflow_app/`:

```bash
flutter pub get
flutter run -d chrome
```

Update the API base in `manaflow_app/lib/main.dart` when running on different environments:
- Android emulator: `http://10.0.2.2:8000/api`
- iOS simulator: `http://127.0.0.1:8000/api`
- Physical device (same Wi‑Fi): `http://<your-Mac-LAN-IP>:8000/api`
- Web (same machine): `http://127.0.0.1:8000/api`

The app shows a “Today’s Meal” button that calls the backend and displays: title, ingredients, steps, and detox badge.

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

---

## Implementation Details

- Laravel
  - Models: `MealDay`, `Meal`
  - Migrations: `meal_days`, `meals`
  - Seeders: `MealSeeder` populates all 30 days × (breakfast, lunch, dinner) and marks detox breakfasts on Days 16, 24, 30.
  - Controller: `Api/MealController` implements endpoints and time‑aware selection.
  - Routes: `routes/api.php` wires the endpoints.
  - CORS: `app/Http/Middleware/Cors.php` appended to the `api` group via `bootstrap/app.php`.

- Flutter
  - `lib/main.dart` renders the UI and calls `GET /api/today` with the `http` package.
  - Time‑aware logic is server‑side; the app simply calls the endpoint.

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

---

## License
Proprietary – ManaFlow by request.
