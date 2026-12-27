class RecipeModel {
  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final String instructions;
  final int cookingTime; // Sesuai SQL: cooking_time INT
  final String categoryName; // Dari relasi tabel category(name)
  final List<String> ingredients; // Dari relasi recipe_ingredients -> ingredients(name)
  bool isSaved; // Status di tabel user_saved_recipes (ikon love merah)

  RecipeModel({
    required this.id,
    required this.title,
    this.description = '',
    required this.imageUrl,
    this.instructions = '',
    required this.cookingTime,
    required this.categoryName,
    required this.ingredients,
    this.isSaved = true,
  });

  // Parser siap pakai ketika nanti mengambil data dari Supabase (user_saved_recipes)
  factory RecipeModel.fromSavedJson(Map<String, dynamic> json) {
    final recipeData = json['recipes'] ?? json;
    final categoryData = recipeData['category'];
    final rawIngredients =
        recipeData['recipe_ingredients'] as List<dynamic>? ?? [];

    final ingredientNames = rawIngredients
        .map((item) {
          return (item['ingredients']?['name'] ?? '').toString();
        })
        .where((name) => name.isNotEmpty)
        .toList();

    return RecipeModel(
      id: recipeData['id'] ?? '',
      title: recipeData['title'] ?? 'Untitled Recipe',
      description: recipeData['description'] ?? '',
      imageUrl: recipeData['image_url'] ?? '',
      instructions: recipeData['instructions'] ?? '',
      cookingTime: recipeData['cooking_time'] ?? 0,
      categoryName: categoryData != null
          ? (categoryData['name'] ?? 'General')
          : 'General',
      ingredients: ingredientNames,
      isSaved: true,
    );
  }
}
