import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../widgets/favorites_scope.dart';
import '../widgets/state_views.dart';

class MealDetailScreen extends StatefulWidget {
  const MealDetailScreen({super.key, required this.meal});

  /// May be a short list result (id, name, image). If the full recipe is
  /// missing, the screen loads it from lookup.php.
  final Meal meal;

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final MealApi _api = MealApi();

  late Meal _meal;
  bool _isLoading = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _meal = widget.meal;

    // filter.php and search.php only return three fields, so the ingredients
    // and instructions have to be fetched separately.
    if (_meal.ingredients.isEmpty && _meal.instructions.isEmpty) {
      _loadFullRecipe();
    }
  }

  Future<void> _loadFullRecipe() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final fullMeal = await _api.fetchMealById(widget.meal.id);
      if (!mounted) return;
      setState(() {
        _meal = fullMeal;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error;
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleFavorite() async {
    final favorites = FavoritesScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final wasFavorite = favorites.isFavorite(_meal.id);

    final saved = await favorites.toggle(_meal);
    if (!mounted) return;

    messenger.showSnackBar(
      SnackBar(
        content: Text(
          saved
              ? (wasFavorite ? 'Removed from favorites' : 'Saved to favorites')
              : 'Could not update favorites. Please try again.',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _openVideo() async {
    final messenger = ScaffoldMessenger.of(context);
    final uri = Uri.tryParse(_meal.youtubeUrl);

    if (uri == null) {
      messenger.showSnackBar(
        const SnackBar(content: Text('No video link for this recipe.')),
      );
      return;
    }

    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Could not open the video link.')),
        );
      }
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not open the video link.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final favorites = FavoritesScope.of(context);
    final isFavorite = favorites.isFavorite(_meal.id);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 260,
            actions: [
              IconButton(
                tooltip: isFavorite
                    ? 'Remove from favorites'
                    : 'Add to favorites',
                onPressed: _toggleFavorite,
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? Colors.redAccent : null,
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: _meal.imageUrl.isEmpty
                  ? Container(
                      color: Theme.of(
                        context,
                      ).colorScheme.surfaceContainerHighest,
                      child: const Center(
                        child: Icon(Icons.restaurant, size: 64),
                      ),
                    )
                  : Image.network(
                      _meal.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Theme.of(
                            context,
                          ).colorScheme.surfaceContainerHighest,
                          child: const Center(
                            child: Icon(Icons.restaurant, size: 64),
                          ),
                        );
                      },
                    ),
            ),
          ),
          if (_isLoading)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: LoadingView(message: 'Loading the full recipe…'),
            )
          else if (_error != null)
            SliverFillRemaining(
              hasScrollBody: false,
              child: apiErrorView(_error, _loadFullRecipe),
            )
          else
            SliverToBoxAdapter(child: _buildRecipeContent(context)),
        ],
      ),
    );
  }

  /// Ingredients arrive in lower case from the API.
  String _capitalize(String text) {
    if (text.isEmpty) return text;
    return '${text[0].toUpperCase()}${text.substring(1)}';
  }

  Widget _buildRecipeContent(BuildContext context) {
    final theme = Theme.of(context);
    final meal = _meal;
    final instructions = meal.instructions.trim();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(meal.name, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (meal.category.isNotEmpty)
                Chip(
                  avatar: const Icon(Icons.category_outlined, size: 18),
                  label: Text(meal.category),
                ),
              if (meal.area.isNotEmpty)
                Chip(
                  avatar: const Icon(Icons.public, size: 18),
                  label: Text(meal.area),
                ),
              if (meal.ingredients.isNotEmpty)
                Chip(
                  avatar: const Icon(Icons.format_list_bulleted, size: 18),
                  label: Text('${meal.ingredients.length} ingredients'),
                ),
            ],
          ),
          const SizedBox(height: 20),
          if (meal.ingredients.isNotEmpty) ...[
            Text('Ingredients', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Column(
                  children: [
                    for (final ingredient in meal.ingredients)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            Icon(
                              Icons.check_circle_outline,
                              size: 18,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _capitalize(ingredient.name),
                                style: theme.textTheme.bodyLarge,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              ingredient.measure,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 20),
          Text('Instructions', style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          if (instructions.isEmpty)
            const Text('No instructions were provided for this recipe.')
          else
            ...instructions
                .split(RegExp(r'\r?\n'))
                .where((line) {
                  return line.trim().isNotEmpty;
                })
                .map(
                  (paragraph) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      paragraph.trim(),
                      style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
                    ),
                  ),
                ),
          if (meal.youtubeUrl.isNotEmpty) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonalIcon(
                onPressed: _openVideo,
                icon: const Icon(Icons.play_circle_outline),
                label: const Text('Watch on YouTube'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
