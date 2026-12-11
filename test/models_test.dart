import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_explorer/models/category.dart';
import 'package:recipe_explorer/models/meal.dart';

void main() {
  group('Category.fromJson', () {
    test('reads the fields used by the category grid', () {
      final category = Category.fromJson({
        'idCategory': '1',
        'strCategory': 'Beef',
        'strCategoryThumb': 'https://example.com/beef.png',
        'strCategoryDescription': 'Beef is the culinary name for meat.',
      });

      expect(category.id, '1');
      expect(category.name, 'Beef');
      expect(category.imageUrl, 'https://example.com/beef.png');
    });

    test('falls back to empty strings for missing fields', () {
      final category = Category.fromJson(<String, dynamic>{});
      expect(category.name, '');
      expect(category.imageUrl, '');
    });
  });

  group('Meal.fromJson', () {
    Map<String, dynamic> lookupJson() {
      return {
        'idMeal': '52772',
        'strMeal': 'Teriyaki Chicken Casserole',
        'strCategory': 'Chicken',
        'strArea': 'Japanese',
        'strInstructions': 'Preheat oven to 350 F.\r\nBake for 35 minutes.',
        'strMealThumb': 'https://example.com/meal.jpg',
        'strYoutube': 'https://www.youtube.com/watch?v=example',
        'strIngredient1': 'soy sauce',
        'strMeasure1': '3/4 cup',
        'strIngredient2': 'water',
        'strMeasure2': '1/2 cup',
        'strIngredient3': '   ',
        'strMeasure3': '',
        'strIngredient20': '',
        'strMeasure20': '',
      };
    }

    test('collects ingredients and skips the blank ones', () {
      final meal = Meal.fromJson(lookupJson());

      expect(meal.id, '52772');
      expect(meal.name, 'Teriyaki Chicken Casserole');
      expect(meal.category, 'Chicken');
      expect(meal.area, 'Japanese');
      expect(meal.ingredients.length, 2);
      expect(meal.ingredients.first.name, 'soy sauce');
      expect(meal.ingredients.first.measure, '3/4 cup');
      expect(meal.ingredients.first.label, '3/4 cup soy sauce');
    });

    test('survives a round trip through toJson', () {
      final original = Meal.fromJson(lookupJson());
      final copy = Meal.fromJson(original.toJson());

      expect(copy.id, original.id);
      expect(copy.name, original.name);
      expect(copy.instructions, original.instructions);
      expect(copy.ingredients.length, original.ingredients.length);
      expect(copy.ingredients.last.measure, '1/2 cup');
    });

    test('accepts a short filter.php result', () {
      final meal = Meal.fromJson({
        'idMeal': '52772',
        'strMeal': 'Teriyaki Chicken Casserole',
        'strMealThumb': 'https://example.com/meal.jpg',
      });

      expect(meal.category, '');
      expect(meal.instructions, '');
      expect(meal.ingredients, isEmpty);
    });
  });
}
