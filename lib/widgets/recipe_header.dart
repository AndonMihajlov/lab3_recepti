import 'package:flutter/material.dart';

import '../models/meal_detail.dart';

class RecipeHeader extends StatelessWidget {
  final MealDetail meal;

  const RecipeHeader({super.key, required this.meal});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: AspectRatio(
            aspectRatio: 1.3,
            child: Image.network(
              meal.thumbnail,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return const Center(child: CircularProgressIndicator());
              },
              errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.restaurant, size: 64),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          meal.name,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            if (meal.category.isNotEmpty)
              _infoChip(Icons.restaurant_menu, meal.category),
            if (meal.area.isNotEmpty) _infoChip(Icons.public, meal.area),
          ],
        ),
      ],
    );
  }

  Widget _infoChip(IconData icon, String label) {
    return Chip(
      avatar: Icon(icon, size: 18, color: Colors.deepOrange),
      label: Text(label),
      backgroundColor: Colors.orange.shade50,
      side: BorderSide(color: Colors.orange.shade200),
    );
  }
}
