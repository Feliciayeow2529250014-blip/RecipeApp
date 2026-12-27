import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pantrypick/services/database_manager.dart';

/// Must query the ingredient data source for names containing [query].
typedef IngredientSuggestionQuery = Future<List<String>> Function(String query);

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.queryIngredientSuggestions});

  final IngredientSuggestionQuery? queryIngredientSuggestions;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  static const _backgroundColor = Color(0xFFF6F5F1);
  static const _textColor = Color(0xFF252823);
  static const _mutedTextColor = Color(0xFF666B63);
  static const _accentColor = Color(0xFF526B5B);
  static const _borderColor = Color(0xFFE7E4DC);

  final _recipeController = TextEditingController();
  final _ingredientController = TextEditingController();
  final Set<String> _selectedIngredients = {};
  final List<String> _suggestions = [];
  final DatabaseManager _database = DatabaseManager();
  Timer? _suggestionDebounce;
  Timer? _recipeSearchDebounce;
  int _suggestionRequestId = 0;
  bool _isLoadingSuggestions = false;
  bool _isWaitingToSearch = false;
  String? _suggestionError;
  late Future<List<Map<String, dynamic>>> _recipesFuture;
  _IngredientMatchMode _matchMode = _IngredientMatchMode.and;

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
            widget.queryIngredientSuggestions ?? _database.searchIngredients;
        final results = await queryIngredients(query);
        final normalizedQuery = query.toLowerCase();
        final matches = results
            .where(
              (ingredient) =>
                  ingredient.toLowerCase().contains(normalizedQuery),
            )
            .toSet()
            .toList();
        matches.sort((first, second) {
          final firstStartsWithQuery = first.toLowerCase().startsWith(
            normalizedQuery,
          );
          final secondStartsWithQuery = second.toLowerCase().startsWith(
            normalizedQuery,
          );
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
      } on Exception catch (error) {
        if (!mounted || requestId != _suggestionRequestId) return;
        setState(() {
          _suggestionError = error.toString();
          _isLoadingSuggestions = false;
        });
      }
    });
  }

  Future<List<Map<String, dynamic>>> _searchRecipes() {
    return _database.searchRecipes(
      name: _recipeController.text.trim(),
      ingredients: _selectedIngredients.toList(),
      matchAllIngredients: _matchMode == _IngredientMatchMode.and,
    );
  }

  void _scheduleRecipeSearch() {
    _recipeSearchDebounce?.cancel();
    setState(() {
      _isWaitingToSearch = true;
    });
    _recipeSearchDebounce = Timer(const Duration(milliseconds: 300), () {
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
    _suggestionDebounce?.cancel();
    _suggestionRequestId++;
    setState(() {
      _recipeController.clear();
      _ingredientController.clear();
      _selectedIngredients.clear();
      _suggestions.clear();
      _isLoadingSuggestions = false;
      _suggestionError = null;
      _matchMode = _IngredientMatchMode.and;
    });
    FocusScope.of(context).unfocus();
    _scheduleRecipeSearch();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPageHeader(context),
              const SizedBox(height: 22),
              const Text(
                'Recipe name',
                style: TextStyle(
                  color: _textColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              _buildRecipeSearchField(),
              const SizedBox(height: 28),
              _buildIngredientsSection(),
              const SizedBox(height: 26),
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
          color: const Color(0xFFFCFBF8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(17),
            side: const BorderSide(color: _borderColor),
          ),
          child: IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back, color: _accentColor),
          ),
        ),
        const SizedBox(width: 14),
        const Expanded(
          child: Text(
            'Search recipes',
            style: TextStyle(
              color: _textColor,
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
        hintStyle: const TextStyle(color: _mutedTextColor),
        prefixIcon: const Icon(Icons.search, color: _accentColor, size: 25),
        suffixIcon: _recipeController.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Clear recipe name',
                onPressed: () {
                  _recipeController.clear();
                  setState(() {});
                  _scheduleRecipeSearch();
                },
                icon: const Icon(Icons.close, color: _mutedTextColor),
              ),
        filled: true,
        fillColor: const Color(0xFFFCFBF8),
        contentPadding: const EdgeInsets.symmetric(vertical: 17),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: _borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: _accentColor, width: 1.4),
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
            const Expanded(
              child: Text(
                'Search by ingredients',
                style: TextStyle(
                  color: _textColor,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TextButton(
              onPressed: _clearAll,
              style: TextButton.styleFrom(
                foregroundColor: _accentColor,
                padding: const EdgeInsets.symmetric(horizontal: 4),
              ),
              child: const Text(
                'Clear all',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(23),
            border: Border.all(color: _borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Select ingredients you have',
                style: TextStyle(
                  color: _mutedTextColor,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 10),
              _buildIngredientEntry(),
              _buildIngredientSuggestions(),
              if (_selectedIngredients.isNotEmpty) ...[
                const SizedBox(height: 10),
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
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(height: 1, color: _borderColor),
              ),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Ingredient match',
                      style: TextStyle(
                        color: _textColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  _buildMatchModeToggle(),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                _matchMode == _IngredientMatchMode.and
                    ? 'AND matches every selected ingredient.'
                    : 'OR matches at least one selected ingredient.',
                style: const TextStyle(color: _mutedTextColor, fontSize: 14),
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
        hintStyle: const TextStyle(color: _mutedTextColor, fontSize: 14),
        prefixIcon: const Icon(Icons.search, color: _accentColor, size: 21),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        filled: true,
        fillColor: const Color(0xFFFCFBF8),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: _borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: _accentColor),
        ),
      ),
    );
  }

  Widget _buildIngredientSuggestions() {
    final query = _ingredientController.text.trim();
    if (query.isEmpty) return const SizedBox.shrink();

    if (_isLoadingSuggestions) {
      return const Padding(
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
        padding: const EdgeInsets.only(top: 10),
        child: Text(
          'Unable to load ingredient suggestions: $_suggestionError',
          style: const TextStyle(color: Colors.red, fontSize: 13),
        ),
      );
    }

    if (_suggestions.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Text(
          'No ingredients found for "$query".',
          style: const TextStyle(color: _mutedTextColor, fontSize: 13),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 10),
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
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _MatchModeButton(
            label: 'AND',
            isSelected: _matchMode == _IngredientMatchMode.and,
            onTap: () {
              setState(() {
                _matchMode = _IngredientMatchMode.and;
              });
              _scheduleRecipeSearch();
            },
          ),
          _MatchModeButton(
            label: 'OR',
            isSelected: _matchMode == _IngredientMatchMode.or,
            onTap: () {
              setState(() {
                _matchMode = _IngredientMatchMode.or;
              });
              _scheduleRecipeSearch();
            },
          ),
        ],
      ),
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
                const Expanded(
                  child: Text(
                    'Results',
                    style: TextStyle(
                      color: _textColor,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  isLoading ? 'Searching...' : '${recipes.length} recipes',
                  style: const TextStyle(color: _mutedTextColor, fontSize: 15),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: _borderColor),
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
      return const Center(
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
          const Text(
            'Unable to load recipes.',
            style: TextStyle(
              color: _textColor,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            snapshot.error.toString(),
            style: const TextStyle(color: Colors.red, fontSize: 13),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _recipesFuture = _searchRecipes();
              });
            },
            child: const Text('Retry'),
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
            style: const TextStyle(
              color: _textColor,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            _hasActiveFilters
                ? 'Try another recipe name or ingredient combination.'
                : 'Recipes will appear here once they are added.',
            style: const TextStyle(
              color: _mutedTextColor,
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
            const Divider(height: 1, color: _borderColor),
        ],
      ],
    );
  }

  Widget _buildRecipeResult(Map<String, dynamic> recipe) {
    final imageUrl = recipe['image_url'] as String?;
    final description = recipe['description'] as String? ?? '';
    final cookingTime = recipe['cooking_time'];
    final placeholder = Container(
      width: 64,
      height: 64,
      color: const Color(0xFFE8ECE6),
      child: const Icon(Icons.restaurant, color: _accentColor),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: imageUrl == null || imageUrl.isEmpty
                ? placeholder
                : Image.network(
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
                Text(
                  recipe['title'] as String? ?? '',
                  style: const TextStyle(
                    color: _textColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (description.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _mutedTextColor,
                      fontSize: 13,
                      height: 1.3,
                    ),
                  ),
                ],
                if (cookingTime is num) ...[
                  const SizedBox(height: 4),
                  Text(
                    '$cookingTime min',
                    style: const TextStyle(
                      color: _mutedTextColor,
                      fontSize: 13,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

enum _IngredientMatchMode { and, or }

class _OutlinedChip extends StatelessWidget {
  const _OutlinedChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(label),
      onPressed: onTap,
      backgroundColor: const Color(0xFFFCFBF8),
      side: const BorderSide(color: Color(0xFFE7E4DC)),
      labelStyle: const TextStyle(
        color: Color(0xFF405747),
        fontWeight: FontWeight.w500,
      ),
      shape: const StadiumBorder(),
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
      deleteIconColor: const Color(0xFF526B5B),
      backgroundColor: const Color(0xFFE8ECE6),
      side: const BorderSide(color: Color(0xFFD8E0D6)),
      labelStyle: const TextStyle(
        color: Color(0xFF405747),
        fontWeight: FontWeight.w500,
      ),
      shape: const StadiumBorder(),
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
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFE3E9E1) : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            label,
            style: const TextStyle(
              color: Color(0xFF405747),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
