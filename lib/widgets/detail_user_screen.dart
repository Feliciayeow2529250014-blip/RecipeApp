import 'package:flutter/material.dart';

class DetailUserScreen extends StatefulWidget {
  const DetailUserScreen({
    super.key,
    required this.userId,
    required this.username,
    required this.fullName,
    required this.photoUrl,
    required this.gender,
    required this.bio,
    required this.followersCount,
    required this.followingCount,
    required this.initialIsFollowing,
    this.isOwnProfile = false,
    required this.recipes,
    this.onToggleFollow,
    this.onTapRecipe,
  });

  // Data User
  final String userId;
  final String username;
  final String fullName;
  final String photoUrl;
  final String gender;
  final String bio;
  final int followersCount;
  final int followingCount;
  final bool initialIsFollowing;
  final bool isOwnProfile;
  final List recipes;
  final Future<void> Function(bool isNowFollowing)? onToggleFollow;
  final Future<void> Function(String recipeId)? onTapRecipe;

  @override
  State<DetailUserScreen> createState() => _DetailUserScreenState();
}

class _DetailUserScreenState extends State<DetailUserScreen> {
  late bool _isFollowing;
  late int _followersCount;
  bool _isUpdatingFollow = false;

  @override
  void initState() {
    super.initState();
    _isFollowing = widget.initialIsFollowing;
    _followersCount = widget.followersCount;
  }

  // Untuk handle proses follow agar tidak terjadi race condition dan conflict
  Future<void> _handleToggleFollow() async {
    if (_isUpdatingFollow) return;

    final nextState = !_isFollowing;
    setState(() => _isUpdatingFollow = true);

    try {
      if (widget.onToggleFollow != null) {
        await widget.onToggleFollow!(nextState);
      }

      if (!mounted) return;
      setState(() {
        _isFollowing = nextState;
        _followersCount += nextState ? 1 : -1;
        if (_followersCount < 0) _followersCount = 0;
      });
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to follow this user.')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUpdatingFollow = false);
      }
    }
  }

  // Untuk menambahkan ikon gender bedasarkan jenis gender
  Widget _buildGenderIcon() {
    return widget.gender == 'male' ? const Icon(Icons.male, size: 18, color: Color(0xFF5D7B93)) : const Icon(Icons.female, size: 18, color: Color(0xFFC27B8A));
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

  // Build card recipe bentuk persegi panjang
  Widget _buildRecipeCard(Map<String, dynamic> recipe) {
    final recipeId = recipe['id']?.toString() ?? '';
    final imageUrl = recipe['image_url']?.toString() ?? '';
    final category = recipe['category']?.toString() ?? 'General';
    final title = recipe['title']?.toString() ?? '';
    final ingredients = (recipe['ingredients'] as List? ?? [])
        .map((ingredient) => ingredient.toString())
        .toList();

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => widget.onTapRecipe!(recipeId),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Recipe Image
              Expanded(
                flex: 1,
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    color: const Color(0xFFE8ECE6),
                    child: const Icon(
                      Icons.restaurant,
                      color: Color(0xFF666B63),
                      size: 28,
                    ),
                  ),
                ),
              ),

              // Recipe Detail (Title, Category, Cooking Time & Ingredients)
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Badge Category & Cooking Time
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          _buildBadge(
                            category,
                            background: const Color(0xFFE5ECE5),
                            foreground: const Color(0xFF506A57),
                          ),
                          _buildBadge(
                            _formatCookingTime(recipe['cooking_time']),
                            background: const Color(0xFFF1F0EC),
                            foreground: const Color(0xFF85857F),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      // Recipe Title
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Viga',
                          color: Color(0xFF252823),
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                      ),

                      const SizedBox(height: 8),

                      // Recipe Ingredients
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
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
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Build badge untuk Category, Cooking Time & Ingredients
  Widget _buildBadge(
    String label, {
    required Color background,
    required Color foreground,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontFamily: 'Viga',
          color: foreground,
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F4),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F7F4),
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF1F2421)),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Profile Card
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Profile Detail (Full Name, Gender, Username, Follower Count, Following Count & Recipes Count)
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Profile Full Name & Gender
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    widget.fullName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontFamily: 'Viga',
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF1F2421),
                                    ),
                                  ),
                                ),

                                const SizedBox(width: 6),
                                _buildGenderIcon(),
                              ],
                            ),
                            const SizedBox(height: 2),

                            // Profile Username
                            Text(
                              '@${widget.username}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: 'Viga',
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                                color: Colors.grey.shade600,
                              ),
                            ),

                            const SizedBox(height: 14),

                            // Profile Statistics (Followers, Following & Recipes Count)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _buildStatItem('Following', widget.followingCount),
                                _buildStatItem('Followers', _followersCount),
                                _buildStatItem('Recipes', widget.recipes.length),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 16),

                      // Profile Picture
                      Expanded(
                        flex: 1,
                        child: Center(
                          child: CircleAvatar(
                            radius: 46,
                            backgroundColor: const Color(0xFFE5ECE5),
                            backgroundImage: NetworkImage(widget.photoUrl),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  // Follow Button (Jika membuka Profile diri sendiri, Sembunyikan)
                  if (!widget.isOwnProfile) ...[
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: ElevatedButton.icon(
                        onPressed: _isUpdatingFollow ? null : _handleToggleFollow,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _isFollowing ? Color(0xFF9E9E9E) : Color(0xFF5D7B93),
                          disabledBackgroundColor: _isFollowing ? Color(0xFF9E9E9E).withValues(alpha: 0.7) : Color(0xFF5D7B93).withValues(alpha: 0.7),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: _isUpdatingFollow
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Icon(
                                _isFollowing ? Icons.check : Icons.person_add,
                                size: 20,
                              ),
                        label: Text(
                          _isFollowing ? 'Following' : 'Follow',
                          style: const TextStyle(
                            fontFamily: 'Viga',
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],

                  // Bio
                  Text(
                    widget.bio,
                    style: const TextStyle(
                      fontFamily: 'Viga',
                      fontSize: 13.5,
                      color: Color(0xFF4A4E48),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SliverPadding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 0),
            sliver: SliverToBoxAdapter(
              child: Divider(
                height: 1,
                thickness: 1,
                color: Color(0xFFE2E0DA),
              ),
            ),
          ),


          // Jika tidak ada recipe yang di buat / post
          if(widget.recipes.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Text(
                  'No recipes posted yet.',
                  style: TextStyle(
                    fontFamily: 'Viga',
                    color: Color(0xFF666B63),
                  ),
                ),
              ),
            )
          // Jika ada recipe yang di buat / post
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              sliver: SliverList.separated(
                itemCount: widget.recipes.length,
                separatorBuilder: (_, _) => const SizedBox(height: 18),
                itemBuilder: (context, index) {
                  final recipe = Map<String, dynamic>.from(
                    widget.recipes[index] as Map,
                  );
                  return _buildRecipeCard(recipe);
                },
              ),
            ),
        ],
      ),
    );
  }

  // Build statistik angka untuk Followers, Following dan Recipes Count
  Widget _buildStatItem(String label, int count) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$count',
          style: const TextStyle(
            fontFamily: 'Viga',
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1F2421),
          ),
        ),
        const SizedBox(height: 1),
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Viga',
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }
}