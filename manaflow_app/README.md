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
- Android Home Screen Widgets (powered by `home_widget`)
  - Today’s Meals, Next Meal Reminder, Detox Day, Weekly Overview, Shopping List, Quick Recipe, Meal Tracker

## Home Screen Widgets

These widgets surface your data directly on the device home screen. Add them by long‑pressing the home screen → Widgets → search for “ManaFlow”.

- **ManaFlow • Today’s Meals**
  - Shows today’s meal (title + type) and a Detox badge if applicable.
  - Has a refresh button; tapping anywhere opens the app.

- **ManaFlow • Next Meal Reminder**
  - Displays the upcoming meal type and a countdown, e.g., “In 2h 30m”.
  - Has a refresh button; tapping opens the app.

- **ManaFlow • Detox Day**
  - Activates when today is a detox day. Shows quick tips (e.g., hydrate, rest).
  - Has a refresh button; tapping opens the app.

- **ManaFlow • Weekly Overview**
  - Compact 7‑day summary like “Mon B/L/D • Tue B/L/D …”.
  - Has a refresh button; tapping opens the app.

- **ManaFlow • Shopping List**
  - Aggregated ingredients for today/this week’s meals (top 10 items).
  - Has a refresh button; tapping opens the app.

- **ManaFlow • Quick Recipe**
  - Shows the current/next meal’s title and first 3–5 steps.
  - Has a refresh button; tapping opens the app to view the full recipe.

- **ManaFlow • Meal Tracker**
  - Check off Breakfast / Lunch / Dinner progress from the widget.
  - Tapping a row toggles its status and updates immediately.

### Setup
- Android: already included. Just build and place widgets from the launcher.
- iOS: requires a Widget Extension target in Xcode (see steps below).

### How widgets update
- The app updates widgets when you fetch today’s meal and on manual refresh from the widget.
- Background refresh uses `home_widget` callbacks (Android implemented).
- Optional: a WorkManager job can be added to auto‑refresh at midnight (see below).

### iOS (WidgetKit) — how to add
1. In Xcode, add a new Target → Widget Extension. Name it e.g. “ManaFlowWidgets”.
2. Enable an App Group for both the main app and the widget extension (e.g. `group.manaflow.app`) and ensure it matches the one set in `WidgetService.init()`.
3. Add Swift files for each widget (Today, Next, Detox, Weekly, Shopping, Quick Recipe, Tracker) reading values via `UserDefaults(suiteName:)` with the same keys listed below.
4. Build the extension. From Dart, calls to `HomeWidget.updateWidget(iOSName: ...)` will refresh the corresponding widget.

### Data keys used by widgets (via `home_widget`)
- Today’s Meal: `meal_title`, `meal_type`, `meal_detox`
- Next Meal: `next_title`, `next_type`, `next_countdown`
- Detox Day: `detox_today`, `detox_tip`
- Weekly Overview: `week_summary`
- Shopping List: `shop_items`
- Quick Recipe: `recipe_title`, `recipe_steps`
- Meal Tracker: `track_b`, `track_l`, `track_d`

### Optional: midnight auto‑refresh (Android)
- We can schedule a WorkManager task to refresh Today, Next, Detox, Weekly, and Shopping widgets shortly after midnight daily.

### Troubleshooting
- If widgets don’t appear to update, open the app (to refresh data) and press the widget’s refresh button.
- Ensure you’re passing `--dart-define=API_BASE=...` to point to your backend.
- On Android, if the widget list has generic names, check the receivers in `android/app/src/main/AndroidManifest.xml` for `android:label` values.

### Notes
- Android package: `com.example.manaflow_app` (update if you rename the applicationId).
- Widgets are designed with a minimal dark theme to match the app.
- If you change the backend base URL, pass `--dart-define=API_BASE=...` when building/running.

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
