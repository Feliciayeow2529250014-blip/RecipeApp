import 'package:flutter/material.dart';
import 'package:pantrypick/screens/search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Data Dummy: Popular Recipes
  List popularRecipes = [
    {
      'name': 'Roasted Vegetable Quinoa Bowl',
      'stats': {
        'likes': '1.2k', 
        'saves': '24'
      },
      'image': 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=400',
    },{
      'name': 'Creamy Tomato Pasta',
      'stats': {
        'likes': '980',
        'saves': '18'
      },
      'image': 'https://images.unsplash.com/photo-1621996346565-e3dbc646d9a9?w=400',
    },
  ];

  // Data Dummy: Popular Cooks (User)
  List popularCooks = [
    {
      'name': 'ItzLynnn',
      'stats': {
        'followers': '103.4k', 
      },
      'image': 'https://cdn.discordapp.com/avatars/211987490410725377/79c008d8ddcd2fdca64c1361ef21263b.webp?size=1280',
    },{
      'name': 'Feli',
      'stats': {
        'followers': '998.3k'
      },
      'image': 'https://cdn.discordapp.com/avatars/856719098347782144/8080c899bedef39492c5ca54c4177803.webp?size=1280',
    },
  ];

  // Data Dummy: Recomended Recipes
  List recomendedRecipes = [
    {
      'name': 'Braised Chicken Noodles',
      'stats': {
        'likes': '9.3k',
        'saves': '2.3k'
      },
      'image': 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTNKIdRwCdJ11n2qIehZx7OyN6PjL8b726gR83nzxJtwA&s=10'
    },{
      'name': 'Braised Chicken Noodles',
      'stats': {
        'likes': '9.3k',
        'saves': '2.3k'
      },
      'image': 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTNKIdRwCdJ11n2qIehZx7OyN6PjL8b726gR83nzxJtwA&s=10'
    }
  ];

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
                  color:  Color(0xFFFAFBF7),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: Color(0xFFE5E6E1), 
                    width: 1.2
                  ),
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
                  border: Border.all(
                    color: Color(0xFFE5E6E1), 
                    width: 1.2
                  ),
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
                    cardLikedThisMonth()
                  ],
                ),
              ),

              SizedBox(height: 20),

              // Card: Most popular cook
              Container(
                decoration: BoxDecoration(
                  color: Color(0xFFFCFDF9),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color:Color(0xFFE5E6E1), width: 1.2
                  ),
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
                    cardPopularCook()
                  ],
                ),
              ),

              SizedBox(height: 20),

              // Card: Most recomended for you
              Container(
                decoration: BoxDecoration(
                  color: Color(0xFFFCFDF9),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color:Color(0xFFE5E6E1), 
                    width: 1.2
                  ),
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
                    cardRecomendedRecipes()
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
    return ListView.separated(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: popularRecipes.length,
      separatorBuilder: (context, index) => Divider(
        height: 1,
        thickness: 1,
        color: Color(0xFFECEEE9),
      ),
      itemBuilder: (context, index) {
        final recipe = popularRecipes[index];
        return InkWell(
          onTap: () {},
          borderRadius: index == popularRecipes.length - 1 ? BorderRadius.vertical(bottom: Radius.circular(24)) : BorderRadius.zero,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.network(
                    recipe['image'],
                    width: 68,
                    height: 68,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 68,
                      height: 68,
                      color: Color(0xFFE2ECE4),
                      child: Icon(Icons.restaurant, color: Color(0xFF2F523B)),
                    ),
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        recipe['name'],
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
                            recipe['stats']['likes'] + ' likes',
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
                              style: TextStyle(
                                color: Color(0xFF757774)
                              )
                            ),
                          ),
                          Text(
                            recipe['stats']['saves'] + ' saves',
                            style: TextStyle(
                              fontFamily: 'Viga',
                              fontSize: 13.5,
                              color: Color(0xFF757774),
                            ),
                          ),
                        ],
                      )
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
    return ListView.separated(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: popularCooks.length,
      separatorBuilder: (context, index) => Divider(
        height: 1,
        thickness: 1,
        color: Color(0xFFECEEE9),
      ),
      itemBuilder: (context, index) {
        final cook = popularCooks[index];
        return InkWell(
          onTap: () {},
          borderRadius: index == popularCooks.length - 1 ? BorderRadius.vertical(bottom: Radius.circular(24)) : BorderRadius.zero,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.network(
                    cook['image'],
                    width: 68,
                    height: 68,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 68,
                      height: 68,
                      color: Color(0xFFE2ECE4),
                      child: Icon(Icons.restaurant, color: Color(0xFF2F523B)),
                    ),
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cook['name'],
                        style: TextStyle(
                          fontFamily: 'Viga',
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1F211E),
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        cook['stats']['followers'] + ' followers',
                        style:  TextStyle(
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
    return ListView.separated(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: recomendedRecipes.length,
      separatorBuilder: (context, index) => Divider(
        height: 1,
        thickness: 1,
        color: Color(0xFFECEEE9),
      ),
      itemBuilder: (context, index) {
        final recipe = recomendedRecipes[index];
        return InkWell(
          onTap: () {},
          borderRadius: index == recomendedRecipes.length - 1 ? BorderRadius.vertical(bottom: Radius.circular(24)) : BorderRadius.zero,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.network(
                    recipe['image'],
                    width: 68,
                    height: 68,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 68,
                      height: 68,
                      color: Color(0xFFE2ECE4),
                      child: Icon(Icons.restaurant, color: Color(0xFF2F523B)),
                    ),
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        recipe['name'],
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
                            recipe['stats']['likes'] + ' likes',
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
                              style: TextStyle(
                                color: Color(0xFF757774)
                              )
                            ),
                          ),
                          Text(
                            recipe['stats']['saves'] + ' saves',
                            style: TextStyle(
                              fontFamily: 'Viga',
                              fontSize: 13.5,
                              color: Color(0xFF757774),
                            ),
                          ),
                        ],
                      )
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