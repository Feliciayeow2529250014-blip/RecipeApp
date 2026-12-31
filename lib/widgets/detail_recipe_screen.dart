import 'package:flutter/material.dart';
import 'package:pantrypick/services/database_manager.dart';
import 'package:pantrypick/widgets/detail_user_screen.dart';

class DetailRecipeScreen extends StatefulWidget {
  // Data Recipe
  final String title;
  final String description;
  final String imageUrl;
  final int cookingTime;
  final String categoryName;
  final List ingredients;
  final String instructions;

  // Data Statistic (Like & Save)
  final int initialLikeCount;
  final int initialSaveCount;
  final bool initialIsLiked;
  final bool initialIsSaved;

  // Data Author
  final String authorId;
  final String authorName;
  final String authorPhotoUrl;
  final int authorFollowers;
  final bool initialIsFollowing;
  final bool isOwnRecipe;

  // Method untuk mengembalikan status like, save dan follow ke SearchScreen
  final Future<void> Function(bool isNowLiked)? onToggleLike;
  final Future<void> Function(bool isNowSaved)? onToggleSave;
  final Future<void> Function(bool isNowFollowing)? onToggleFollow;

  const DetailRecipeScreen({
    super.key,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.cookingTime,
    required this.categoryName,
    required this.ingredients,
    required this.instructions,
    required this.initialLikeCount,
    required this.initialSaveCount,
    required this.initialIsLiked,
    required this.initialIsSaved,
    required this.authorId,
    required this.authorName,
    required this.authorPhotoUrl,
    required this.isOwnRecipe,
    required this.authorFollowers,
    required this.initialIsFollowing,
    this.onToggleLike,
    this.onToggleSave,
    this.onToggleFollow,
  });

  @override
  State<DetailRecipeScreen> createState() => _DetailRecipeScreenState();
}

class _DetailRecipeScreenState extends State<DetailRecipeScreen> {
  late bool _isLiked;
  late bool _isSaved;
  late int _likeCount;
  late int _saveCount;
  bool _isUpdatingLike = false;
  bool _isUpdatingSave = false;

  late bool _isFollowing;
  late int _followerCount;
  bool _isUpdatingFollow = false;

  final DatabaseManager db = DatabaseManager();

  

  @override
  void initState() {
    super.initState();
    _isLiked = widget.initialIsLiked;
    _isSaved = widget.initialIsSaved;
    _likeCount = widget.initialLikeCount;
    _saveCount = widget.initialSaveCount;

    _isFollowing = widget.initialIsFollowing;
    _followerCount = widget.authorFollowers;
  }

  // Untuk menghubungkan Detail Recipe ke Detail User
  Future<void> _openAuthorProfile() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final userDetail = await db.getDetailUser(widget.authorId);
      if (!mounted) return;

      Navigator.of(context).pop();
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => DetailUserScreen(
            userId: userDetail['user_id'] as String,
            username: userDetail['username'] as String,
            fullName: userDetail['full_name'] as String,
            photoUrl: userDetail['avatar_url'] as String,
            gender: userDetail['gender'] as String,
            bio: userDetail['bio'] as String,
            followersCount: (userDetail['followers_count'] as num).toInt(),
            followingCount: (userDetail['following_count'] as num).toInt(),
            initialIsFollowing: userDetail['is_following'] as bool,
            isOwnProfile: userDetail['is_own_profile'] as bool,
            recipes: List.from(
              (userDetail['recipes'] as List).map(
                (e) => Map<String, dynamic>.from(e as Map),
              ),
            ),
            onToggleFollow: (isNowFollowing) async {
              isNowFollowing ? await db.addUserFollower(widget.authorId) : await db.removeUserFollower(widget.authorId);
            },
            onTapRecipe: (clickedRecipeId) async {
              final detail = await db.getDetailRecipe(clickedRecipeId);
              if (!mounted) return;

              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DetailRecipeScreen(
                    authorId: detail['author_id'] as String,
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
                      isNowLiked ? await db.addLikeRecipes(clickedRecipeId) : await db.removeLikeRecipes(clickedRecipeId);
                    },
                    onToggleSave: (isNowSaved) async {
                      isNowSaved ? await db.addSavedRecipes(clickedRecipeId) : await db.removeSavedRecipes(clickedRecipeId);
                    },
                    onToggleFollow: (isNowFollowing) async {
                      isNowFollowing ? await db.addUserFollower(detail['author_id']) : await db.removeUserFollower(detail['author_id']);
                    },
                  ),
                ),
              );
            },
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      Navigator.of(context).pop();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to load user profile.')),
      );
    }
  }

  // Untuk mengubah format instruction menjadi per baris 
  List<String> _parseInstructions(String raw) {
    final steps = <String>[];
    final regex = RegExp(r'^\d+\.\s*');
    for (final line in raw.split('\n')) {
      final cleaned = line.trim().replaceFirst(regex, '').trim();
      if (cleaned.isNotEmpty) {
        steps.add(cleaned);
      }
    }
    return steps;
  }

  // Untuk konversi angka per ribuan dan per jutaan
  String _formatCount(int count) {
    if (count >= 1000000) {
      final val = (count / 1000000).toStringAsFixed(1);
      return '${val.endsWith('.0') ? val.substring(0, val.length - 2) : val}M';
    }
    if (count >= 1000) {
      final val = (count / 1000).toStringAsFixed(1);
      return '${val.endsWith('.0') ? val.substring(0, val.length - 2) : val}k';
    }
    return '$count';
  }

  // Untuk format jika lebih dari 1 maka tambahkan s
  String _formatFollowers(int count) {
    final formatted = _formatCount(count);
    return '$formatted ${count == 1 ? 'follower' : 'followers'}';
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

  // Untuk handle proses like agar tidak terjadi race condition dan conflict
  Future<void> _handleLikeTap() async {
    if (_isUpdatingLike) return;
    final nextState = !_isLiked;

    setState(() {
      _isUpdatingLike = true;
      _isLiked = nextState;
      _likeCount += nextState ? 1 : -1;
      if (_likeCount < 0) _likeCount = 0;
    });

    try {
      await widget.onToggleLike?.call(nextState);
    } catch (_) {
      if(!mounted) return;
      setState(() {
        _isLiked = !nextState;
        _likeCount += nextState ? -1 : 1;
        if (_likeCount < 0) _likeCount = 0;
      });
    } finally {
      if(mounted) {
        setState(() => _isUpdatingLike = false);
      }
    }
  }

  // Untuk handle proses save agar tidak terjadi race condition dan conflict
  Future<void> _handleSaveTap() async {
    if (_isUpdatingSave) return;
    final nextState = !_isSaved;

    setState(() {
      _isUpdatingSave = true;
      _isSaved = nextState;
      _saveCount += nextState ? 1 : -1;
      if (_saveCount < 0) _saveCount = 0;
    });

    try {
      await widget.onToggleSave?.call(nextState);
    } catch (_) {
      if(!mounted) return;
      setState(() {
        _isSaved = !nextState;
        _saveCount += nextState ? -1 : 1;
        if(_saveCount < 0) _saveCount = 0;
      });
    } finally {
      if(mounted) {
        setState(() => _isUpdatingSave = false);
      }
    }
  }

  // Untuk handle proses follow agar tidak terjadi race condition dan conflict
  Future<void> _handleFollowTap() async {
    if (_isUpdatingFollow) return;
    final nextState = !_isFollowing;

    setState(() {
      _isUpdatingFollow = true;
      _isFollowing = nextState;
      _followerCount += nextState ? 1 : -1;
      if (_followerCount < 0) _followerCount = 0;
    });

    try {
      await widget.onToggleFollow?.call(nextState);
    } catch (_) {
      if(!mounted) return;
      setState(() {
        _isFollowing = !nextState;
        _followerCount += nextState ? -1 : 1;
        if (_followerCount < 0) _followerCount = 0;
      });
    } finally {
      if(mounted) {
        setState(() => _isUpdatingFollow = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final steps = _parseInstructions(widget.instructions);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F5F1),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: 22),
              _buildMainCard(steps),
              const SizedBox(height: 16),
              _buildAuthorCard(),
            ],
          ),
        ),
      ),
    );
  }

  // Header: Menu Back & Detail Recipe
  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Material(
          color: const Color(0xFFFCFBF8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(17),
            side: const BorderSide(color: Color(0xFFE7E4DC)),
          ),
          child: IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back, color: Color(0xFF666B63)),
          ),
        ),

        const SizedBox(width: 14),

        const Expanded(
          child: Text(
            'Detail Recipe',
            style: TextStyle(
              fontFamily: 'Viga',
              color: Color(0xFF252823),
              fontSize: 26,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  // Main Card: Recipe Image, Title, Category, Cooking Time, Ingredients, Instructions, Like & Save
  Widget _buildMainCard(List<String> steps) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(23),
        border: Border.all(color: const Color(0xFFE7E4DC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Recipe Image Column
              Expanded(
                flex: 1,
                child: AspectRatio(
                  aspectRatio: 1 / 1,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Image.network(
                      widget.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        color: const Color(0xFFE8ECE6),
                        child: const Center(
                          child: Icon(
                            Icons.broken_image_outlined,
                            size: 36,
                            color: Color(0xFF9EB0A2),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 16),

              // Detail Recipe (Title, Category, Cooking Time, Save & Like Menu)
              Expanded(
                flex: 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Recipe Title
                    Text(
                      widget.title,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Viga',
                        color: Color(0xFF252823),
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                          // Badge Category
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFBEBD2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              widget.categoryName,
                              style: const TextStyle(
                                fontFamily: 'Viga',
                                color: Color(0xFFA65E14),
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),

                          // Badge Cooking Time
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8ECE6),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.schedule_rounded,
                                        size: 13,
                                        color: Color(0xFF405747),
                                      ),
                                      const SizedBox(width: 4),
                                      Flexible(
                                        child: Text(
                                          _formatCookingTime(widget.cookingTime),
                                          softWrap: true,
                                          style: const TextStyle(
                                            fontFamily: 'Viga',
                                            color: Color(0xFF405747),
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  )
                          ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    // Menu: Like & Save
                    Row(
                      children: [
                        _buildActionIcon(
                          icon: _isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          color: _isLiked ? const Color(0xFFD94A4A) : const Color(0xFF666B63),
                          count: _formatCount(_likeCount),
                          onTap: _handleLikeTap,
                        ),

                        const SizedBox(width: 12),
                        _buildActionIcon(
                          icon: _isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                          color: _isSaved ? const Color(0xFF405747)  : const Color(0xFF666B63),
                          count: _formatCount(_saveCount),
                          onTap: _handleSaveTap,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Divider(height: 1, color: Color(0xFFE7E4DC)),
          ),

          // Recipe Description
          const Text(
            'Description',
            style: TextStyle(
              fontFamily: 'Viga',
              color: Color(0xFF252823),
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            widget.description,
            style: const TextStyle(
              fontFamily: 'Viga',
              color: Color(0xFF4F544D),
              fontSize: 14,
              height: 1.5,
            ),
          ),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Divider(height: 1, color: Color(0xFFE7E4DC)),
          ),

          // Recipe Ingredients
          _buildSectionHeader(
            'Ingredients', 
            trailing: '${widget.ingredients.length} ${widget.ingredients.length == 1 ? 'item' : 'items'}'
          ),

          const SizedBox(height: 12),

          for (var i = 0; i < widget.ingredients.length; i++) ...[
            Builder(builder: (_) {
              final item = widget.ingredients[i];
              final name = item['name'].toString();
              final qty = item['quantity'].toString();
              final unit = item['unit'].toString();
              final amount = '$qty $unit'.trim();

              return Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Color(0xFF405747),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      name,
                      style: const TextStyle(
                        fontFamily: 'Viga',
                        color: Color(0xFF252823),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF6F5F1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      amount,
                      style: const TextStyle(
                        fontFamily: 'Viga',
                        color: Color(0xFF666B63),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              );
            }),

            if (i < widget.ingredients.length - 1) const SizedBox(height: 10),
          ],

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Divider(height: 1, color: Color(0xFFE7E4DC)),
          ),

          // Recipe Instructions
          _buildSectionHeader(
            'Instructions',
            trailing: '${steps.length} ${steps.length == 1 ? 'step' : 'steps'}',
          ),

          const SizedBox(height: 12),

          for (var i = 0; i < steps.length; i++) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 26,
                  height: 26,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE8ECE6),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${i + 1}',
                    style: const TextStyle(
                      fontFamily: 'Viga',
                      color: Color(0xFF405747),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(
                      steps[i],
                      style: const TextStyle(
                        fontFamily: 'Viga',
                        color: Color(0xFF252823),
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            if (i < steps.length - 1) const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }

  // Section Icon Action (Like & Save) untuk Respon ketika Ikon Like dan Save di pencet
  Widget _buildActionIcon({
    required IconData icon,
    required Color color,
    required String count,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              transitionBuilder: (child, animation) =>
                  ScaleTransition(scale: animation, child: child),
              child: Icon(
                icon,
                key: ValueKey(icon),
                color: color,
                size: 20,
              ),
            ),

            const SizedBox(width: 4),

            Text(
              count,
              style: TextStyle(
                fontFamily: 'Viga',
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Header untuk tiap section (ingredients & instructions) dengan teks kanan sebagai keterangan jumlah item 
  Widget _buildSectionHeader(String title, {String? trailing}) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontFamily: 'Viga',
              color: Color(0xFF252823),
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if(trailing != null)
          Text(
            trailing,
            style: const TextStyle(
              fontFamily: 'Viga',
              color: Color(0xFF666B63),
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
            ),
          ),
      ],
    );
  }

  // Card Author Recipe
  Widget _buildAuthorCard() {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(23),
      child: InkWell(
        onTap: _openAuthorProfile,
        borderRadius: BorderRadius.circular(23),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(23),
            border: Border.all(color: const Color(0xFFE7E4DC)),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: const Color(0xFFE8ECE6),
                backgroundImage: NetworkImage(widget.authorPhotoUrl),
              ),
              const SizedBox(width: 12),

              // Recipe Author Detail
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Recipe Author Name
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            widget.authorName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Viga',
                              color: Color(0xFF252823),
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),

                        // Jika author nya sama dengan orang yang membuka recipe tersebut, kasih tanda "You"
                        if (widget.isOwnRecipe) ...[
                          const SizedBox(width: 6),
                          const Text(
                            '(You)',
                            style: TextStyle(
                              fontFamily: 'Viga',
                              color: Color(0xFF666B63),
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ],
                    ),

                    const SizedBox(height: 2),

                    // Recipe Author Follower
                    Text(
                      _formatFollowers(_followerCount),
                      style: const TextStyle(
                        fontFamily: 'Viga',
                        color: Color(0xFF666B63),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

               // Jika author nya sama dengan orang yang membuka recipe tersebut, sembunyikan tombol Follow 
              if (!widget.isOwnRecipe) ...[
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _handleFollowTap,
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: _isFollowing ? const Color(0xFFD8DCE0) : const Color(0xFF5A768C),
                    foregroundColor: _isFollowing ? const Color(0xFF3E4448) : Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: Text(
                    _isFollowing ? 'Unfollow' : 'Follow',
                    style: const TextStyle(
                      fontFamily: 'Viga',
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}