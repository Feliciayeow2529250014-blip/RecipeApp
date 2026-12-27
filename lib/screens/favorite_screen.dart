import 'package:flutter/material.dart';

import '../widgets/recipe_card.dart';
import '../widgets/recipe_model.dart';

class FavoriteScreen extends StatefulWidget {
  FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  final List<RecipeModel> _sampleSavedRecipes = [
    RecipeModel(
      id: '11111111-1111-1111-1111-111111111111',
      title: 'Roasted Vegetable Quinoa Bowl',
      description: 'Healthy roasted sweet potatoes, quinoa, and chickpeas.',
      categoryName: 'Vegetarian',
      cookingTime: 30,
      imageUrl: Uri.https(
        'themealdb.com',
        '/images/media/meals/vptwyt1511450962.jpg',
      ).toString(),
      ingredients: ['Sweet potatoes', 'Quinoa', 'Chickpeas'],
      isSaved: true,
    ),
    RecipeModel(
      id: '22222222-2222-2222-2222-222222222222',
      title: 'Creamy Tomato Pasta',
      description: 'Rich tomato cream pasta with fresh basil leaves.',
      categoryName: 'Pasta',
      cookingTime: 20,
      imageUrl:
          'https://www.themealdb.com/images/media/meals/ustsqw1468250014.jpg',
      ingredients: ['Pasta', 'Tomatoes', 'Basil'],
      isSaved: true,
    ),
    RecipeModel(
      id: '33333333-3333-3333-3333-333333333333',
      title: 'Lemon Herb Salmon',
      description: 'Pan-seared salmon with roasted asparagus and lemon.',
      categoryName: 'Seafood',
      cookingTime: 25,
      imageUrl: 'https://www.themealdb.com/images/media/meals/1548772327.jpg',
      ingredients: ['Salmon', 'Asparagus', 'Lemon'],
      isSaved: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F4),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              const Text(
                'PantryPick',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1F2421),
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Your favorite recipes',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 12),

              // Daftar Kartu Resep
              Expanded(
                child: ListView.builder(
                  itemCount: _sampleSavedRecipes.length,
                  itemBuilder: (context, index) {
                    final recipe = _sampleSavedRecipes[index];
                    return RecipeCard(
                      recipe: recipe,
                      onFavoriteTap: () {
                        setState(() {
                          // Nanti di sini panggil RPC removeSavedRecipes / addSavedRecipes
                          recipe.isSaved = !recipe.isSaved;
                        });
                      },
                      onTap: () {
                        // Navigasi ke detail resep dengan mengirim objek `recipe`
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
