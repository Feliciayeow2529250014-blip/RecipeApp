import 'package:flutter/material.dart';
import 'package:pantrypick/screens/login_screen.dart';
import 'package:pantrypick/services/database_manager.dart' as database;

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final db = database.DatabaseManager();

  // Data profil disimpan dalam state agar siap diedit nanti
  String fullName = 'Jane Doe';
  String username = '@janedoe';
  String bio = 'Sharing seasonal recipes, pantry staples, and kitchen notes from my home kitchen.';
  String email = 'jane.doe@example.com';
  String location = 'Portland';

  Future<void> signOut() async {
    await db.signOut();

    if(!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // 1. HEADER PROFIL (Gaya Instagram)
              Row(
                children: [
                  const CircleAvatar(
                    radius: 40,
                    child: Text('JD', style: TextStyle(fontSize: 22)),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStat('24', 'Recipes'),
                        _buildStat('18', 'Saved'),
                        _buildStat('128', 'Followers'),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Nama, Username & Ikon Pensil Edit
              Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fullName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(username, style: const TextStyle(fontSize: 13)),
                    ],
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () {
                      // Nanti panggil fungsi edit profil dan setState di sini
                    },
                    icon: const Icon(Icons.edit_outlined, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Bio Singkat
              Text(bio),
              const SizedBox(height: 24),

              // 2. SHARE A RECIPE
              const Text(
                'Share a recipe',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Container(
                decoration: _boxDecoration(),
                child: const ListTile(
                  leading: Icon(Icons.add),
                  title: Text('Wanna share your recipe'),
                ),
              ),
              const SizedBox(height: 20),

              // 3. CONTAINER INFO AKUN
              Container(
                decoration: _boxDecoration(),
                child: Column(
                  children: [
                    ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Icons.person_outline),
                      ),
                      title: const Text(
                        'Full name',
                        style: TextStyle(fontSize: 12),
                      ),
                      subtitle: Text(
                        fullName,
                        style: const TextStyle(fontSize: 15),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Icons.email_outlined),
                      ),
                      title: const Text(
                        'Email',
                        style: TextStyle(fontSize: 12),
                      ),
                      subtitle: Text(
                        email,
                        style: const TextStyle(fontSize: 15),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Icons.location_on_outlined),
                      ),
                      title: const Text(
                        'Location',
                        style: TextStyle(fontSize: 12),
                      ),
                      subtitle: Text(
                        location,
                        style: const TextStyle(fontSize: 15),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 4. CONTAINER AKTIVITAS RESEP
              Container(
                decoration: _boxDecoration(),
                child: const Column(
                  children: [
                    ListTile(
                      leading: CircleAvatar(child: Icon(Icons.search)),
                      title: Text('Search by ingredient'),
                    ),
                    Divider(height: 1),
                    ListTile(
                      leading: CircleAvatar(child: Icon(Icons.favorite)),
                      title: Text('Saved recipes'),
                    ),
                    Divider(height: 1),
                    ListTile(
                      leading: CircleAvatar(
                        child: Icon(Icons.notifications_none),
                      ),
                      title: Text('Notifications'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 5. CONTAINER BANTUAN
              Container(
                decoration: _boxDecoration(),
                child: const Column(
                  children: [
                    ListTile(
                      leading: CircleAvatar(child: Icon(Icons.help_outline)),
                      title: Text('Help center'),
                    ),
                    Divider(height: 1),
                    ListTile(
                      leading: CircleAvatar(child: Icon(Icons.shield_outlined)),
                      title: Text('Privacy & terms'),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // 6. CONTAINER LOGOUT
              Container(
                decoration: _boxDecoration(),
                child: Column(
                  children: [
                    ListTile(
                      leading: CircleAvatar(child: Icon(Icons.logout)),
                      title: Text('Logout'),
                      onTap: () {
                        signOut();
                      }
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  BoxDecoration _boxDecoration() {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: Colors.black12),
    );
  }

  Widget _buildStat(String count, String label) {
    return Column(
      children: [
        Text(
          count,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
