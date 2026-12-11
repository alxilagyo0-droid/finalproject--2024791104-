import 'package:flutter/foundation.dart';

import '../models/meal.dart';
import 'favorites_storage.dart';

/// Holds the favorites list for the whole app.
///
/// The list is loaded once when the app starts, every change is saved
/// immediately with shared_preferences, and listeners rebuild automatically.
class FavoritesController extends ChangeNotifier {
  FavoritesController({FavoritesStorage? storage})
    : _storage = storage ?? FavoritesStorage();

  final FavoritesStorage _storage;
  List<Meal> _favorites = <Meal>[];
  bool _isLoaded = false;

  List<Meal> get favorites => List<Meal>.unmodifiable(_favorites);
  bool get isLoaded => _isLoaded;
  int get count => _favorites.length;

  bool isFavorite(String mealId) {
    return _favorites.any((meal) => meal.id == mealId);
  }

  Future<void> load() async {
    try {
      _favorites = await _storage.loadFavorites();
    } catch (_) {
      _favorites = <Meal>[];
    }
    _isLoaded = true;
    notifyListeners();
  }

  /// Adds or removes a meal, saves the new list, and returns true on success.
  Future<bool> toggle(Meal meal) async {
    final previous = List<Meal>.from(_favorites);

    if (isFavorite(meal.id)) {
      _favorites.removeWhere((saved) => saved.id == meal.id);
    } else {
      _favorites = <Meal>[meal, ..._favorites];
    }
    notifyListeners();

    try {
      await _storage.saveFavorites(_favorites);
      return true;
    } catch (_) {
      _favorites = previous;
      notifyListeners();
      return false;
    }
  }
}
