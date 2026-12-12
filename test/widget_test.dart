import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:final_project/main.dart';

// Note: inside widget tests Flutter blocks real internet access and every
// HTTP request returns an error (status 400). That is perfect for checking
// that the app shows an error message instead of crashing.

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  /// Builds the app and lets the (failing) API request finish.
  Future<void> startApp(WidgetTester tester) async {
    await tester.pumpWidget(const GoshtApp());
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump();
  }

  testWidgets('shows bottom navigation and an error with retry when offline', (
    WidgetTester tester,
  ) async {
    await startApp(tester);

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Search'), findsWidgets);
    expect(find.text('Favorites'), findsOneWidget);

    // No crash - a friendly error message with a retry button instead.
    expect(find.text('Oops! Something went wrong'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('search with empty input shows a message and does not search', (
    WidgetTester tester,
  ) async {
    await startApp(tester);

    await tester.tap(find.text('Search').last);
    await tester.pumpAndSettle();

    await tester.tap(find.byType(TextField));
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();

    expect(find.text('Please type a meal name first.'), findsOneWidget);
    expect(find.text('Find your next meal'), findsOneWidget);
  });

  testWidgets('favorites tab shows an empty state', (
    WidgetTester tester,
  ) async {
    await startApp(tester);

    await tester.tap(find.text('Favorites'));
    await tester.pumpAndSettle();

    expect(find.text('No favorites yet'), findsOneWidget);
  });

  testWidgets('saved favorites are shown and can be removed', (
    WidgetTester tester,
  ) async {
    // Pretend the user saved a favorite during an earlier app session.
    SharedPreferences.setMockInitialValues({
      'favorite_meals': [
        jsonEncode({
          'idMeal': '52874',
          'strMeal': 'Beef and Mustard Pie',
          'strMealThumb': '',
          'strCategory': 'Beef',
          'strArea': 'British',
          'strInstructions': 'Bake it.',
        }),
      ],
    });
    await startApp(tester);

    await tester.tap(find.text('Favorites'));
    await tester.pumpAndSettle();

    expect(find.text('Beef and Mustard Pie'), findsOneWidget);
    expect(find.text('1 saved recipe'), findsOneWidget);

    await tester.tap(find.byTooltip('Remove from favorites'));
    await tester.pumpAndSettle();

    expect(find.text('No favorites yet'), findsOneWidget);
  });
}
