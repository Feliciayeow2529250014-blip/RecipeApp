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
  final Map<String, Future<Map<String, dynamic>>> _recipeDetails = {};
  final Set<String> _updatingLikes = {};
  final Set<String> _updatingSaves = {};
  late Future<List<Map<String, dynamic>>> _recipesFuture;

  @override
  void initState() {
    super.initState();
    _recipesFuture = _loadSavedRecipes();
  }

  Future<List<Map<String, dynamic>>> _loadSavedRecipes() async {
    final recipes = await db.getSavedRecipes();
    return recipes
        .map((recipe) => Map<String, dynamic>.from(recipe as Map))
        .toList();
  }

  void _reloadSavedRecipes() {
    setState(() {
      _recipeDetails.clear();
      _recipesFuture = _loadSavedRecipes();
    });
  }

  Future<Map<String, dynamic>> _getRecipeDetail(String recipeId) {
    return _recipeDetails.putIfAbsent(recipeId, () async {
      final detail = await db.getDetailRecipe(recipeId);
      return Map<String, dynamic>.from(detail as Map);
    });
  }

  Future<void> _toggleLike(String recipeId, Map<String, dynamic> detail) async {
    if (_updatingLikes.contains(recipeId)) return;

    final isNowLiked = !(detail['is_liked'] as bool);
    setState(() => _updatingLikes.add(recipeId));
    try {
      final succeeded = isNowLiked
          ? await db.addLikeRecipes(recipeId)
          : await db.removeLikeRecipes(recipeId);
      if (!succeeded) {
        throw StateError('The recipe like could not be updated.');
      }

      final updatedDetail = Map<String, dynamic>.from(detail)
        ..['is_liked'] = isNowLiked
        ..['like_count'] =
            (detail['like_count'] as num).toInt() + (isNowLiked ? 1 : -1);
      if (updatedDetail['like_count'] < 0) updatedDetail['like_count'] = 0;
      _recipeDetails[recipeId] = Future.value(updatedDetail);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to update recipe like.')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _updatingLikes.remove(recipeId));
      }
    }
  }

  Future<void> _toggleSaved(
    String recipeId,
    Map<String, dynamic> detail,
  ) async {
    if (_updatingSaves.contains(recipeId)) return;

    final isNowSaved = !(detail['is_saved'] as bool);
    setState(() => _updatingSaves.add(recipeId));
    try {
      final succeeded = isNowSaved
          ? await db.addSavedRecipes(recipeId)
          : await db.removeSavedRecipes(recipeId);
      if (!succeeded) {
        throw StateError('The saved recipe state could not be updated.');
      }

      if (!isNowSaved) {
        _reloadSavedRecipes();
        return;
      }

      final updatedDetail = Map<String, dynamic>.from(detail)
        ..['is_saved'] = true
        ..['save_count'] = (detail['save_count'] as num).toInt() + 1;
      _recipeDetails[recipeId] = Future.value(updatedDetail);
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
            title: detail['title'] as String,
            description: detail['description'] as String,
            imageUrl: detail['image_url'] as String,
            cookingTime: (detail['cooking_time'] as num).toInt(),
            categoryName: detail['category'] as String,
            ingredients: List.from(detail['ingredients']),
            instructions: detail['instructions'] as String,
            initialLikeCount: (detail['like_count'] as num).toInt(),
            initialSaveCount: (detail['save_count'] as num).toInt(),
            initialIsLiked: detail['is_liked'] as bool,
            initialIsSaved: detail['is_saved'] as bool,
            authorName: detail['author_name'] as String,
            authorPhotoUrl: detail['author_image'] as String,
            authorFollowers: (detail['author_follower_count'] as num).toInt(),
            initialIsFollowing: detail['is_following'] as bool,
            isOwnRecipe: detail['is_own_recipe'] as bool,
            onToggleLike: (isNowLiked) async {
              isNowLiked
                  ? await db.addLikeRecipes(recipeId)
                  : await db.removeLikeRecipes(recipeId);
            },
            onToggleSave: (isNowSaved) async {
              isNowSaved
                  ? await db.addSavedRecipes(recipeId)
                  : await db.removeSavedRecipes(recipeId);
            },
            onToggleFollow: (isNowFollowing) async {
              isNowFollowing
                  ? await db.addUserFollower(detail['author_id'])
                  : await db.removeUserFollower(detail['author_id']);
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
                child: FutureBuilder<List<Map<String, dynamic>>>(
                  future: _recipesFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return Center(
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
                      );
                    }

                    final recipes = snapshot.data ?? [];
                    if (recipes.isEmpty) {
                      return const Center(
                        child: Text(
                          'You have no saved recipes yet.',
                          style: TextStyle(
                            fontFamily: 'Viga',
                            color: Color(0xFF666B63),
                          ),
                        ),
                      );
                    }

                    return ListView.separated(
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
                      _buildRecipeActions(recipeId),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    recipe['title'] as String? ?? 'Untitled Recipe',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Viga',
                      color: Color(0xFF252823),
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (ingredients.isNotEmpty) ...[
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecipeActions(String recipeId) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _getRecipeDetail(recipeId),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return IconButton(
            tooltip: 'Retry loading recipe actions',
            onPressed: () {
              setState(() {
                _recipeDetails.remove(recipeId);
              });
            },
            icon: const Icon(Icons.refresh, color: Color(0xFF666B63)),
          );
        }
        if (!snapshot.hasData) {
          return const SizedBox(
            width: 48,
            height: 48,
            child: Padding(
              padding: EdgeInsets.all(14),
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        }

        final detail = snapshot.data!;
        final isLiked = detail['is_liked'] as bool;
        final isSaved = detail['is_saved'] as bool;
        final likeCount = (detail['like_count'] as num).toInt();
        final saveCount = (detail['save_count'] as num).toInt();

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildCountAction(
              icon: isLiked ? Icons.favorite : Icons.favorite_border,
              count: likeCount,
              color: isLiked
                  ? const Color(0xFFC62828)
                  : const Color(0xFF666B63),
              tooltip: isLiked ? 'Unlike recipe' : 'Like recipe',
              onTap: _updatingLikes.contains(recipeId)
                  ? null
                  : () => _toggleLike(recipeId, detail),
            ),
            const SizedBox(width: 6),
            _buildCountAction(
              icon: isSaved ? Icons.bookmark : Icons.bookmark_border,
              count: saveCount,
              color: isSaved
                  ? const Color(0xFF506A57)
                  : const Color(0xFF666B63),
              tooltip: isSaved ? 'Remove saved recipe' : 'Save recipe',
              onTap: _updatingSaves.contains(recipeId)
                  ? null
                  : () => _toggleSaved(recipeId, detail),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCountAction({
    required IconData icon,
    required int count,
    required Color color,
    required String tooltip,
    required VoidCallback? onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: const BoxDecoration(
            color: Color(0xFFF8F7F4),
            borderRadius: BorderRadius.all(Radius.circular(24)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 5),
              Text(
                '$count',
                style: TextStyle(
                  color: color,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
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
