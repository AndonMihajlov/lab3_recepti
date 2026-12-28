import 'package:flutter/material.dart';

// Копче во AppBar што отвора рандом рецепт.
// Се праќа arguments: null, па деталниот екран користи random.php.
class RandomRecipeButton extends StatelessWidget {
  const RandomRecipeButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.casino),
      tooltip: 'Рандом рецепт на денот',
      onPressed: () {
        Navigator.pushNamed(context, '/details', arguments: null);
      },
    );
  }
}
