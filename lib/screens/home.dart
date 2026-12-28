import 'package:flutter/material.dart';

import '../models/category.dart';
import '../services/api_service.dart';
import '../widgets/category_card.dart';
import '../widgets/error_view.dart';
import '../widgets/random_recipe_button.dart';
import '../widgets/search_field.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _api = ApiService();

  List<Category> _categories = [];
  bool _isLoading = true;
  String? _error;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final categories = await _api.getCategories();
      if (!mounted) return;
      setState(() {
        _categories = categories;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error =
            'Категориите не може да се вчитаат.\nПровери ја интернет конекцијата.';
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
    _loadCategories();
  }

  @override
  Widget build(BuildContext context) {
    // Пребарувањето на категории е локално, по име.
    final filtered = _categories
        .where((c) => c.name.toLowerCase().contains(_query.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
        title: const Text('Категории'),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite),
            tooltip: 'Омилени рецепти',
            onPressed: () => Navigator.pushNamed(context, '/favorites'),
          ),
          IconButton(
            icon: const Icon(Icons.notifications),
            tooltip: 'Потсетник',
            onPressed: () => Navigator.pushNamed(context, '/reminder'),
          ),
          const RandomRecipeButton(),
        ],
      ),
      body: Column(
        children: [
          SearchField(
            hint: 'Пребарај категорија...',
            onChanged: (value) {
              setState(() {
                _query = value.trim();
              });
            },
          ),
          Expanded(child: _buildBody(filtered)),
        ],
      ),
    );
  }

  Widget _buildBody(List<Category> filtered) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return ErrorView(message: _error!, onRetry: _retry);
    }
    if (filtered.isEmpty) {
      return Center(child: Text('Нема категорија „$_query“'));
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        return CategoryCard(category: filtered[index]);
      },
    );
  }
}
