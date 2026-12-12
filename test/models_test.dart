import 'package:flutter_test/flutter_test.dart';

import 'package:final_project/models/category.dart';
import 'package:final_project/models/meal.dart';

void main() {
  group('Category.fromJson', () {
    test('reads all fields', () {
      final Category category = Category.fromJson({
        'idCategory': '1',
        'strCategory': 'Beef',
        'strCategoryThumb': 'https://example.com/beef.png',
        'strCategoryDescription': 'Tasty beef',
      });

      expect(category.id, '1');
      expect(category.name, 'Beef');
      expect(category.imageUrl, 'https://example.com/beef.png');
      expect(category.description, 'Tasty beef');
    });

    test('handles null values safely', () {
      final Category category = Category.fromJson({'strCategory': null});

      expect(category.name, 'Unknown');
      expect(category.imageUrl, '');
    });
  });

  group('Meal.fromJson', () {
    test('short meal from filter.php has no full details', () {
      final Meal meal = Meal.fromJson({
        'idMeal': '52874',
        'strMeal': 'Beef and Mustard Pie',
        'strMealThumb': 'https://example.com/pie.jpg',
      });

      expect(meal.id, '52874');
      expect(meal.name, 'Beef and Mustard Pie');
      expect(meal.hasFullDetails, isFalse);
      expect(meal.ingredients, isEmpty);
      expect(meal.smallImageUrl, 'https://example.com/pie.jpg/small');
    });

    test('collects only non-empty ingredients with measurements', () {
      final Meal meal = Meal.fromJson({
        'idMeal': '1',
        'strMeal': 'Test',
        'strInstructions': 'Cook it.',
        'strIngredient1': 'Beef',
        'strMeasure1': '1kg',
        'strIngredient2': '  Salt ',
        'strMeasure2': null,
        'strIngredient3': '',
        'strMeasure3': '',
        'strIngredient4': null,
        'strIngredient20': 'Pepper',
        'strMeasure20': 'pinch',
      });

      expect(meal.hasFullDetails, isTrue);
      expect(meal.ingredients.length, 3);
      expect(meal.ingredients[0].name, 'Beef');
      expect(meal.ingredients[0].measure, '1kg');
      expect(meal.ingredients[1].name, 'Salt'); // Spaces are trimmed.
      expect(meal.ingredients[1].measure, ''); // null becomes ''.
      expect(meal.ingredients[2].name, 'Pepper');
    });

    test('toJson and fromJson give back the same meal', () {
      final Meal original = Meal.fromJson({
        'idMeal': '7',
        'strMeal': 'Soup',
        'strCategory': 'Starter',
        'strArea': 'French',
        'strInstructions': 'Boil water.',
        'strYoutube': 'https://www.youtube.com/watch?v=abc',
        'strIngredient1': 'Water',
        'strMeasure1': '1L',
      });

      final Meal copy = Meal.fromJson(original.toJson());

      expect(copy.id, original.id);
      expect(copy.name, original.name);
      expect(copy.area, 'French');
      expect(copy.ingredients.single.measure, '1L');
      expect(copy.hasVideo, isTrue);
    });

    test('hasVideo is false for empty or invalid links', () {
      expect(Meal.fromJson({'strYoutube': ''}).hasVideo, isFalse);
      expect(Meal.fromJson({'strYoutube': null}).hasVideo, isFalse);
      expect(Meal.fromJson({'strYoutube': 'not a link'}).hasVideo, isFalse);
    });
  });
}
