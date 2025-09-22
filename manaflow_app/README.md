# ManaFlow App (Flutter)

ManaFlow is a Flutter app that displays a time‑aware daily meal and a calendar of meals synced from a backend (Laravel). The calendar opens a bottom sheet for any tapped date, listing all meals for that day with the current meal highlighted. The plan repeats cyclically across the year.

## Features

- Calendar (Syncfusion) in Monthly view with:
  - Tap to open a bottom sheet for the date (works even if there are no meals)
  - Shows all meals for the tapped date; today’s current meal appears at the top and is highlighted
  - Hover effects and icons for appointment chips
  - Dots in month cells to indicate available meals
  - Auto-populate visible month (and any month you navigate to) from the backend
  - Plan repeats across the year using a 30‑day cycle
- Today tab:
  - Fetches today’s meal from the backend and stores it to local Hive history
  - Recent past meals list (last 5), with type‑aware times
- Light, clean theme using Roboto

## Screenshots

> The images below are located in `manaflow_app/app_images/`.

| Calendar | Bottom Sheet | Today | More |
|---|---|---|---|
| ![Calendar](app_images/Screenshot%202025-09-22%20at%2021.42.12.png) | ![BottomSheet](app_images/Screenshot%202025-09-22%20at%2021.42.33.png) | ![Today](app_images/Screenshot%202025-09-22%20at%2021.42.45.png) | ![More](app_images/Screenshot%202025-09-22%20at%2021.42.54.png) |

## Project Structure

- `lib/main.dart` — App entry, light theme, Today tab, and navigation
- `lib/screens/calendar_screen.dart` — Calendar UI and bottom sheet
- `lib/models/meal_entry.dart` — Hive model for meal entries
- `lib/Constants.dart` — UI constants (colors, paddings, etc.)

## Local Development

1. Prerequisites:
   - Flutter SDK and a device (Chrome/macOS)
   - Backend server running locally (Laravel) providing:
     - `GET http://127.0.0.1:8000/api/today`
     - `GET http://127.0.0.1:8000/api/days` (returns a 30‑day program with meals)
2. Install and run:
   - `flutter pub get`
   - `flutter run` (Chrome or macOS)

## Data and Storage

- Local storage uses Hive (`meal_history` box)
- Each stored entry key is `YYYY-MM-DD_<type>` (e.g., `2025-09-22_breakfast`) to avoid duplicates
- A one‑time migration removes legacy date‑only keys if composite keys exist for that day

## Notes

- Bottom sheet opens once per tap and shows a friendly empty state for days with no meals
- The selection highlight in the calendar grid is intentionally disabled for a cleaner look

## License

MIT © ManaFlow
