import 'package:flutter_test/flutter_test.dart';

import 'package:lab3_recepti/models/meal.dart';
import 'package:lab3_recepti/models/meal_detail.dart';

void main() {
  test('MealDetail.fromJson ги чита состојките и YouTube линкот', () {
    final meal = MealDetail.fromJson({
      'idMeal': '1',
      'strMeal': 'Test',
      'strCategory': 'Seafood',
      'strArea': 'Italian',
      'strInstructions': 'Step 1\r\nStep 2',
      'strMealThumb': 'https://example.com/a.jpg',
      'strYoutube': '',
      'strIngredient1': 'Salt',
      'strMeasure1': '1 tsp',
      'strIngredient2': '',
      'strMeasure2': '',
      'strIngredient3': null,
    });

    expect(meal.ingredients.length, 1);
    expect(meal.ingredients.first.name, 'Salt');
    expect(meal.youtubeUrl, isNull);
    expect(meal.instructions, 'Step 1\nStep 2');
  });

  test('Meal toJson / fromJson го чуваат омилениот рецепт', () {
    final meal = Meal(id: '42', name: 'Pizza', thumbnail: 'https://x/y.jpg');
    final copy = Meal.fromJson(meal.toJson());

    expect(copy.id, '42');
    expect(copy.name, 'Pizza');
    expect(copy.thumbnail, 'https://x/y.jpg');
  });
}
