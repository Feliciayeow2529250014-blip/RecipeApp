  import 'dart:async';
  import 'package:flutter/material.dart';
  import 'package:pantrypick/services/database_manager.dart';
  import 'package:pantrypick/widgets/detail_recipe_screen.dart';

  typedef IngredientSuggestionQuery = Future<List<String>> Function(String query);

  class SearchScreen extends StatefulWidget {
    const SearchScreen({super.key, this.queryIngredientSuggestions});

    final IngredientSuggestionQuery? queryIngredientSuggestions;

    @override
    State<SearchScreen> createState() => _SearchScreenState();
  }

  class _SearchScreenState extends State<SearchScreen> {
    final _recipeController = TextEditingController();
    final _ingredientController = TextEditingController();
    final Set<String> _selectedIngredients = {};
    final List<String> _suggestions = [];
    final DatabaseManager db = DatabaseManager();
    Timer? _suggestionDebounce;
    Timer? _recipeSearchDebounce;
    int _suggestionRequestId = 0;
    bool _isLoadingSuggestions = false;
    bool _isWaitingToSearch = false;
    String? _suggestionError;
    late Future<List<Map<String, dynamic>>> _recipesFuture;
    bool _matchAll = true;

    bool get _hasActiveFilters =>
        _recipeController.text.trim().isNotEmpty ||
        _selectedIngredients.isNotEmpty;

    @override
    void initState() {
      super.initState();
      _recipesFuture = _searchRecipes();
    }

    @override
    void dispose() {
      _suggestionDebounce?.cancel();
      _recipeSearchDebounce?.cancel();
      _recipeController.dispose();
      _ingredientController.dispose();
      super.dispose();
    }
    
    // Untuk format cooking time jika lebih dari 60 menit atau 1 jam
    String _formatCookingTime(int totalMinutes) {
      final hours = totalMinutes ~/ 60;
      final minutes = totalMinutes % 60;

      if(hours == 0) {
        return '$minutes ${minutes == 1 ? 'minute' : 'minutes'}';
      }

      if(minutes == 0) {
        return '$hours ${hours == 1 ? 'hour' : 'hours'}';
      }

      return '$hours ${hours == 1 ? 'hour' : 'hours'} $minutes ${minutes == 1 ? 'minute' : 'minutes'}';
    }

    void _loadIngredientSuggestions(String value) {
      _suggestionDebounce?.cancel();
      final query = value.trim();
      final requestId = ++_suggestionRequestId;

      if (query.isEmpty) {
        setState(() {
          _suggestions.clear();
          _isLoadingSuggestions = false;
          _suggestionError = null;
        });
        return;
      }

      setState(() {
        _suggestions.clear();
        _isLoadingSuggestions = true;
        _suggestionError = null;
      });

      _suggestionDebounce = Timer(const Duration(milliseconds: 250), () async {
        try {
          final queryIngredients =
              widget.queryIngredientSuggestions ?? db.searchIngredients;
          final results = await queryIngredients(query);
          final normalizedQuery = query.toLowerCase();
          final selectedLower =
              _selectedIngredients.map((e) => e.toLowerCase()).toSet();

          final matches = results
              .where((ingredient) {
                final lower = ingredient.toLowerCase();
                return lower.contains(normalizedQuery) &&
                    !selectedLower.contains(lower);
              })
              .toSet()
              .toList();

          matches.sort((first, second) {
            final firstStartsWithQuery =
                first.toLowerCase().startsWith(normalizedQuery);
            final secondStartsWithQuery =
                second.toLowerCase().startsWith(normalizedQuery);
            if (firstStartsWithQuery != secondStartsWithQuery) {
              return firstStartsWithQuery ? -1 : 1;
            }
            return first.toLowerCase().compareTo(second.toLowerCase());
          });

          if (!mounted || requestId != _suggestionRequestId) return;
          setState(() {
            _suggestions
              ..clear()
              ..addAll(matches);
            _isLoadingSuggestions = false;
          });
        } catch (error) {
          if (!mounted || requestId != _suggestionRequestId) return;
          setState(() {
            _suggestionError = 'Failed to load suggestions.';
            _isLoadingSuggestions = false;
          });
        }
      });
    }
    Future<List<Map<String, dynamic>>> _searchRecipes() {
      return db.searchRecipes(
        name: _recipeController.text.trim(),
        ingredients: _selectedIngredients.toList(),
        matchAllIngredients: _matchAll
      );
    }

    void _scheduleRecipeSearch() {
      _recipeSearchDebounce?.cancel();
      setState(() {
        _isWaitingToSearch = true;
      });
      _recipeSearchDebounce = Timer(Duration(milliseconds: 300), () {
        if (!mounted) return;
        setState(() {
          _recipesFuture = _searchRecipes();
          _isWaitingToSearch = false;
        });
      });
    }

    void _selectIngredient(String ingredient) {
      final alreadySelected = _selectedIngredients.any(
        (selected) => selected.toLowerCase() == ingredient.toLowerCase(),
      );
      _suggestionDebounce?.cancel();
      _suggestionRequestId++;
      setState(() {
        if (!alreadySelected) _selectedIngredients.add(ingredient);
        _ingredientController.clear();
        _suggestions.clear();
        _isLoadingSuggestions = false;
        _suggestionError = null;
      });
      _scheduleRecipeSearch();
    }

    void _clearAll() {
      if (!_hasActiveFilters &&
          _ingredientController.text.isEmpty &&
          _matchAll) {
        return;
      }
      _suggestionDebounce?.cancel();
      _suggestionRequestId++;
      setState(() {
        _recipeController.clear();
        _ingredientController.clear();
        _selectedIngredients.clear();
        _suggestions.clear();
        _isLoadingSuggestions = false;
        _suggestionError = null;
        _matchAll = true;
      });
      FocusScope.of(context).unfocus();
      _scheduleRecipeSearch();
    }

    @override
    Widget build(BuildContext context) {
      return Scaffold(
        backgroundColor: Color(0xFFF6F5F1),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(24, 16, 24, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildPageHeader(context),
                SizedBox(height: 22),
                Text(
                  'Recipe name',
                  style: TextStyle(
                    color: Color(0xFF252823),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 8),
                _buildRecipeSearchField(),
                SizedBox(height: 28),
                _buildIngredientsSection(),
                SizedBox(height: 26),
                _buildResultsSection(),
              ],
            ),
          ),
        ),
      );
    }

    Widget _buildPageHeader(BuildContext context) {
      return Row(
        children: [
          Material(
            color: Color(0xFFFCFBF8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(17),
              side: BorderSide(color: Color(0xFFE7E4DC)),
            ),
            child: IconButton(
              onPressed: () => Navigator.of(context).maybePop(),
              tooltip: 'Back',
              icon: Icon(Icons.arrow_back, color: Color(0xFF666B63)),
            ),
          ),
          SizedBox(width: 14),
          Expanded(
            child: Text(
              'Search recipes',
              style: TextStyle(
                color: Color(0xFF252823),
                fontSize: 26,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      );
    }

    Widget _buildRecipeSearchField() {
      return TextField(
        controller: _recipeController,
        onChanged: (_) {
          setState(() {});
          _scheduleRecipeSearch();
        },
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'All recipe names',
          hintStyle: TextStyle(color: Color(0xFF666B63)),
          prefixIcon: Icon(Icons.search, color: Color(0xFF666B63), size: 25),
          suffixIcon: _recipeController.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Clear recipe name',
                  onPressed: () {
                    _recipeController.clear();
                    setState(() {});
                    _scheduleRecipeSearch();
                  },
                  icon: Icon(Icons.close, color: Color(0xFF666B63)),
                ),
          filled: true,
          fillColor: Color(0xFFFCFBF8),
          contentPadding: EdgeInsets.symmetric(vertical: 17),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide(color: Color(0xFFE7E4DC)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide(color: Color(0xFF666B63), width: 1.4),
          ),
        ),
      );
    }

    Widget _buildIngredientsSection() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Search by ingredients',
                  style: TextStyle(
                    color: Color(0xFF252823),
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              TextButton(
                onPressed: _clearAll,
                style: TextButton.styleFrom(
                  foregroundColor: Color(0xFF666B63),
                  padding: EdgeInsets.symmetric(horizontal: 4),
                ),
                child: Text(
                  'Clear all',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(23),
              border: Border.all(color: Color(0xFFE7E4DC)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Select ingredients you have',
                  style: TextStyle(
                    color: Color(0xFF666B63),
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 10),
                _buildIngredientEntry(),
                _buildIngredientSuggestions(),
                if (_selectedIngredients.isNotEmpty) ...[
                  SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _selectedIngredients
                        .map(
                          (ingredient) => _SelectedIngredientChip(
                            label: ingredient,
                            onDeleted: () {
                              setState(() {
                                _selectedIngredients.remove(ingredient);
                              });
                              _scheduleRecipeSearch();
                            },
                          ),
                        )
                        .toList(),
                  ),
                ],
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(height: 1, color: Color(0xFFE7E4DC)),
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Ingredient match',
                        style: TextStyle(
                          color: Color(0xFF252823),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    _buildMatchModeToggle(),
                  ],
                ),
                SizedBox(height: 10),
                Text(
                  _matchAll
                      ? 'AND matches every selected ingredient.'
                      : 'OR matches at least one selected ingredient.',
                  style: TextStyle(color: Color(0xFF666B63), fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      );
    }

    Widget _buildIngredientEntry() {
      return TextField(
        controller: _ingredientController,
        onChanged: _loadIngredientSuggestions,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Search ingredients',
          hintStyle: TextStyle(color: Color(0xFF666B63), fontSize: 14),
          prefixIcon: Icon(Icons.search, color: Color(0xFF666B63), size: 21),
          suffixIcon: _ingredientController.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Clear ingredient search',
                  onPressed: () {
                    _ingredientController.clear();
                    _loadIngredientSuggestions('');
                  },
                  icon: Icon(Icons.close, color: Color(0xFF666B63), size: 19),
                ),
          isDense: true,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
          filled: true,
          fillColor: Color(0xFFFCFBF8),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Color(0xFFE7E4DC)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Color(0xFF666B63)),
          ),
        ),
      );
    }

    Widget _buildIngredientSuggestions() {
      final query = _ingredientController.text.trim();
      if (query.isEmpty) return SizedBox.shrink();

      if (_isLoadingSuggestions) {
        return Padding(
          padding: EdgeInsets.only(top: 12),
          child: Center(
            child: SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        );
      }

      if (_suggestionError != null) {
        return Padding(
          padding: EdgeInsets.only(top: 10),
          child: Text(
            _suggestionError!,
            style: TextStyle(color: Colors.red, fontSize: 13),
          ),
        );
      }

      if (_suggestions.isEmpty) {
        return Padding(
          padding: EdgeInsets.only(top: 10),
          child: Text(
            'No ingredients found for "$query".',
            style: TextStyle(color: Color(0xFF666B63), fontSize: 13),
          ),
        );
      }

      return Padding(
        padding: EdgeInsets.only(top: 10),
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _suggestions
              .map(
                (suggestion) => _OutlinedChip(
                  label: suggestion,
                  onTap: () => _selectIngredient(suggestion),
                ),
              )
              .toList(),
        ),
      );
    }

    Widget _buildMatchModeToggle() {
      return Container(
        padding: EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Color(0xFFF6F5F1),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildMatchModeButton('AND', true),
            _buildMatchModeButton('OR', false),
          ],
        ),
      );
    }

    Widget _buildMatchModeButton(String label, bool isAnd) {
      return _MatchModeButton(
        label: label,
        isSelected: _matchAll == isAnd,
        onTap: () {
          if (_matchAll == isAnd) return;
          setState(() => _matchAll = isAnd);
          if (_selectedIngredients.isNotEmpty) _scheduleRecipeSearch();
        },
      );
    }

    Widget _buildResultsSection() {
      return FutureBuilder<List<Map<String, dynamic>>>(
        future: _recipesFuture,
        builder: (context, snapshot) {
          final recipes = snapshot.data ?? [];
          final isLoading =
              _isWaitingToSearch ||
              snapshot.connectionState == ConnectionState.waiting;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Results',
                      style: TextStyle(
                        color: Color(0xFF252823),
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    isLoading ? 'Searching...' : '${recipes.length} recipes',
                    style: TextStyle(color: Color(0xFF666B63), fontSize: 15),
                  ),
                ],
              ),
              SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: Color(0xFFE7E4DC)),
                ),
                child: _buildRecipeSearchResult(snapshot, recipes, isLoading),
              ),
            ],
          );
        },
      );
    }

    Widget _buildRecipeSearchResult(
      AsyncSnapshot<List<Map<String, dynamic>>> snapshot,
      List<Map<String, dynamic>> recipes,
      bool isLoading,
    ) {
      if (isLoading) {
        return Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        );
      }

      if (snapshot.hasError) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Unable to load recipes.',
              style: TextStyle(
                color: Color(0xFF252823),
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 5),
            Text(
              'Something went wrong. Please try again.',
              style: TextStyle(color: Colors.red, fontSize: 13),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _recipesFuture = _searchRecipes();
                });
              },
              child: Text('Retry'),
            ),
          ],
        );
      }

      if (recipes.isEmpty) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _hasActiveFilters ? 'No recipes match' : 'No recipes yet',
              style: TextStyle(
                color: Color(0xFF252823),
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 5),
            Text(
              _hasActiveFilters
                  ? 'Try another recipe name or ingredient combination.'
                  : 'Recipes will appear here once they are added.',
              style: TextStyle(
                color: Color(0xFF666B63),
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ],
        );
      }

      return Column(
        children: [
          for (var index = 0; index < recipes.length; index++) ...[
            _buildRecipeResult(recipes[index]),
            if (index < recipes.length - 1)
              Divider(height: 1, color: Color(0xFFE7E4DC)),
          ],
        ],
      );
    }

    Widget _buildRecipeResult(Map<String, dynamic> recipe) {
      final recipeId = recipe['id'] as String;
      final imageUrl = recipe['image_url'] as String;
      final description = recipe['description'] as String;
      final cookingTime = recipe['cooking_time'];
      final placeholder = Container(
        width: 64,
        height: 64,
        color: const Color(0xFFE8ECE6),
        child: const Icon(Icons.restaurant, color: Color(0xFF666B63)),
      );

      return InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () async {
          // Menampilkan loading singkat untuk membuat Detail Recipe
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) => const Center(child: CircularProgressIndicator()),
          );

          try {
            // Mendapatkan data Detail Recipe
            final detail = await db.getDetailRecipe(recipeId);
            print(detail['author_id']);
            if (!mounted) return;

            // Menghapus animasi loading
            Navigator.of(context).pop();

            // Mengarahkan ke Detail Recipe Screen
            Navigator.push(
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
                  authorId: detail['author_id'] as String,
                  authorName: detail['author_name'] as String,
                  authorPhotoUrl: detail['author_image'] as String,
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
                    isNowFollowing ? await db.addUserFollower(detail['author_id']) : await db.removeUserFollower(detail['author_id']);
                  },
                ),
              ),
            );
          } catch (_) {
            if (!mounted) return;

            // Menghapus animasi loading
            Navigator.of(context).pop();

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Failed to load recipe details.')),
            );
          }
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                        imageUrl,
                        width: 64,
                        height: 64,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => placeholder,
                      ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Recipe Title
                    Text(
                      recipe['title'] as String,
                      style: const TextStyle(
                        fontFamily: 'Viga',
                        color: Color(0xFF252823),
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 4),

                    // Recipe Description
                    Text(
                      description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Viga',
                        color: Color(0xFF666B63),
                        fontSize: 13,
                        height: 1.3,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      _formatCookingTime(cookingTime),
                      style: const TextStyle(
                        fontFamily: 'Viga',
                        color: Color(0xFF666B63),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }
  }

  class _OutlinedChip extends StatelessWidget {
    const _OutlinedChip({required this.label, required this.onTap});

    final String label;
    final VoidCallback onTap;

    @override
    Widget build(BuildContext context) {
      return ActionChip(
        label: Text(label),
        onPressed: onTap,
        backgroundColor: Color(0xFFFCFBF8),
        side: BorderSide(color: Color(0xFFE7E4DC)),
        labelStyle: TextStyle(
          color: Color(0xFF405747),
          fontWeight: FontWeight.w500,
        ),
        shape: StadiumBorder(),
      );
    }
  }

  class _SelectedIngredientChip extends StatelessWidget {
    const _SelectedIngredientChip({required this.label, required this.onDeleted});

    final String label;
    final VoidCallback onDeleted;

    @override
    Widget build(BuildContext context) {
      return Chip(
        label: Text(label),
        onDeleted: onDeleted,
        deleteIconColor: Color(0xFF526B5B),
        backgroundColor: Color(0xFFE8ECE6),
        side: BorderSide(color: Color(0xFFD8E0D6)),
        labelStyle: TextStyle(
          color: Color(0xFF405747),
          fontWeight: FontWeight.w500,
        ),
        shape: StadiumBorder(),
      );
    }
  }

  class _MatchModeButton extends StatelessWidget {
    const _MatchModeButton({
      required this.label,
      required this.isSelected,
      required this.onTap,
    });

    final String label;
    final bool isSelected;
    final VoidCallback onTap;

    @override
    Widget build(BuildContext context) {
      return Semantics(
        button: true,
        selected: isSelected,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 13, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected ? Color(0xFFE3E9E1) : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              label,
              style: TextStyle(
                color: Color(0xFF405747),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      );
    }
  }
