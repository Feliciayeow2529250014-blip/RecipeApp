import 'package:flutter/material.dart';
import 'package:pantrypick/services/database_manager.dart';
import 'package:pantrypick/widgets/detail_recipe_screen.dart';

class SavedRecipeScreen extends StatefulWidget {
  const SavedRecipeScreen({super.key});

  @override
  State<SavedRecipeScreen> createState() => _SavedRecipeScreenState();
}

class _SavedRecipeScreenState extends State<SavedRecipeScreen> {
  final DatabaseManager db = DatabaseManager();
  final Set<String> _unsavedIds = {};
  final Set<String> _updatingSaves = {};
  late Future<List> _recipesFuture;

  @override
  void initState() {
    super.initState();
    _recipesFuture = _loadSavedRecipes();
  }

  Future<List> _loadSavedRecipes() async {
    final recipes = await db.getSavedRecipes();
    return recipes
        .map((recipe) => Map<String, dynamic>.from(recipe as Map))
        .toList();
  }

  Future<void> _reloadSavedRecipes() async {
    final future = _loadSavedRecipes();
    setState(() {
      _unsavedIds.clear();
      _recipesFuture = future;
    });
    await future;
  }

  Future<void> _toggleSavedRecipe(String recipeId) async {
    if (_updatingSaves.contains(recipeId)) return;

    final isCurrentlyUnsaved = _unsavedIds.contains(recipeId);
    setState(() => _updatingSaves.add(recipeId));

    try {
      final succeeded = isCurrentlyUnsaved
          ? await db.addSavedRecipes(recipeId)
          : await db.removeSavedRecipes(recipeId);

      if (!succeeded) {
        throw StateError('The saved recipe state could not be updated.');
      }

      if (!mounted) return;
      setState(() {
        if (isCurrentlyUnsaved) {
          _unsavedIds.remove(recipeId);
        } else {
          _unsavedIds.add(recipeId);
        }
      });
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to update saved recipe.')),
        );
      }
    } finally {
      if (mounted && _updatingSaves.contains(recipeId)) {
        setState(() => _updatingSaves.remove(recipeId));
      }
    }
  }

  String _formatCookingTime(dynamic value) {
    final totalMinutes = (value as num).toInt();
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;

    if (hours == 0) {
      return '$minutes min';
    }
    if (minutes == 0) {
      return '$hours ${hours == 1 ? 'hour' : 'hours'}';
    }
    return '$hours ${hours == 1 ? 'hour' : 'hours'} $minutes min';
  }

  Future<void> _openRecipe(Map<String, dynamic> recipe) async {
    final recipeId = recipe['id'] as String;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final detail = await db.getDetailRecipe(recipeId);
      if (!mounted) return;

      Navigator.of(context).pop();
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => DetailRecipeScreen(
            title: detail['title'],
            description: detail['description'],
            imageUrl: detail['image_url'],
            cookingTime: (detail['cooking_time'] as num).toInt(),
            categoryName: detail['category'],
            ingredients: List.from(detail['ingredients']),
            instructions: detail['instructions'],
            initialLikeCount: (detail['like_count'] as num).toInt(),
            initialSaveCount: (detail['save_count'] as num).toInt(),
            initialIsLiked: detail['is_liked'] as bool,
            initialIsSaved: detail['is_saved'] as bool,
            authorId: detail['author_id'],
            authorName: detail['author_name'],
            authorPhotoUrl: detail['author_image'],
            authorFollowers: (detail['author_follower_count'] as num).toInt(),
            initialIsFollowing: detail['is_following'] as bool,
            isOwnRecipe: detail['is_own_recipe'] as bool,
            onToggleLike: (isNowLiked) async {
              isNowLiked ? await db.addLikeRecipes(recipeId) : await db.removeLikeRecipes(recipeId);
            },
            onToggleSave: (isNowSaved) async {
              isNowSaved ? await db.addSavedRecipes(recipeId) : await db.removeSavedRecipes(recipeId);
            },
            onToggleFollow: (isNowFollowing) async {
              isNowFollowing  ? await db.addUserFollower(detail['author_id']) : await db.removeUserFollower(detail['author_id']);
            },
          ),
        ),
      );
      if (mounted) _reloadSavedRecipes();
    } catch (_) {
      if (!mounted) return;

      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to load recipe details.')),
      );
    }
  }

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
              const SizedBox(height: 32),
              const Text(
                'PantryPick',
                style: TextStyle(
                  fontFamily: 'Viga',
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1F2421),
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Your favorite recipes',
                style: TextStyle(
                  fontFamily: 'Viga',
                  fontSize: 17,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: RefreshIndicator(
                  color: const Color(0xFF506A57),
                  onRefresh: _reloadSavedRecipes,
                  child: FutureBuilder<List>(
                    future: _recipesFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (snapshot.hasError) {
                        return ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            SizedBox(
                              height: MediaQuery.of(context).size.height * 0.5,
                              child: Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text('Failed to load saved recipes.'),
                                    const SizedBox(height: 8),
                                    TextButton(
                                      onPressed: _reloadSavedRecipes,
                                      child: const Text('Try again'),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        );
                      }

                      final recipes = snapshot.data ?? [];
                      if (recipes.isEmpty) {
                        return ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            SizedBox(
                              height: MediaQuery.of(context).size.height * 0.5,
                              child: const Center(
                                child: Text(
                                  'You have no saved recipes yet.',
                                  style: TextStyle(
                                    fontFamily: 'Viga',
                                    color: Color(0xFF666B63),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      }

                      return ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: 16),
                        itemCount: recipes.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 24),
                        itemBuilder: (context, index) {
                          final recipe = recipes[index];
                          return _buildRecipeCard(recipe);
                        },
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecipeCard(Map<String, dynamic> recipe) {
    final recipeId = recipe['id'] as String;
    final imageUrl = recipe['image_url'] as String? ?? '';
    final ingredients = (recipe['ingredients'] as List? ?? [])
        .map((ingredient) => ingredient.toString())
        .toList();

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(30),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openRecipe(recipe),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 100,
              width: double.infinity,
              child: Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  color: const Color(0xFFE8ECE6),
                  child: const Icon(
                    Icons.restaurant,
                    color: Color(0xFF666B63),
                    size: 32,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _buildBadge(
                        recipe['category']?.toString() ?? 'General',
                        background: const Color(0xFFE5ECE5),
                        foreground: const Color(0xFF506A57),
                      ),
                      const SizedBox(width: 10),
                      _buildBadge(
                        _formatCookingTime(recipe['cooking_time']),
                        background: const Color(0xFFF1F0EC),
                        foreground: const Color(0xFF85857F),
                      ),
                      const Spacer(),
                      _buildSaveToggleButton(recipeId),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    recipe['title'] as String,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Viga',
                      color: Color(0xFF252823),
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: ingredients.take(3).map((ingredient) {
                      return _buildBadge(
                        ingredient,
                        background: const Color(0xFFF1F0EC),
                        foreground: const Color(0xFF252823),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSaveToggleButton(String recipeId) {
    final isUpdating = _updatingSaves.contains(recipeId);
    final isUnsaved = _unsavedIds.contains(recipeId);

    return Tooltip(
      message: isUnsaved ? 'Save recipe' : 'Remove saved recipe',
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: isUpdating ? null : () => _toggleSavedRecipe(recipeId),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: const BoxDecoration(
            color: Color(0xFFF8F7F4),
            shape: BoxShape.circle,
          ),
          child: isUpdating
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Color(0xFF506A57),
                  ),
                )
              : Icon(
                  isUnsaved ? Icons.bookmark_border : Icons.bookmark,
                  color: isUnsaved
                      ? const Color(0xFF666B63)
                      : const Color(0xFF506A57),
                  size: 20,
                ),
        ),
      ),
    );
  }

  Widget _buildBadge(
    String label, {
    required Color background,
    required Color foreground,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Viga',
          color: foreground,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}