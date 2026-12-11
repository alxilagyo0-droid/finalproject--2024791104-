import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/meal.dart';

class FavoritesStorage {
  static const String storageKey = 'favorite_meals_v1';

  Future<List<Meal>> loadFavorites() async {
    final preferences = await SharedPreferences.getInstance();
    final savedMeals = preferences.getStringList(storageKey) ?? [];
    final favorites = <Meal>[];

    for (final savedMeal in savedMeals) {
      try {
        final data = jsonDecode(savedMeal);
        if (data is Map<String, dynamic>) {
          favorites.add(Meal.fromJson(data));
        }
      } catch (_) {
        // Ignore one damaged entry instead of losing the whole favorites list.
      }
    }

    return favorites;
  }

  Future<void> saveFavorites(List<Meal> meals) async {
    final preferences = await SharedPreferences.getInstance();
    final encodedMeals = meals
        .map((meal) => jsonEncode(meal.toJson()))
        .toList();

    await preferences.setStringList(storageKey, encodedMeals);
  }
}
