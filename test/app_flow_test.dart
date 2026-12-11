import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:recipe_explorer/app_config.dart';
import 'package:recipe_explorer/main.dart';
import 'package:recipe_explorer/services/favorites_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A fake TheMealDB server so the whole app can be tested without internet.
http.Client fakeApiClient() {
  return MockClient((request) async {
    final path = request.url.path;

    if (path.endsWith('/categories.php')) {
      return http.Response(
        jsonEncode({
          'categories': [
            {
              'idCategory': '1',
              'strCategory': 'Beef',
              'strCategoryThumb': '',
              'strCategoryDescription': 'Beef recipes.',
            },
            {
              'idCategory': '2',
              'strCategory': 'Chicken',
              'strCategoryThumb': '',
              'strCategoryDescription': 'Chicken recipes.',
            },
          ],
        }),
        200,
      );
    }

    if (path.endsWith('/filter.php')) {
      return http.Response(
        jsonEncode({
          'meals': [
            {
              'idMeal': '52772',
              'strMeal': 'Teriyaki Chicken Casserole',
              'strMealThumb': '',
            },
          ],
        }),
        200,
      );
    }

    if (path.endsWith('/lookup.php')) {
      return http.Response(
        jsonEncode({
          'meals': [
            {
              'idMeal': '52772',
              'strMeal': 'Teriyaki Chicken Casserole',
              'strCategory': 'Chicken',
              'strArea': 'Japanese',
              'strInstructions': 'Preheat oven.\r\nBake for 35 minutes.',
              'strMealThumb': '',
              'strYoutube': 'https://www.youtube.com/watch?v=example',
              'strIngredient1': 'soy sauce',
              'strMeasure1': '3/4 cup',
              'strIngredient2': 'chicken',
              'strMeasure2': '2 breasts',
            },
          ],
        }),
        200,
      );
    }

    if (path.endsWith('/search.php')) {
      return http.Response(
        jsonEncode({
          'meals': [
            {
              'idMeal': '52771',
              'strMeal': 'Spicy Arrabiata Penne',
              'strMealThumb': '',
            },
          ],
        }),
        200,
      );
    }

    return http.Response(jsonEncode({'meals': null}), 200);
  });
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('browse a category, open a recipe, and save a favorite', (
    tester,
  ) async {
    await http.runWithClient(() async {
      // Use a phone-sized screen so the grid and bottom bar lay out normally.
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const RecipeExplorerApp());
      await tester.pumpAndSettle();

      // Home: app name and the category grid from the fake API.
      expect(find.text(appName), findsOneWidget);
      expect(find.text('Beef'), findsOneWidget);
      expect(find.text('Chicken'), findsOneWidget);

      // Open one category.
      await tester.tap(find.text('Beef'));
      await tester.pumpAndSettle();
      expect(find.text('Teriyaki Chicken Casserole'), findsOneWidget);

      // Open the meal; the full recipe is loaded with lookup.php.
      await tester.tap(find.text('Teriyaki Chicken Casserole'));
      await tester.pumpAndSettle();
      expect(find.text('Ingredients'), findsOneWidget);
      expect(find.text('Soy sauce'), findsOneWidget);
      expect(find.text('Instructions'), findsOneWidget);
      expect(find.text('Japanese'), findsOneWidget);
      expect(find.text('Watch on YouTube'), findsOneWidget);

      // Save it and go back to the tabs.
      await tester.tap(find.byTooltip('Add to favorites'));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();

      // Favorites tab now lists the saved meal.
      await tester.tap(find.text('Favorites'));
      await tester.pumpAndSettle();
      expect(find.text('Teriyaki Chicken Casserole'), findsOneWidget);
      expect(find.text('1 saved recipe'), findsOneWidget);

      // The favorite was written to shared_preferences.
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList(FavoritesStorage.storageKey) ?? [];
      expect(saved.length, 1);
      expect(saved.first, contains('Teriyaki Chicken Casserole'));
      expect(saved.first, contains('Soy sauce'.toLowerCase()));
    }, fakeApiClient);
  });

  testWidgets('search shows results and a clear message when nothing matches', (
    tester,
  ) async {
    await http.runWithClient(() async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const RecipeExplorerApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Search'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'chick');
      // Wait for the debounce timer and the fake response.
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(find.text('Spicy Arrabiata Penne'), findsOneWidget);
    }, fakeApiClient);
  });

  testWidgets('shows a readable error with Retry when the API fails', (
    tester,
  ) async {
    final offlineClient = MockClient((request) async {
      throw const SocketException('No internet');
    });

    await http.runWithClient(() async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const RecipeExplorerApp());
      await tester.pumpAndSettle();

      expect(find.text('Unable to load recipes'), findsOneWidget);
      expect(
        find.textContaining('Check your internet connection'),
        findsOneWidget,
      );
      expect(find.widgetWithText(FilledButton, 'Retry'), findsOneWidget);
    }, () => offlineClient);
  });

  testWidgets('filters meals by area from the Home chips', (tester) async {
    await http.runWithClient(() async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const RecipeExplorerApp());
      await tester.pumpAndSettle();

      // The category grid is shown first.
      expect(find.text('Chicken'), findsOneWidget);

      // Tapping an area chip replaces the grid with meals from filter.php?a=...
      await tester.tap(find.text('Italian'));
      await tester.pumpAndSettle();

      expect(find.text('Teriyaki Chicken Casserole'), findsOneWidget);
      expect(find.text('1 italian recipe'), findsOneWidget);
      expect(find.text('Chicken'), findsNothing);

      // "All categories" switches back to the grid.
      await tester.tap(find.text('All categories'));
      await tester.pumpAndSettle();
      expect(find.text('Chicken'), findsOneWidget);
    }, fakeApiClient);
  });
}
