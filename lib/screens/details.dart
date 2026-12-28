import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../models/meal_detail.dart';
import '../services/api_service.dart';
import '../widgets/error_view.dart';
import '../widgets/favorite_button.dart';
import '../widgets/ingredients_card.dart';
import '../widgets/instructions_card.dart';
import '../widgets/recipe_header.dart';
import '../widgets/youtube_button.dart';

// Ако arguments е id на јадење, се вчитува тој рецепт (lookup.php).
// Ако arguments е null, се вчитува рандом рецепт (random.php).
class MealDetailsScreen extends StatefulWidget {
  const MealDetailsScreen({super.key});

  @override
  State<MealDetailsScreen> createState() => _MealDetailsScreenState();
}

class _MealDetailsScreenState extends State<MealDetailsScreen> {
  final ApiService _api = ApiService();

  String? _mealId;
  bool _initialized = false;

  MealDetail? _meal;
  bool _isLoading = true;
  String? _error;

  bool get _isRandom => _mealId == null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _mealId = ModalRoute.of(context)!.settings.arguments as String?;
      _initialized = true;
      _loadMeal();
    }
  }

  Future<void> _loadMeal() async {
    try {
      final meal = _isRandom
          ? await _api.getRandomMeal()
          : await _api.getMealDetails(_mealId!);
      if (!mounted) return;
      setState(() {
        _meal = meal;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error =
            'Рецептот не може да се вчита.\nПровери ја интернет конекцијата.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _reload() {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    _loadMeal();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
        title: Text(_isRandom ? 'Рецепт на денот' : (_meal?.name ?? 'Рецепт')),
        actions: [
          if (_meal != null)
            FavoriteButton(
              meal: Meal(
                id: _meal!.id,
                name: _meal!.name,
                thumbnail: _meal!.thumbnail,
              ),
              inactiveColor: Colors.white,
              activeColor: Colors.white,
            ),
          if (_isRandom)
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Друг рандом рецепт',
              onPressed: _isLoading ? null : _reload,
            ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return ErrorView(message: _error!, onRetry: _reload);
    }

    final meal = _meal!;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RecipeHeader(meal: meal),
          const SizedBox(height: 20),
          IngredientsCard(ingredients: meal.ingredients),
          const SizedBox(height: 16),
          InstructionsCard(instructions: meal.instructions),
          if (meal.youtubeUrl != null) ...[
            const SizedBox(height: 16),
            YoutubeButton(url: meal.youtubeUrl!),
          ],
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
