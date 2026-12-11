import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_explorer/models/meal.dart';
import 'package:recipe_explorer/services/favorites_controller.dart';
import 'package:recipe_explorer/services/favorites_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Meal testMeal = Meal(
  id: '52772',
  name: 'Teriyaki Chicken Casserole',
  category: 'Chicken',
  area: 'Japanese',
  instructions: 'Bake it.',
  imageUrl: 'https://example.com/meal.jpg',
  youtubeUrl: 'https://www.youtube.com/watch?v=example',
  ingredients: [Ingredient(name: 'soy sauce', measure: '3/4 cup')],
);

const Meal otherMeal = Meal(
  id: '52771',
  name: 'Spicy Arrabiata Penne',
  category: 'Pasta',
  area: 'Italian',
);

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('FavoritesStorage', () {
    test('starts empty', () async {
      final favorites = await FavoritesStorage().loadFavorites();
      expect(favorites, isEmpty);
    });

    test('saves and reloads complete meals', () async {
      final storage = FavoritesStorage();
      await storage.saveFavorites([testMeal]);

      final reloaded = await storage.loadFavorites();

      expect(reloaded.length, 1);
      expect(reloaded.first.id, testMeal.id);
      expect(reloaded.first.instructions, testMeal.instructions);
      expect(reloaded.first.ingredients.first.label, '3/4 cup soy sauce');
      expect(reloaded.first.youtubeUrl, testMeal.youtubeUrl);
    });

    test('ignores damaged entries instead of crashing', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        FavoritesStorage.storageKey: <String>['not json', '{"idMeal":"1"}'],
      });

      final reloaded = await FavoritesStorage().loadFavorites();

      expect(reloaded.length, 1);
      expect(reloaded.first.id, '1');
    });
  });

  group('FavoritesController', () {
    test('loads saved favorites', () async {
      await FavoritesStorage().saveFavorites([testMeal]);

      final controller = FavoritesController();
      await controller.load();

      expect(controller.isLoaded, isTrue);
      expect(controller.count, 1);
      expect(controller.isFavorite(testMeal.id), isTrue);
    });

    test('toggle adds, persists, and removes a meal', () async {
      final controller = FavoritesController();
      await controller.load();
      expect(controller.count, 0);

      expect(await controller.toggle(testMeal), isTrue);
      expect(controller.count, 1);
      expect(controller.isFavorite(testMeal.id), isTrue);

      // A fresh controller reads the same shared_preferences data.
      final reloaded = FavoritesController();
      await reloaded.load();
      expect(reloaded.count, 1);
      expect(reloaded.favorites.first.name, testMeal.name);

      expect(await controller.toggle(testMeal), isTrue);
      expect(controller.count, 0);

      final afterRemoval = FavoritesController();
      await afterRemoval.load();
      expect(afterRemoval.favorites, isEmpty);
    });

    test('keeps the newest favorite first', () async {
      final controller = FavoritesController();
      await controller.load();

      await controller.toggle(testMeal);
      await controller.toggle(otherMeal);

      expect(controller.count, 2);
      expect(controller.favorites.first.id, otherMeal.id);
    });

    test('notifies listeners when favorites change', () async {
      final controller = FavoritesController();
      await controller.load();
      var notifications = 0;
      controller.addListener(() => notifications++);

      await controller.toggle(testMeal);

      expect(notifications, greaterThan(0));
    });
  });
}
