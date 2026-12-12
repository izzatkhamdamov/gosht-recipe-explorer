import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/meal.dart';

/// Saves favorite meals on the phone using shared_preferences.
///
/// HOW IT WORKS
/// shared_preferences is a simple key -> value storage that survives app
/// restarts. It can store Strings, ints, bools and `List<String>`, but NOT our
/// own Meal objects. So we:
///   SAVE: Meal  --toJson()-->  Map  --jsonEncode()-->  String
///   LOAD: String --jsonDecode()--> Map --Meal.fromJson()--> Meal
///
/// All favorites are stored as ONE `List<String>` under the key below.
/// We save the full recipe, so favorites can be opened without internet.
class FavoritesStorage {
  static const String _favoritesKey = 'favorite_meals';

  /// Loads all saved favorite meals.
  Future<List<Meal>> loadFavorites() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<String> savedTexts = prefs.getStringList(_favoritesKey) ?? [];

    final List<Meal> meals = [];
    for (final String text in savedTexts) {
      try {
        final dynamic json = jsonDecode(text);
        if (json is Map<String, dynamic>) {
          meals.add(Meal.fromJson(json));
        }
      } on FormatException {
        // Skip a broken entry instead of crashing the app.
      }
    }
    return meals;
  }

  /// Returns true if a meal with this id is saved as a favorite.
  Future<bool> isFavorite(String mealId) async {
    final List<Meal> favorites = await loadFavorites();
    return favorites.any((Meal meal) => meal.id == mealId);
  }

  /// Adds a meal to the favorites (if it is not already saved).
  Future<void> addFavorite(Meal meal) async {
    final List<Meal> favorites = await loadFavorites();

    final bool alreadySaved = favorites.any((Meal m) => m.id == meal.id);
    if (!alreadySaved) {
      favorites.add(meal);
      await _saveFavorites(favorites);
    }
  }

  /// Removes the meal with this id from the favorites.
  Future<void> removeFavorite(String mealId) async {
    final List<Meal> favorites = await loadFavorites();
    favorites.removeWhere((Meal meal) => meal.id == mealId);
    await _saveFavorites(favorites);
  }

  /// Converts every meal into a JSON String and writes the list to storage.
  Future<void> _saveFavorites(List<Meal> favorites) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<String> texts = [];
    for (final Meal meal in favorites) {
      texts.add(jsonEncode(meal.toJson()));
    }
    await prefs.setStringList(_favoritesKey, texts);
  }
}
