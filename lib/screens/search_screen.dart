
import 'dart:async';

import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../widgets/meal_card.dart';
import '../widgets/state_views.dart';
import 'meal_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final MealApi _api = MealApi();
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;

  List<Meal> _results = <Meal>[];
  String _submittedQuery = '';
  bool _isLoading = false;
  bool _hasSearched = false;
  Object? _error;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();

    if (value.trim().isEmpty) {
      setState(() {
        _results = <Meal>[];
        _hasSearched = false;
        _error = null;
        _isLoading = false;
      });
      return;
    }

    _debounce = Timer(
      const Duration(milliseconds: 450),
      () => _search(value),
    );
  }

  Future<void> _search(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;

    _debounce?.cancel();

    setState(() {
      _isLoading = true;
      _error = null;
      _submittedQuery = trimmed;
    });

    try {
      final meals = await _api.searchMeals(trimmed);

      if (!mounted) return;

      setState(() {
        _results = meals;
        _isLoading = false;
        _hasSearched = true;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _error = error;
        _isLoading = false;
        _hasSearched = true;
      });
    }
  }

  void _openMeal(Meal meal) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => MealDetailScreen(meal: meal),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: TextField(
            controller: _controller,
            textInputAction: TextInputAction.search,
            onChanged: _onQueryChanged,
            onSubmitted: _search,
            decoration: InputDecoration(
              hintText: 'Search your favorite recipes...',
              hintStyle: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 14,
              ),
              prefixIcon: Icon(
                Icons.search_rounded,
                color: colors.primary,
              ),
              suffixIcon: _controller.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        _debounce?.cancel();
                        _controller.clear();
                        setState(() {
                          _results = <Meal>[];
                          _hasSearched = false;
                          _error = null;
                          _isLoading = false;
                          _submittedQuery = '';
                        });
                      },
                    ),
              filled: true,
              fillColor: colors.surfaceContainerHighest,
              contentPadding: const EdgeInsets.symmetric(
                vertical: 17,
                horizontal: 16,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide(
                  color: colors.primary,
                  width: 1.5,
                ),
              ),
            ),
          ),
        ),
        Expanded(child: _buildBody()),
      ],
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const LoadingView(
        message: 'Finding delicious recipes...',
      );
    }

    if (_error != null) {
      return apiErrorView(
        _error,
        () => _search(
          _submittedQuery.isEmpty
              ? _controller.text
              : _submittedQuery,
        ),
      );
    }

    if (!_hasSearched) {
      return const EmptyView(
        icon: Icons.restaurant_menu_rounded,
        title: 'Discover delicious meals',
        message:
            'Search for your favorite food and find recipes to cook.',
      );
    }

    if (_results.isEmpty) {
      return EmptyView(
        icon: Icons.search_off_rounded,
        title: 'No recipes found',
        message:
            'Nothing matched "$_submittedQuery". '
            'Try another meal name, such as chicken or beef.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: _results.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
            child: Row(
              children: [
                Icon(
                  Icons.restaurant_rounded,
                  color: Theme.of(context).colorScheme.primary,
                  size: 19,
                ),
                const SizedBox(width: 8),
                Text(
                  '${_results.length} recipes found',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
          );
        }

        final meal = _results[index - 1];

        return MealCard(
          meal: meal,
          onTap: () => _openMeal(meal),
        );
      },
    );
  }
}
