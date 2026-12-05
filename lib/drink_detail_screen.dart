import 'package:flutter/material.dart';

import 'coffee_image.dart';
import 'drink.dart';

/// The same Hero tag is used in the menu list and here.
String drinkHeroTag(Drink drink) => 'drink-${drink.id}';

/// Opened by tapping a drink: its picture flies here from the list.
class DrinkDetailScreen extends StatelessWidget {
  const DrinkDetailScreen({super.key, required this.drink});

  final Drink drink;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(drink.name)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: Hero(
                tag: drinkHeroTag(drink),
                child: CoffeeImage(url: drink.imageUrl, width: 250),
              ),
            ),
            const SizedBox(height: 16),
            Text(drink.name, style: text.headlineSmall),
            const SizedBox(height: 8),
            Text(drink.description),
            const SizedBox(height: 16),
            Text('Ingredients', style: text.titleMedium),
            Text(drink.ingredients),
          ],
        ),
      ),
    );
  }
}
