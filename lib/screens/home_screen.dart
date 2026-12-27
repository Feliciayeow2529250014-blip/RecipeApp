import 'package:flutter/material.dart';
import 'package:pantrypick/services/database_manager.dart';
import 'package:pantrypick/screens/search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DatabaseManager _database = DatabaseManager();
  late Future<List<Map<String, dynamic>>> _popularRecipesFuture;
  late Future<List<Map<String, dynamic>>> _popularCooksFuture;
  late Future<List<Map<String, dynamic>>> _recommendedRecipesFuture;

  @override
  void initState() {
    super.initState();
    _loadHomeData();
  }

  void _loadHomeData() {
    _popularRecipesFuture = _fetchRows(_database.getTopLikedRecipes());
    _popularCooksFuture = _fetchRows(_database.getTopUserFollowers());
    _recommendedRecipesFuture = _fetchRows(_database.getRecommendedRecipes());
  }

  Future<List<Map<String, dynamic>>> _fetchRows(Future<List> request) async {
    final rows = await request;
    return rows.map((row) => Map<String, dynamic>.from(row as Map)).toList();
  }

  String _formatCount(dynamic value) {
    final count = (value as num?)?.toDouble() ?? 0;
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}m';
    }
    if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}k';
    }
    return count.toInt().toString();
  }

  Widget _buildDataState({
    required Future<List<Map<String, dynamic>>> future,
    required VoidCallback onRetry,
    required String emptyMessage,
    required Widget Function(List<Map<String, dynamic>>) builder,
  }) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(20),
            child: Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }

        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const Text('Failed to load data. Please try again.'),
                TextButton(onPressed: onRetry, child: const Text('Retry')),
              ],
            ),
          );
        }

        final rows = snapshot.data ?? [];
        if (rows.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Center(child: Text(emptyMessage)),
          );
        }

        return builder(rows);
      },
    );
  }

  Widget _buildImage(String? imageUrl) {
    final placeholder = Container(
      width: 68,
      height: 68,
      color: const Color(0xFFE2ECE4),
      child: Image.network('https://res.cloudinary.com/dhioydtjj/image/upload/v1798363844/images_cwqb8n.jpg'),
    );

    if (imageUrl == null || imageUrl.isEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: placeholder,
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Image.network(
        imageUrl,
        width: 68,
        height: 68,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => placeholder,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF6F6F2),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search Bar Menu
              Container(
                decoration: BoxDecoration(
                  color: Color(0xFFFAFBF7),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Color(0xFFE5E6E1), width: 1.2),
                ),
                child: TextField(
                  readOnly: true,
                  canRequestFocus: false,
                  decoration: const InputDecoration(
                    hintText: 'Search recipes or ingredients',
                    hintStyle: TextStyle(
                      color: Color(0xFF757774),
                      fontSize: 15,
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      color: Color(0xFF3E5E48),
                      size: 24,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 14),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SearchScreen(),
                      ),
                    );
                  },
                ),
              ),

              SizedBox(height: 20),

              // Card: Most Liked This Month
              Container(
                decoration: BoxDecoration(
                  color: Color(0xFFFCFDF9),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Color(0xFFE5E6E1), width: 1.2),
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(20, 20, 20, 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Most liked this month',
                            style: TextStyle(
                              fontFamily: 'Viga',
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1F211E),
                              letterSpacing: -0.3,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {},
                            child: Text(
                              'See all',
                              style: TextStyle(
                                fontFamily: 'Viga',
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF3E5E48),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    cardLikedThisMonth(),
                  ],
                ),
              ),

              SizedBox(height: 20),

              // Card: Most popular cook
              Container(
                decoration: BoxDecoration(
                  color: Color(0xFFFCFDF9),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Color(0xFFE5E6E1), width: 1.2),
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(20, 20, 20, 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Most popular cook',
                            style: TextStyle(
                              fontFamily: 'Viga',
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1F211E),
                              letterSpacing: -0.3,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {},
                            child: Text(
                              'See all',
                              style: TextStyle(
                                fontFamily: 'Viga',
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF3E5E48),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    cardPopularCook(),
                  ],
                ),
              ),

              SizedBox(height: 20),

              // Card: Most recomended for you
              Container(
                decoration: BoxDecoration(
                  color: Color(0xFFFCFDF9),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Color(0xFFE5E6E1), width: 1.2),
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(20, 20, 20, 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Most recomended for you',
                            style: TextStyle(
                              fontFamily: 'Viga',
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1F211E),
                              letterSpacing: -0.3,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {},
                            child: Text(
                              'See all',
                              style: TextStyle(
                                fontFamily: 'Viga',
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF3E5E48),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    cardRecomendedRecipes(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget: Card Liked this month
  Widget cardLikedThisMonth() {
    return _buildDataState(
      future: _popularRecipesFuture,
      onRetry: () {
        setState(() {
          _popularRecipesFuture = _fetchRows(_database.getTopLikedRecipes());
        });
      },
      emptyMessage: 'No popular recipes yet.',
      builder: _buildPopularRecipes,
    );
  }

  Widget _buildPopularRecipes(List<Map<String, dynamic>> recipes) {
    return ListView.separated(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: recipes.length,
      separatorBuilder: (context, index) =>
          Divider(height: 1, thickness: 1, color: Color(0xFFECEEE9)),
      itemBuilder: (context, index) {
        final recipe = recipes[index];
        return InkWell(
          onTap: () {},
          borderRadius: index == recipes.length - 1
              ? BorderRadius.vertical(bottom: Radius.circular(24))
              : BorderRadius.zero,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                _buildImage(recipe['image_url'] as String?),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        recipe['title'] as String? ?? '',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1F211E),
                        ),
                      ),
                      SizedBox(height: 6),

                      Row(
                        children: [
                          Text(
                            '${_formatCount(recipe['total_likes'])} likes',
                            style: TextStyle(
                              fontFamily: 'Viga',
                              fontSize: 13.5,
                              color: Color(0xFF757774),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 6),
                            child: Text(
                              '•',
                              style: TextStyle(color: Color(0xFF757774)),
                            ),
                          ),
                          Text(
                            '${_formatCount(recipe['total_saves'])} saves',
                            style: TextStyle(
                              fontFamily: 'Viga',
                              fontSize: 13.5,
                              color: Color(0xFF757774),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Widget: Card Popular Cook
  Widget cardPopularCook() {
    return _buildDataState(
      future: _popularCooksFuture,
      onRetry: () {
        setState(() {
          _popularCooksFuture = _fetchRows(_database.getTopUserFollowers());
        });
      },
      emptyMessage: 'No popular cooks yet.',
      builder: _buildPopularCooks,
    );
  }

  Widget _buildPopularCooks(List<Map<String, dynamic>> cooks) {
    return ListView.separated(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: cooks.length,
      separatorBuilder: (context, index) =>
          Divider(height: 1, thickness: 1, color: Color(0xFFECEEE9)),
      itemBuilder: (context, index) {
        final cook = cooks[index];
        return InkWell(
          onTap: () {},
          borderRadius: index == cooks.length - 1
              ? BorderRadius.vertical(bottom: Radius.circular(24))
              : BorderRadius.zero,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                _buildImage(cook['avatar_url'] as String?),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cook['fullname'] as String? ?? '',
                        style: TextStyle(
                          fontFamily: 'Viga',
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1F211E),
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        '${_formatCount(cook['total_followers'])} followers',
                        style: TextStyle(
                          fontFamily: 'Viga',
                          fontSize: 13.5,
                          color: Color(0xFF757774),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Widget: Card Recomended Recipes For You
  Widget cardRecomendedRecipes() {
    return _buildDataState(
      future: _recommendedRecipesFuture,
      onRetry: () {
        setState(() {
          _recommendedRecipesFuture = _fetchRows(
            _database.getRecommendedRecipes(),
          );
        });
      },
      emptyMessage: 'No recommendations yet.',
      builder: _buildRecommendedRecipes,
    );
  }

  Widget _buildRecommendedRecipes(List<Map<String, dynamic>> recipes) {
    return ListView.separated(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: recipes.length,
      separatorBuilder: (context, index) =>
          Divider(height: 1, thickness: 1, color: Color(0xFFECEEE9)),
      itemBuilder: (context, index) {
        final recipe = recipes[index];
        return InkWell(
          onTap: () {},
          borderRadius: index == recipes.length - 1
              ? BorderRadius.vertical(bottom: Radius.circular(24))
              : BorderRadius.zero,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                _buildImage(recipe['image_url'] as String?),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        recipe['title'] as String? ?? '',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1F211E),
                        ),
                      ),
                      SizedBox(height: 6),

                      Row(
                        children: [
                          Text(
                            '${_formatCount(recipe['total_likes'])} likes',
                            style: TextStyle(
                              fontFamily: 'Viga',
                              fontSize: 13.5,
                              color: Color(0xFF757774),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 6),
                            child: Text(
                              '•',
                              style: TextStyle(color: Color(0xFF757774)),
                            ),
                          ),
                          Text(
                            '${_formatCount(recipe['total_saves'])} saves',
                            style: TextStyle(
                              fontFamily: 'Viga',
                              fontSize: 13.5,
                              color: Color(0xFF757774),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
