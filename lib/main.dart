import 'package:flutter/material.dart';
import 'package:pantrypick/screens/search_screen.dart';
import 'screens/create_recipe_screen.dart';
import 'screens/login_screen.dart';
import 'widgets/navigation_bottom.dart';
import 'screens/home_screen.dart';
import 'screens/favorite_screen.dart';
import 'screens/profile_screen.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:pantrypick/services/database_manager.dart' as database;

Future<void> main() async {
  // Memastikan semuanya sudah di load baru menampilkan HomeScreen
  WidgetsFlutterBinding.ensureInitialized();

  // Membaca data supabase dari .env
  await dotenv.load(fileName: ".env");

  try {
    // Inisialisasi database Supabase di Lokal 
    await Supabase.initialize(
      url: dotenv.env['SUPABASE_URL'] ?? '',
      publishableKey: dotenv.env['SUPABASE_PUBLISHED_KEY'] ?? '',
    );

    // Test query biar ketahuan apakah database benar" terhubung atau tidak 
    await Supabase.instance.client.from('test').select().limit(1);
    print("Berhasil Terhubung dengan Database!");
  } catch(e){
    print("Gagal Terhubung dengan Database\nError: " + e.toString());
  }

  runApp(const MainApp());
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  final db = database.DatabaseManager();
  late final isSignedIn = db.isSignedIn();

  @override
  Widget build(BuildContext context) {
    // Untuk tes per halaman, Unblok kode ini kalau mau pakai
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
      ),
      home: SearchScreen(),
    );

    // return MaterialApp(
    //   debugShowCheckedModeBanner: false,
    //   theme: ThemeData(
    //     useMaterial3: true,
    //   ),
    //   home: isSignedIn ? MainScreen() : LoginScreen()
    // );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 1;

  final List<Widget> _screens = [
    FavoriteScreen(),
    HomeScreen(),
    CreateRecipeScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBottom(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
    );
  }
}