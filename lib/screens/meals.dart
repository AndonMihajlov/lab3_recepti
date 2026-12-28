import 'dart:async';

import 'package:flutter/material.dart';

import '../models/category.dart';
import '../models/meal.dart';
import '../services/api_service.dart';
import '../widgets/error_view.dart';
import '../widgets/meal_grid.dart';
import '../widgets/random_recipe_button.dart';
import '../widgets/search_field.dart';

class MealsScreen extends StatefulWidget {
  const MealsScreen({super.key});

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  final ApiService _api = ApiService();

  late Category _category;
  bool _initialized = false;

  List<Meal> _meals = [];
  List<Meal>? _searchResults; // null значи дека не се пребарува
  bool _isLoading = true;
  bool _isSearching = false;
  String? _error;
  String _query = '';
  Timer? _debounce;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Категоријата доаѓа преку arguments од pushNamed, ја читаме само еднаш.
    if (!_initialized) {
      _category = ModalRoute.of(context)!.settings.arguments as Category;
      _initialized = true;
      _loadMeals();
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _loadMeals() async {
    try {
      final meals = await _api.getMealsByCategory(_category.name);
      if (!mounted) return;
      setState(() {
        _meals = meals;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error =
            'Јадењата не може да се вчитаат.\nПровери ја интернет конекцијата.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _retry() {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    _loadMeals();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    final query = value.trim();
    setState(() {
      _query = query;
    });

    if (query.isEmpty) {
      setState(() {
        _searchResults = null;
        _isSearching = false;
      });
      return;
    }

    // Чекаме пола секунда откако ќе престане пишувањето, па тогаш праќаме барање.
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _search(query);
    });
  }

  Future<void> _search(String query) async {
    setState(() {
      _isSearching = true;
    });
    try {
      final results = await _api.searchMealsInCategory(query, _category.name);
      // Ако корисникот во меѓувреме пишал нешто друго, резултатот е застарен.
      if (!mounted || query != _query) return;
      setState(() {
        _searchResults = results;
      });
    } catch (e) {
      if (!mounted || query != _query) return;
      setState(() {
        _searchResults = [];
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Грешка при пребарување.')),
      );
    } finally {
      if (mounted && query == _query) {
        setState(() {
          _isSearching = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
        title: Text(_category.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite),
            tooltip: 'Омилени рецепти',
            onPressed: () => Navigator.pushNamed(context, '/favorites'),
          ),
          const RandomRecipeButton(),
        ],
      ),
      body: Column(
        children: [
          SearchField(
            hint: 'Пребарај јадење во ${_category.name}...',
            onChanged: _onSearchChanged,
          ),
          if (_isSearching) const LinearProgressIndicator(),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return ErrorView(message: _error!, onRetry: _retry);
    }

    final meals = _searchResults ?? _meals;
    if (meals.isEmpty) {
      if (_isSearching) return const SizedBox.shrink();
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            _query.isEmpty
                ? 'Нема јадења во оваа категорија.'
                : 'Нема јадења за „$_query“ во категоријата ${_category.name}.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return MealGrid(meals: meals);
  }
}
