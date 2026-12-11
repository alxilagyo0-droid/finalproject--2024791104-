class Ingredient {
  final String name;
  final String measure;

  const Ingredient({required this.name, required this.measure});

  factory Ingredient.fromJson(Map<String, dynamic> json) {
    return Ingredient(
      name: json['name']?.toString().trim() ?? '',
      measure: json['measure']?.toString().trim() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'measure': measure};
  }

  String get label {
    if (measure.isEmpty) return name;
    return '$measure $name';
  }
}

class Meal {
  final String id;
  final String name;
  final String category;
  final String area;
  final String instructions;
  final String imageUrl;
  final String youtubeUrl;
  final List<Ingredient> ingredients;

  const Meal({
    required this.id,
    required this.name,
    this.category = '',
    this.area = '',
    this.instructions = '',
    this.imageUrl = '',
    this.youtubeUrl = '',
    this.ingredients = const [],
  });

  factory Meal.fromJson(Map<String, dynamic> json) {
    final ingredients = <Ingredient>[];

    // Favorites are saved using toJson(), which stores an ingredients list.
    final savedIngredients = json['ingredients'];
    if (savedIngredients is List) {
      for (final item in savedIngredients) {
        if (item is Map) {
          final ingredient = Ingredient.fromJson(
            Map<String, dynamic>.from(item),
          );
          if (ingredient.name.isNotEmpty) ingredients.add(ingredient);
        }
      }
    } else {
      // The API stores ingredients and measures in 20 numbered fields.
      for (var i = 1; i <= 20; i++) {
        final name = json['strIngredient$i']?.toString().trim() ?? '';
        final measure = json['strMeasure$i']?.toString().trim() ?? '';
        if (name.isNotEmpty) {
          ingredients.add(Ingredient(name: name, measure: measure));
        }
      }
    }

    return Meal(
      id: json['idMeal']?.toString() ?? '',
      name: json['strMeal']?.toString() ?? '',
      category: json['strCategory']?.toString() ?? '',
      area: json['strArea']?.toString() ?? '',
      instructions: json['strInstructions']?.toString() ?? '',
      imageUrl: json['strMealThumb']?.toString() ?? '',
      youtubeUrl: json['strYoutube']?.toString() ?? '',
      ingredients: ingredients,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'idMeal': id,
      'strMeal': name,
      'strCategory': category,
      'strArea': area,
      'strInstructions': instructions,
      'strMealThumb': imageUrl,
      'strYoutube': youtubeUrl,
      'ingredients': ingredients.map((item) => item.toJson()).toList(),
    };
  }
}
