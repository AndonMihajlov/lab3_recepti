import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/favorites_service.dart';

// Срце за додавање/отстранување од омилени.
// ListenableBuilder го прецртува копчето секогаш кога ќе се смени листата омилени.
class FavoriteButton extends StatelessWidget {
  final Meal meal;
  final Color inactiveColor;
  final Color activeColor;

  const FavoriteButton({
    super.key,
    required this.meal,
    this.inactiveColor = Colors.grey,
    this.activeColor = Colors.red,
  });

  @override
  Widget build(BuildContext context) {
    final favorites = FavoritesService.instance;

    return ListenableBuilder(
      listenable: favorites,
      builder: (context, _) {
        final isFavorite = favorites.isFavorite(meal.id);
        return IconButton(
          icon: Icon(
            isFavorite ? Icons.favorite : Icons.favorite_border,
            color: isFavorite ? activeColor : inactiveColor,
          ),
          tooltip: isFavorite ? 'Отстрани од омилени' : 'Додај во омилени',
          onPressed: () {
            favorites.toggle(meal);
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  duration: const Duration(seconds: 1),
                  content: Text(
                    isFavorite
                        ? '${meal.name} е отстранет од омилени'
                        : '${meal.name} е додаден во омилени ❤',
                  ),
                ),
              );
          },
        );
      },
    );
  }
}
