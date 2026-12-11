import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal.dart';

class MealApiException implements Exception {
  final String message;

  const MealApiException(this.message);

  @override
  String toString() => message;
}

class MealApi {
  static const String baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  Future<Map<String, dynamic>> _getJson(String endpoint) async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl$endpoint'))
          .timeout(const Duration(seconds: 20));

      if (response.statusCode != 200) {
        throw MealApiException(
          'The server returned an error (${response.statusCode}). '
          'Please try again.',
        );
      }

      final data = jsonDecode(response.body);
      if (data is! Map<String, dynamic>) {
        throw const MealApiException('The server sent an unexpected response.');
      }
      return data;
    } on MealApiException {
      rethrow;
    } on TimeoutException {
      throw const MealApiException(
        'The request took too long. Check your connection and try again.',
      );
    } on FormatException {
      throw const MealApiException('The recipe data could not be read.');
    } catch (_) {
      throw const MealApiException(
        'Could not connect to TheMealDB. Check your internet connection.',
      );
    }
  }

  List<Meal> _readMealList(Map<String, dynamic> data) {
    final meals = data['meals'];

    // search.php and filter.php return null when there are no matches.
    if (meals == null) return [];
    if (meals is! List) {
      throw const MealApiException('The recipe data could not be read.');
    }

    return meals.whereType<Map<String, dynamic>>().map(Meal.fromJson).toList();
  }

  Future<List<Category>> fetchCategories() async {
    final data = await _getJson('/categories.php');
    final categories = data['categories'];

    if (categories == null) return [];
    if (categories is! List) {
      throw const MealApiException('The category data could not be read.');
    }

    return categories
        .whereType<Map<String, dynamic>>()
        .map(Category.fromJson)
        .toList();
  }

  Future<List<Meal>> fetchMealsByCategory(String category) async {
    final query = Uri.encodeQueryComponent(category);
    final data = await _getJson('/filter.php?c=$query');
    return _readMealList(data);
  }

  /// Optional extension: meals from one area, for example ?a=Italian.
  Future<List<Meal>> fetchMealsByArea(String area) async {
    final query = Uri.encodeQueryComponent(area);
    final data = await _getJson('/filter.php?a=$query');
    return _readMealList(data);
  }

  Future<List<Meal>> searchMeals(String query) async {
    if (query.trim().isEmpty) return [];
    final encodedQuery = Uri.encodeQueryComponent(query.trim());
    final data = await _getJson('/search.php?s=$encodedQuery');
    return _readMealList(data);
  }

  Future<Meal> fetchMealById(String id) async {
    final query = Uri.encodeQueryComponent(id);
    final data = await _getJson('/lookup.php?i=$query');
    final meals = _readMealList(data);

    if (meals.isEmpty) {
      throw const MealApiException('This recipe could not be found.');
    }
    return meals.first;
  }

  Future<Meal> fetchRandomMeal() async {
    final data = await _getJson('/random.php');
    final meals = _readMealList(data);

    if (meals.isEmpty) {
      throw const MealApiException('No random recipe was returned.');
    }
    return meals.first;
  }
}
