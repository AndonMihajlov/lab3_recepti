import 'ingredient.dart';

// Целосен рецепт од lookup.php и random.php.
class MealDetail {
  final String id;
  final String name;
  final String category;
  final String area;
  final String instructions;
  final String thumbnail;
  final String? youtubeUrl;
  final List<Ingredient> ingredients;

  MealDetail({
    required this.id,
    required this.name,
    required this.category,
    required this.area,
    required this.instructions,
    required this.thumbnail,
    required this.youtubeUrl,
    required this.ingredients,
  });

  factory MealDetail.fromJson(Map<String, dynamic> data) {
    // API-то враќа strIngredient1..20 и strMeasure1..20, празните ги прескокнуваме.
    final List<Ingredient> ingredients = [];
    for (var i = 1; i <= 20; i++) {
      final name = (data['strIngredient$i'] as String?)?.trim() ?? '';
      final measure = (data['strMeasure$i'] as String?)?.trim() ?? '';
      if (name.isNotEmpty) {
        ingredients.add(Ingredient(name: name, measure: measure));
      }
    }

    final youtube = (data['strYoutube'] as String?)?.trim() ?? '';

    return MealDetail(
      id: data['idMeal'],
      name: data['strMeal'],
      category: data['strCategory'] ?? '',
      area: data['strArea'] ?? '',
      instructions:
          (data['strInstructions'] ?? '').replaceAll('\r\n', '\n').trim(),
      thumbnail: data['strMealThumb'],
      youtubeUrl: youtube.isEmpty ? null : youtube,
      ingredients: ingredients,
    );
  }
}
