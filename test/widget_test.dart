import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_explorer/models/meal.dart';
import 'package:recipe_explorer/widgets/meal_card.dart';
import 'package:recipe_explorer/widgets/state_views.dart';

void main() {
  testWidgets('MealCard shows the meal name and handles taps', (tester) async {
    var tapped = false;
    const meal = Meal(
      id: '1',
      name: 'Teriyaki Chicken Casserole',
      imageUrl: '',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MealCard(meal: meal, onTap: () => tapped = true),
        ),
      ),
    );

    expect(find.text('Teriyaki Chicken Casserole'), findsOneWidget);

    await tester.tap(find.text('Teriyaki Chicken Casserole'));
    await tester.pump();
    expect(tapped, isTrue);
  });

  testWidgets('ErrorView shows a readable message and Retry button', (
    tester,
  ) async {
    var retried = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ErrorView(
            message: 'Could not connect to TheMealDB.',
            onRetry: () => retried = true,
          ),
        ),
      ),
    );

    expect(find.text('Unable to load recipes'), findsOneWidget);
    expect(find.text('Could not connect to TheMealDB.'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(retried, isTrue);
  });

  testWidgets('EmptyView explains what is missing', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: EmptyView(
            icon: Icons.search_off,
            title: 'No meals found',
            message: 'Nothing matched “xyz”.',
          ),
        ),
      ),
    );

    expect(find.text('No meals found'), findsOneWidget);
    expect(find.text('Nothing matched “xyz”.'), findsOneWidget);
  });

  testWidgets('LoadingView shows a progress indicator', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: LoadingView(message: 'Loading categories…')),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Loading categories…'), findsOneWidget);
  });
}
