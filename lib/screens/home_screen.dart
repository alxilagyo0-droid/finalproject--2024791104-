import 'package:flutter/material.dart';

import '../models/category.dart';
import '../models/meal.dart';
import '../services/meal_api.dart';
import '../widgets/meal_card.dart';
import '../widgets/state_views.dart';
import 'meal_detail_screen.dart';
import 'meal_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final MealApi _api = MealApi();

  /// Areas used by the optional area filter (filter.php?a=Italian).
  static const List<String> _areas = <String>[
    'Italian',
    'Japanese',
    'Mexican',
    'Indian',
    'American',
    'French',
    'Thai',
    'Chinese',
    'British',
    'Greek',
  ];

  List<Category> _categories = <Category>[];
  bool _isLoading = true;
  bool _isRandomLoading = false;
  Object? _error;

  /// null means "show the category grid"; otherwise one area is filtered.
  String? _selectedArea;
  List<Meal> _areaMeals = <Meal>[];
  bool _isAreaLoading = false;
  Object? _areaError;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final categories = await _api.fetchCategories();
      if (!mounted) return;
      setState(() {
        _categories = categories;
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

  Future<void> _loadAreaMeals(String area) async {
    setState(() {
      _isAreaLoading = true;
      _areaError = null;
    });

    try {
      final meals = await _api.fetchMealsByArea(area);
      // Ignore a result that arrives after the user picked another area.
      if (!mounted || _selectedArea != area) return;
      setState(() {
        _areaMeals = meals;
        _isAreaLoading = false;
      });
    } catch (error) {
      if (!mounted || _selectedArea != area) return;
      setState(() {
        _areaError = error;
        _isAreaLoading = false;
      });
    }
  }

  void _selectArea(String? area) {
    setState(() {
      _selectedArea = area;
      _areaMeals = <Meal>[];
      _areaError = null;
      _isAreaLoading = false;
    });
    if (area != null) _loadAreaMeals(area);
  }

  void _openCategory(Category category) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => MealListScreen(category: category),
      ),
    );
  }

  void _openMeal(Meal meal) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => MealDetailScreen(meal: meal),
      ),
    );
  }

  Future<void> _openRandomMeal() async {
    setState(() => _isRandomLoading = true);
    try {
      final meal = await _api.fetchRandomMeal();
      if (!mounted) return;
      _openMeal(meal);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(readableError(error))));
    } finally {
      if (mounted) setState(() => _isRandomLoading = false);
    }
  }

  Future<void> _refresh() async {
    final area = _selectedArea;
    if (area == null) {
      await _loadCategories();
    } else {
      await _loadAreaMeals(area);
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _refresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(child: _buildHeader(context)),
          SliverToBoxAdapter(child: _buildAreaFilter(context)),
          ...(_selectedArea == null ? _categorySlivers() : _areaSlivers()),
          const SliverToBoxAdapter(child: SizedBox(height: 16)),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'What are you cooking today?',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          const SizedBox(width: 8),
          FilledButton.tonalIcon(
            onPressed: _isRandomLoading ? null : _openRandomMeal,
            icon: _isRandomLoading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.shuffle),
            label: const Text('Random'),
          ),
        ],
      ),
    );
  }

  Widget _buildAreaFilter(BuildContext context) {
    return SizedBox(
      height: 56,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: ChoiceChip(
              label: const Text('All categories'),
              selected: _selectedArea == null,
              onSelected: (_) => _selectArea(null),
            ),
          ),
          for (final area in _areas)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: ChoiceChip(
                label: Text(area),
                selected: _selectedArea == area,
                onSelected: (selected) {
                  _selectArea(selected ? area : null);
                },
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _categorySlivers() {
    if (_isLoading) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: LoadingView(message: 'Loading categories…'),
        ),
      ];
    }

    if (_error != null) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: apiErrorView(_error, _loadCategories),
        ),
      ];
    }

    if (_categories.isEmpty) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyView(
            icon: Icons.restaurant_menu,
            title: 'No categories found',
            message:
                'TheMealDB did not return any meal categories. '
                'Pull down to try again.',
          ),
        ),
      ];
    }

    return [
      SliverPadding(
        padding: const EdgeInsets.all(12),
        sliver: SliverGrid(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.9,
          ),
          delegate: SliverChildBuilderDelegate((context, index) {
            final category = _categories[index];
            return _CategoryCard(
              category: category,
              onTap: () => _openCategory(category),
            );
          }, childCount: _categories.length),
        ),
      ),
    ];
  }

  List<Widget> _areaSlivers() {
    final area = _selectedArea!;

    if (_isAreaLoading) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: LoadingView(message: 'Loading $area recipes…'),
        ),
      ];
    }

    if (_areaError != null) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: apiErrorView(_areaError, () => _loadAreaMeals(area)),
        ),
      ];
    }

    if (_areaMeals.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyView(
            icon: Icons.public,
            title: 'No $area recipes',
            message:
                'TheMealDB has no recipes from $area right now. '
                'Try another area or the All categories chip.',
          ),
        ),
      ];
    }

    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Text(
            '${_areaMeals.length} ${area.toLowerCase()} '
            'recipe${_areaMeals.length == 1 ? '' : 's'}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ),
      SliverList.builder(
        itemCount: _areaMeals.length,
        itemBuilder: (context, index) {
          final meal = _areaMeals[index];
          return MealCard(meal: meal, onTap: () => _openMeal(meal));
        },
      ),
    ];
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.category, required this.onTap});

  final Category category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Image.network(
                category.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: theme.colorScheme.surfaceContainerHighest,
                    child: Icon(
                      Icons.restaurant_menu,
                      size: 40,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  );
                },
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return Container(
                    color: theme.colorScheme.surfaceContainerHighest,
                    child: const Center(
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Text(
                category.name,
                style: theme.textTheme.titleMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
