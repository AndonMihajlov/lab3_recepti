import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal.dart';
import '../models/meal_detail.dart';

class ApiService {
  static const String _baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  Future<Map<String, dynamic>> _get(String path) async {
    final response = await http.get(Uri.parse('$_baseUrl/$path'));
    if (response.statusCode != 200) {
      throw Exception('Грешка при вчитување (${response.statusCode})');
    }
    return json.decode(response.body) as Map<String, dynamic>;
  }

  // categories.php
  Future<List<Category>> getCategories() async {
    final data = await _get('categories.php');
    final List<dynamic> list = data['categories'] ?? [];
    return list.map((item) => Category.fromJson(item)).toList();
  }

  // filter.php?c={category}
  Future<List<Meal>> getMealsByCategory(String category) async {
    final data =
        await _get('filter.php?c=${Uri.encodeQueryComponent(category)}');
    // Кога нема резултати, API-то враќа "meals": null.
    final List<dynamic> list = data['meals'] ?? [];
    return list.map((item) => Meal.fromJson(item)).toList();
  }

  // search.php?s={query}, па ги оставаме само јадењата од избраната категорија.
  Future<List<Meal>> searchMealsInCategory(
      String query, String category) async {
    final data = await _get('search.php?s=${Uri.encodeQueryComponent(query)}');
    final List<dynamic> list = data['meals'] ?? [];
    return list
        .where((item) => item['strCategory'] == category)
        .map((item) => Meal.fromJson(item))
        .toList();
  }

  // lookup.php?i={id}
  Future<MealDetail> getMealDetails(String id) async {
    final data = await _get('lookup.php?i=${Uri.encodeQueryComponent(id)}');
    final List<dynamic> list = data['meals'] ?? [];
    if (list.isEmpty) {
      throw Exception('Рецептот не е пронајден');
    }
    return MealDetail.fromJson(list.first);
  }

  // random.php
  Future<MealDetail> getRandomMeal() async {
    final data = await _get('random.php');
    final List<dynamic> list = data['meals'] ?? [];
    if (list.isEmpty) {
      throw Exception('Нема рандом рецепт');
    }
    return MealDetail.fromJson(list.first);
  }
}
