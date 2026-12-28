import 'package:flutter/material.dart';

import '../models/ingredient.dart';

class IngredientsCard extends StatelessWidget {
  final List<Ingredient> ingredients;

  const IngredientsCard({super.key, required this.ingredients});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.shopping_basket, color: Colors.deepOrange),
                const SizedBox(width: 8),
                Text(
                  'Состојки (${ingredients.length})',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...ingredients.map(_ingredientRow),
          ],
        ),
      ),
    );
  }

  Widget _ingredientRow(Ingredient ingredient) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 3),
            child: Icon(Icons.check_circle, size: 16, color: Colors.green),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              ingredient.name,
              style: const TextStyle(fontSize: 15),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            ingredient.measure,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }
}
