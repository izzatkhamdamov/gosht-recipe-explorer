<p align="center">
  <img src="assets/images/gosht_logo.jpg" alt="GÖSHT logo" width="160" />
</p>

<h1 align="center">GÖSHT – Recipe Explorer App</h1>

<p align="center">
  A modern Flutter recipe app for browsing, searching and saving meals from around the world.<br/>
  Powered by <a href="https://www.themealdb.com">TheMealDB</a>.
</p>

---

## Student information

| | |
|---|---|
| **Student name** | Khamdamov Izzat |
| **Student ID** | 2024791267 |
| **App name** | GÖSHT |
| **Project** | Recipe Explorer App (Flutter final project) |
| **Flutter version** | 3.50.1 (stable channel), Dart 3.14.0 |
| **Platforms** | Android and iOS |

## Description

GÖSHT is a recipe discovery app with a warm, food-inspired design (orange, cream,
white and dark text). Users can browse meal categories, open any recipe to see its
ingredients, measurements and step-by-step instructions, search for dishes by name,
and save favorite recipes. Favorites are stored on the device, so they are still
there after the app is closed and opened again.

## Screenshots

> Replace these images with your own screenshots. Keep the same file names inside the
> `screenshots/` folder, or change the paths below.

| Home | Meal list | Meal detail |
|:---:|:---:|:---:|
| <img src="screenshots/home.jpg" width="230" /> | <img src="screenshots/meal_list.jpg" width="230" /> | <img src="screenshots/meal_detail.jpg" width="230" /> |

| Search | Favorites | About |
|:---:|:---:|:---:|
| <img src="screenshots/search.jpg" width="230" /> | <img src="screenshots/favorites.jpg" width="230" /> | <img src="screenshots/about.jpg" width="230" /> |

| Dark mode |
|:---:|
| <img src="screenshots/dark_mode.jpg" width="230" /> |

## Features

### Required features
- **Home screen**: app name in the app bar, welcome headline and a responsive grid
  of all meal categories (image and name on rounded cards with soft shadows).
- **Meal list screen**: all meals of the selected category with image and name.
- **Meal detail screen**: large photo, name, category, country/area, ingredients
  with measurements, numbered cooking instructions and a favorite (heart) button.
- **Search screen**: search meals by name, loading indicator, friendly
  "no results" message, and correct handling of empty input (no API request).
- **Favorites screen**: open or remove saved recipes; favorites persist after
  restarting the app (shared_preferences).
- **About screen**: student name, student ID, profile photo, app name and description.
- **Bottom navigation**: Home, Search and Favorites tabs with a highlighted selected tab.
- **Loading, error and retry states** on every screen that loads data. The app
  shows a friendly message instead of crashing when there is no internet or the API fails.

### Implemented optional (bonus) features
- ✅ **Random meal** – "Surprise me" button on the Home screen (`random.php`).
- ✅ **Dark mode switch** – in the Home app bar and on the About screen; the choice is saved.
- ✅ **Pull-to-refresh** – on the Home and Meal list screens.
- ✅ **YouTube videos** – "Watch video on YouTube" button when a valid link exists.
- ✅ Extra polish: ingredient pictures, undo when removing a favorite, search
  suggestion chips, and favorites that open offline (the full recipe is saved).

## Packages used

| Package | Version | Purpose |
|---|---|---|
| [http](https://pub.dev/packages/http) | ^1.7.0 | Sending GET requests to TheMealDB API |
| [shared_preferences](https://pub.dev/packages/shared_preferences) | ^2.5.6 | Saving favorites and the dark mode setting on the device |
| [url_launcher](https://pub.dev/packages/url_launcher) | ^6.3.3 | Opening recipe videos on YouTube (bonus feature) |
| [material_ui](https://pub.dev/packages/material_ui) | ^1.1.0 | Material Design widgets (in Flutter 3.50 they moved from `package:flutter/material.dart` to this package) |

Font: [Playfair Display](https://fonts.google.com/specimen/Playfair+Display)
(SIL Open Font License) is bundled in `assets/fonts/` for headings.

## API information

The app uses the free [TheMealDB API](https://www.themealdb.com/api.php).

Base URL: `https://www.themealdb.com/api/json/v1/1`

| Endpoint | Used for |
|---|---|
| `GET /categories.php` | All meal categories (Home screen) |
| `GET /filter.php?c={category}` | Meals in a category – only id, name and image (Meal list) |
| `GET /lookup.php?i={mealId}` | Full recipe of one meal (Meal detail) |
| `GET /search.php?s={mealName}` | Search by name – returns full recipes (Search) |
| `GET /random.php` | One random meal (bonus "Surprise me" button) |

Notes about the data:
- `filter.php` returns short meal data, so the detail screen downloads the full
  recipe with `lookup.php`. Search, random and favorite meals are already complete,
  so no extra request is made for them.
- `search.php` returns `{"meals": null}` when nothing is found. This is handled safely.
- Ingredients come in 20 separate fields (`strIngredient1`…`strIngredient20` and
  `strMeasure1`…`strMeasure20`). `Meal.fromJson` loops from 1 to 20 and keeps
  only the non-empty ones.

## Project structure

```
lib/
├── main.dart                     # App entry point, theme + dark mode state
├── app_theme.dart                # Colors, fonts and component styles
├── models/
│   ├── category.dart             # Category model + fromJson
│   └── meal.dart                 # Meal & Ingredient models + fromJson / toJson
├── services/
│   ├── meal_api.dart             # MealApi: ALL TheMealDB requests
│   ├── favorites_storage.dart    # Saves favorites with shared_preferences
│   └── settings_storage.dart     # Saves the dark mode setting
├── screens/
│   ├── main_screen.dart          # Bottom navigation (Home / Search / Favorites)
│   ├── home_screen.dart
│   ├── meal_list_screen.dart
│   ├── meal_detail_screen.dart
│   ├── search_screen.dart
│   ├── favorites_screen.dart
│   └── about_screen.dart
└── widgets/
    ├── meal_card.dart            # Rounded recipe card
    ├── category_card.dart        # Rounded category card
    ├── food_image.dart           # Network image with placeholder & error icon
    └── status_views.dart         # Loading / error / empty state widgets
test/
├── models_test.dart              # JSON parsing tests
├── services_test.dart            # MealApi (fake HTTP) + FavoritesStorage tests
└── widget_test.dart              # App, offline error, search and favorites tests
```

**State management:** only `StatefulWidget` + `setState`.
**Navigation:** `Navigator.push` with `MaterialPageRoute`; data is passed through
screen constructors (for example `MealDetailScreen(meal: meal)`).

## Installation

Requirements:
- Flutter SDK **3.50** or newer (`flutter --version`)
- Android Studio with an Android emulator, or Xcode with an iOS simulator (macOS only)

```bash
# 1. Clone the repository
git clone https://github.com/<your-username>/gosht-recipe-explorer.git
cd gosht-recipe-explorer

# 2. Download the packages
flutter pub get
```

## How to run

```bash
# See available devices (emulators, simulators, phones)
flutter devices

# Run on the default device
flutter run

# Or choose a device
flutter run -d emulator-5554     # Android emulator
flutter run -d iPhone            # iOS simulator
```

While the app is running, press `r` for hot reload and `R` for hot restart.

Run the checks:

```bash
flutter analyze
flutter test
```

Build an installable Android APK:

```bash
flutter build apk --release
# -> build/app/outputs/flutter-apk/app-release.apk
```

> An internet connection is needed to load recipes. Without internet the app shows
> a friendly error with a **Try again** button, and saved favorites can still be opened.

## Profile photo

Put your photo at `assets/images/profile.jpg` (square, about 400×400 px). Until the
file exists, the About screen shows the initials "KI" instead.
