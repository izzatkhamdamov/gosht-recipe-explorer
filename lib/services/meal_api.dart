import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal.dart';

/// The error we throw when something goes wrong with the API.
/// [message] is a friendly text that we can show directly to the user.
class MealApiException implements Exception {
  final String message;

  const MealApiException(this.message);

  @override
  String toString() => message;
}

/// ALL communication with TheMealDB happens inside this class.
///
/// Base URL: https://www.themealdb.com/api/json/v1/1
///
/// Every method:
///   1. builds the URL,
///   2. downloads the JSON with the `http` package (async/await),
///   3. converts the JSON into Dart model objects (Category / Meal).
///
/// The screens never see raw JSON - they only receive model objects.
class MealApi {
  static const String baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  /// How long we wait for the server before giving up.
  static const Duration timeout = Duration(seconds: 15);

  /// The http client used to send requests. Tests can pass in a fake client;
  /// the app itself just uses the default `http.Client()`.
  final http.Client _client;

  MealApi({http.Client? client}) : _client = client ?? http.Client();

  // ---------------------------------------------------------------------------
  // Public methods (used by the screens)
  // ---------------------------------------------------------------------------

  /// GET /categories.php -> all meal categories.
  Future<List<Category>> fetchCategories() async {
    final Map<String, dynamic> data = await _getJson('categories.php');

    final List<Category> categories = [];
    final dynamic categoriesJson = data['categories'];

    // If "categories" is missing or not a list, we return an empty list.
    if (categoriesJson is List) {
      for (final dynamic item in categoriesJson) {
        if (item is Map<String, dynamic>) {
          categories.add(Category.fromJson(item));
        }
      }
    }
    return categories;
  }

  /// GET /filter.php?c={category} -> SHORT meal data (id, name, image)
  /// for every meal in the given category.
  Future<List<Meal>> fetchMealsByCategory(String categoryName) async {
    final Map<String, dynamic> data = await _getJson('filter.php', {
      'c': categoryName,
    });
    return _parseMealList(data);
  }

  /// GET /lookup.php?i={mealId} -> FULL details of one meal.
  /// Returns null if no meal with this id exists.
  Future<Meal?> fetchMealDetails(String mealId) async {
    final Map<String, dynamic> data = await _getJson('lookup.php', {
      'i': mealId,
    });
    final List<Meal> meals = _parseMealList(data);
    return meals.isEmpty ? null : meals.first;
  }

  /// GET /search.php?s={mealName} -> FULL data of all matching meals.
  /// Returns an empty list when nothing matches.
  Future<List<Meal>> searchMeals(String mealName) async {
    final String query = mealName.trim();
    if (query.isEmpty) {
      return []; // No need to call the API for an empty search.
    }
    final Map<String, dynamic> data = await _getJson('search.php', {
      's': query,
    });
    return _parseMealList(data);
  }

  /// GET /random.php -> FULL data of one random meal (bonus feature).
  Future<Meal?> fetchRandomMeal() async {
    final Map<String, dynamic> data = await _getJson('random.php');
    final List<Meal> meals = _parseMealList(data);
    return meals.isEmpty ? null : meals.first;
  }

  // ---------------------------------------------------------------------------
  // Private helpers (only used inside this class)
  // ---------------------------------------------------------------------------

  /// Reads the "meals" list from a response.
  ///
  /// Important: TheMealDB returns {"meals": null} when nothing is found,
  /// so we must check that "meals" really is a List before looping.
  List<Meal> _parseMealList(Map<String, dynamic> data) {
    final List<Meal> meals = [];
    final dynamic mealsJson = data['meals'];

    if (mealsJson is List) {
      for (final dynamic item in mealsJson) {
        if (item is Map<String, dynamic>) {
          meals.add(Meal.fromJson(item));
        }
      }
    }
    return meals;
  }

  /// Sends a GET request and returns the decoded JSON object.
  ///
  /// Throws a [MealApiException] with a friendly message if:
  ///   - there is no internet / the server does not answer,
  ///   - the server returns an error status code,
  ///   - the response is not valid JSON.
  Future<Map<String, dynamic>> _getJson(
    String endpoint, [
    Map<String, String>? queryParameters,
  ]) async {
    // Uri.parse + replace(queryParameters) safely encodes spaces and
    // special characters, e.g. "fish pie" -> "fish%20pie".
    final Uri url = Uri.parse('$baseUrl/$endpoint')
        .replace(queryParameters: queryParameters);

    // 1. Send the request.
    final http.Response response;
    try {
      response = await _client.get(url).timeout(timeout);
    } on TimeoutException {
      throw const MealApiException(
        'The server is taking too long to respond. Please try again.',
      );
    } catch (error) {
      // Usually means there is no internet connection.
      throw const MealApiException(
        'Could not connect. Please check your internet connection.',
      );
    }

    // 2. Check the status code (200 means OK).
    if (response.statusCode != 200) {
      throw MealApiException(
        'Server error (${response.statusCode}). Please try again later.',
      );
    }

    // 3. Decode the JSON text into a Dart Map.
    //    utf8.decode makes sure letters like "ó" or "é" are read correctly.
    try {
      final dynamic decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } on FormatException {
      // The body was not valid JSON - handled below.
    }
    throw const MealApiException('Received invalid data from the server.');
  }
}
