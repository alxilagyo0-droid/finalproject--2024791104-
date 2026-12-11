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

  /// Waits until the user stops typing before calling the API.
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
    _debounce = Timer(const Duration(milliseconds: 450), () {
      _search(value);
    });
  }

  Future<void> _search(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;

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
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _controller,
            textInputAction: TextInputAction.search,
            onChanged: _onQueryChanged,
            onSubmitted: _search,
            decoration: InputDecoration(
              hintText: 'Search meals, for example “chicken”',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _controller.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear',
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _controller.clear();
                        _onQueryChanged('');
                      },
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
      return const LoadingView(message: 'Searching recipes…');
    }

    if (_error != null) {
      return apiErrorView(
        _error,
        () => _search(
          _submittedQuery.isEmpty ? _controller.text : _submittedQuery,
        ),
      );
    }

    if (!_hasSearched) {
      return const EmptyView(
        icon: Icons.search,
        title: 'Find a recipe',
        message: 'Type a meal name above to search TheMealDB.',
      );
    }

    if (_results.isEmpty) {
      return EmptyView(
        icon: Icons.search_off,
        title: 'No meals found',
        message:
            'Nothing matched “$_submittedQuery”. '
            'Try a shorter word, for example “beef” instead of “beef stew”.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 6),
      itemCount: _results.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Text(
              '${_results.length} result${_results.length == 1 ? '' : 's'} '
              'for “$_submittedQuery”',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          );
        }
        final meal = _results[index - 1];
        return MealCard(meal: meal, onTap: () => _openMeal(meal));
      },
    );
  }
}
