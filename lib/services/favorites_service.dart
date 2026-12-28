import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/meal.dart';

// Ги чува омилените рецепти и ги известува екраните кога ќе се сменат.
// Листата се зачувува во shared_preferences, па останува и по затворање на апликацијата.
class FavoritesService extends ChangeNotifier {
  FavoritesService._();
  static final FavoritesService instance = FavoritesService._();

  static const String _storageKey = 'favorite_meals';

  final List<Meal> _favorites = [];

  List<Meal> get favorites => List.unmodifiable(_favorites);

  bool isFavorite(String mealId) => _favorites.any((m) => m.id == mealId);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null) return;

    final List<dynamic> list = json.decode(raw);
    _favorites
      ..clear()
      ..addAll(list.map((item) => Meal.fromJson(item)));
    notifyListeners();
  }

  Future<void> toggle(Meal meal) async {
    if (isFavorite(meal.id)) {
      _favorites.removeWhere((m) => m.id == meal.id);
    } else {
      _favorites.add(meal);
    }
    notifyListeners();
    await _save();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      json.encode(_favorites.map((m) => m.toJson()).toList()),
    );
  }
}
