import 'package:app2/drink.dart';
import 'package:app2/drink_detail_screen.dart';
import 'package:app2/favorite_button.dart';
import 'package:app2/pulsing_logo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the logo keeps changing size', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: PulsingLogo()));
    ScaleTransition logo() => tester.widget(
      find.descendant(
        of: find.byType(PulsingLogo),
        matching: find.byType(ScaleTransition),
      ),
    );

    expect(logo().scale.value, 1.0);
    await tester.pump(const Duration(milliseconds: 500));
    expect(logo().scale.value, greaterThan(1.0));
  });

  testWidgets('the heart swaps with an animation', (tester) async {
    var favorite = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => FavoriteButton(
              isFavorite: favorite,
              onPressed: () => setState(() => favorite = !favorite),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byType(FavoriteButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    // Halfway through, the old and the new heart are both on screen.
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
    expect(find.byIcon(Icons.favorite), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.favorite_border), findsNothing);
  });

  testWidgets('the detail screen shows the drink inside a Hero', (
    tester,
  ) async {
    final drink = Drink(
      id: 7,
      name: 'Latte',
      description: 'Milky',
      ingredients: 'Espresso, Milk',
      imageUrl: '',
    );
    await tester.pumpWidget(MaterialApp(home: DrinkDetailScreen(drink: drink)));
    await tester.pumpAndSettle();

    expect(tester.widget<Hero>(find.byType(Hero)).tag, 'drink-7');
    expect(find.text('Espresso, Milk'), findsOneWidget);
  });
}
