import 'package:flutter/material.dart';
import 'package:tugasakhir/screens/create_recipe_screen.dart';
import 'package:tugasakhir/screens/favorite_screen.dart';
import 'package:tugasakhir/screens/home_screen.dart';
import 'package:tugasakhir/screens/profile_screen.dart';
import 'package:tugasakhir/screens/search_screen.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Pantry Pick',
      theme: ThemeData(fontFamily: 'Viga'),
      home: MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    HomeScreen(),
    FavoriteScreen(),
    ProfileScreen(),
    CreateRecipeScreen(),
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        // Wajib ditambahkan jika item berjumlah 4 atau lebih agar warna muncul
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFFFFFFFF), // Latar putih bersih
        selectedItemColor: const Color(0xFF3E5245), // Hijau sage tua saat aktif
        unselectedItemColor: const Color(
          0xFF9AA59E,
        ), // Abu-abu kehijauan saat tidak aktif
        selectedLabelStyle: const TextStyle(fontFamily: 'Viga', fontSize: 12),
        unselectedLabelStyle: const TextStyle(fontFamily: 'Viga', fontSize: 11),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_border),
            activeIcon: Icon(Icons.favorite),
            label: 'Favorite',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle_outline),
            activeIcon: Icon(Icons.add_circle),
            label: 'Create Recipe',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
