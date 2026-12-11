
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

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(readableError(error))),
      );
    } finally {
      if (mounted) {
        setState(() => _isRandomLoading = false);
      }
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
      color: Theme.of(context).colorScheme.primary,
      onRefresh: _refresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(child: _buildHeader(context)),
          SliverToBoxAdapter(child: _buildAreaFilter(context)),
          ...(_selectedArea == null
              ? _categorySlivers()
              : _areaSlivers()),
          const SliverToBoxAdapter(
            child: SizedBox(height: 24),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'NISCHAL KITCHEN',
            style: theme.textTheme.labelMedium?.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  'What are you cooking today?',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    height: 1.2,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              FilledButton.icon(
                onPressed:
                    _isRandomLoading ? null : _openRandomMeal,
                icon: _isRandomLoading
                    ? const SizedBox(
                        width: 17,
                        height: 17,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.shuffle_rounded),
                label: const Text('Random'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Explore recipes and discover something delicious.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAreaFilter(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return SizedBox(
      height: 56,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 6,
        ),
        children: [
          _buildChip(
            label: 'All',
            selected: _selectedArea == null,
            onSelected: () => _selectArea(null),
          ),
          for (final area in _areas)
            _buildChip(
              label: area,
              selected: _selectedArea == area,
              onSelected: () {
                _selectArea(
                  _selectedArea == area ? null : area,
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildChip({
    required String label,
    required bool selected,
    required VoidCallback onSelected,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onSelected(),
        showCheckmark: false,
        selectedColor: Theme.of(context).colorScheme.primary,
        backgroundColor:
            Theme.of(context).colorScheme.surfaceContainerHighest,
        labelStyle: TextStyle(
          color: selected
              ? Theme.of(context).colorScheme.onPrimary
              : Theme.of(context).colorScheme.onSurface,
          fontWeight: selected ? FontWeight.bold : FontWeight.normal,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide.none,
        ),
      ),
    );
  }

  List<Widget> _categorySlivers() {
    if (_isLoading) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: LoadingView(
            message: 'Preparing delicious recipes...',
          ),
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
                'Pull down to refresh and try again.',
          ),
        ),
      ];
    }

    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 4),
          child: Text(
            'Explore Categories',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.all(14),
        sliver: SliverGrid(
          gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: 0.88,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final category = _categories[index];

              return _CategoryCard(
                category: category,
                onTap: () => _openCategory(category),
              );
            },
            childCount: _categories.length,
          ),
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
          child: LoadingView(
            message: 'Finding $area recipes...',
          ),
        ),
      ];
    }

    if (_areaError != null) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: apiErrorView(
            _areaError,
            () => _loadAreaMeals(area),
          ),
        ),
      ];
    }

    if (_areaMeals.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyView(
            icon: Icons.public_rounded,
            title: 'No $area recipes',
            message:
                'Try another cuisine or select All.',
          ),
        ),
      ];
    }

    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
          child: Text(
            '${_areaMeals.length} ${area.toLowerCase()} '
            'recipe${_areaMeals.length == 1 ? '' : 's'}',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ),
      ),
      SliverList.builder(
        itemCount: _areaMeals.length,
        itemBuilder: (context, index) {
          final meal = _areaMeals[index];

          return MealCard(
            meal: meal,
            onTap: () => _openMeal(meal),
          );
        },
      ),
    ];
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.category,
    required this.onTap,
  });

  final Category category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 2,
      clipBehavior: Clip.antiAlias,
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
                      Icons.restaurant_menu_rounded,
                      size: 42,
                      color: theme.colorScheme.primary,
                    ),
                  );
                },
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;

                  return Container(
                    color: theme.colorScheme.surfaceContainerHighest,
                    child: Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
              child: Text(
                category.name,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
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
