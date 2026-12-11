import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../widgets/favorites_scope.dart';
import '../widgets/meal_card.dart';
import '../widgets/state_views.dart';
import 'meal_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  void _openMeal(BuildContext context, Meal meal) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => MealDetailScreen(meal: meal),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final favorites = FavoritesScope.of(context);

    if (!favorites.isLoaded) {
      return const LoadingView(message: 'Loading your favorites…');
    }

    if (favorites.favorites.isEmpty) {
      return const EmptyView(
        icon: Icons.favorite_border,
        title: 'No favorites yet',
        message:
            'Tap the heart on a recipe to keep it here. '
            'Your favorites stay on this device after you close the app.',
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              '${favorites.count} saved '
              'recipe${favorites.count == 1 ? '' : 's'}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 6),
            itemCount: favorites.favorites.length,
            itemBuilder: (context, index) {
              final meal = favorites.favorites[index];
              return MealCard(
                meal: meal,
                onTap: () => _openMeal(context, meal),
              );
            },
          ),
        ),
      ],
    );
  }
}
