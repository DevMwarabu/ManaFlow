import 'package:flutter/material.dart';

// All of our constant stuff
// 🌿 Divine Dwell Spiritual Color Palette

// API
// Centralize the backend base URL here for easy updates per environment.
// You can override the API at build/run time with:
//   flutter run --dart-define=API_BASE=http://127.0.0.1:8000/api
//   flutter build ios --dart-define=API_BASE=https://your_domain/api
// If API_BASE is not provided, we default to local dev URL below to avoid committing prod URLs.
const String kApiBase = String.fromEnvironment(
  'API_BASE',
  // Development default: local backend. Override in CI/Prod with --dart-define.
  // defaultValue can be overridden at build time via --dart-define=API_BASE=...
  defaultValue: 'https://manaflow.devmwarabu.com/api',
);

// Optional bearer token for authenticated backends
const String kApiToken = String.fromEnvironment('API_TOKEN', defaultValue: '');

// API paths
// Bulk import of meal history items. Backend should store to MySQL.
// POST { items: [ {date: 'YYYY-MM-DD', type: 'breakfast'|'lunch'|'dinner', title, is_detox, ingredients, steps} ] }
const String kMealsImportPath = String.fromEnvironment(
  'MEALS_IMPORT_PATH',
  defaultValue: '/meals/import',
);

// Single import fallback used when bulk fails.
// POST { date, type, title, is_detox, ingredients, steps }
const String kMealImportPathSingle = String.fromEnvironment(
  'MEAL_IMPORT_ONE_PATH',
  defaultValue: '/meals/import-one',
);

const kPrimaryColor = Color(0xff43B4D5); // Calm Indigo-Blue (trust, wisdom)
const kPrimaryLightColor = Color(0xff9BB7D4); // Soft Sky Blue (peace, openness)
const kAccentColor = Color(
  0xffFABE55,
); // Warm Earthy Beige (grounding, stability)
const kSecondaryColor = Color(
  0xff627D9C,
); // Muted Gray-Blue (balance, neutrality)

const kBgPrimaryColor = Color(0xffFAFAFA); // Light Off-White (purity, clarity)
const kBgSecondaryColor = Color(0xffF1F3F6); // Gentle Gray (calm background)
const kBgDarkColor = Color(
  0xff0d1f33,
); // Deep Charcoal (contrast without harshness)

const kSuccess = Color(0xff4CAF50); // Rich Green (growth, renewal, vitality)
const kPending = Color(
  0xffD29B4B,
); // Vibrant Golden Amber (patience, anticipation)
const kError = Color(0xffC62828); // Strong Crimson Red (clear warning, urgency)

const kWhite = Colors.white;
const kBlack = Color(0xff222222); // Softer than pure black
const kGrayColor = Color(0xff627D9C); // Neutral Gray (text & dividers)

const kTitleTextColor = Color(0xff2C2C34); // Deep Grayish Blue
const kTextColor = Color(0xff3E3E3E); // Calm readable text
const kButtonTextColor = Colors.white;

// Optional highlight/badge colors (not too loud)
const kBadgeColor = Colors.indigo; // Soft Purple (spirituality, wisdom)
const kStatusColor = Color(0xffD4A373); // Earthy Gold (stability, richness)

const kCardColorDark = Color(0xff102741);
const kMenuLightMode = Color(0xff2A304A);

//dims
const kDefaultPadding = 16.0;
const kDefaultPaddingMajor = 24.0;
const kDefaultPaddingMinor = 8.0;
const kDefaultPaddingMinorMinor = 4.0;
const kDefaultPaddingMajorMajor = 42.0;
const kBorderWidth = 0.5;
const kBorderRadiusMinor = 8.0;
const kBorderRadius = 12.0;
const kButtonRadius = 4.0;
const kToolbarH = 72.0;
const kImageHeight = 42.0;
