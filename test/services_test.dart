import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:final_project/models/meal.dart';
import 'package:final_project/services/favorites_storage.dart';
import 'package:final_project/services/meal_api.dart';

void main() {
  group('MealApi', () {
    test('parses categories', () async {
      final MealApi api = MealApi(
        client: MockClient((request) async {
          expect(request.url.toString(), '${MealApi.baseUrl}/categories.php');
          return http.Response(
            '{"categories":[{"idCategory":"1","strCategory":"Beef"}]}',
            200,
          );
        }),
      );

      final categories = await api.fetchCategories();
      expect(categories.single.name, 'Beef');
    });

    test('search returns an empty list when meals is null', () async {
      final MealApi api = MealApi(
        client: MockClient((request) async {
          expect(request.url.queryParameters['s'], 'fish pie');
          return http.Response('{"meals":null}', 200);
        }),
      );

      expect(await api.searchMeals('fish pie'), isEmpty);
    });

    test('empty search does not call the API', () async {
      bool apiWasCalled = false;
      final MealApi api = MealApi(
        client: MockClient((request) async {
          apiWasCalled = true;
          return http.Response('{}', 200);
        }),
      );

      expect(await api.searchMeals('   '), isEmpty);
      expect(apiWasCalled, isFalse);
    });

    test('lookup returns null for an unknown id', () async {
      final MealApi api = MealApi(
        client: MockClient((_) async => http.Response('{"meals":null}', 200)),
      );

      expect(await api.fetchMealDetails('0'), isNull);
    });

    test('throws a friendly error for a server error', () async {
      final MealApi api = MealApi(
        client: MockClient((_) async => http.Response('oops', 500)),
      );

      expect(api.fetchCategories(), throwsA(isA<MealApiException>()));
    });

    test('throws a friendly error for invalid JSON', () async {
      final MealApi api = MealApi(
        client: MockClient((_) async => http.Response('<html>', 200)),
      );

      expect(api.fetchCategories(), throwsA(isA<MealApiException>()));
    });

    test('throws a friendly error when there is no connection', () async {
      final MealApi api = MealApi(
        client: MockClient((_) async => throw http.ClientException('offline')),
      );

      expect(api.fetchCategories(), throwsA(isA<MealApiException>()));
    });
  });

  group('FavoritesStorage', () {
    setUp(() {
      // Start every test with empty, in-memory storage.
      SharedPreferences.setMockInitialValues({});
    });

    test('adds, finds and removes favorites', () async {
      final FavoritesStorage storage = FavoritesStorage();
      const Meal meal = Meal(id: '1', name: 'Pie', imageUrl: '');

      expect(await storage.isFavorite('1'), isFalse);

      await storage.addFavorite(meal);
      await storage.addFavorite(meal); // Adding twice must not duplicate.
      expect(await storage.isFavorite('1'), isTrue);
      expect((await storage.loadFavorites()).length, 1);

      await storage.removeFavorite('1');
      expect(await storage.loadFavorites(), isEmpty);
    });

    test('keeps the full recipe after saving', () async {
      final FavoritesStorage storage = FavoritesStorage();
      const Meal meal = Meal(
        id: '2',
        name: 'Soup',
        imageUrl: '',
        instructions: 'Boil.',
        ingredients: [Ingredient(name: 'Water', measure: '1L')],
      );

      await storage.addFavorite(meal);
      final Meal saved = (await storage.loadFavorites()).single;

      expect(saved.instructions, 'Boil.');
      expect(saved.ingredients.single.name, 'Water');
    });
  });
}
