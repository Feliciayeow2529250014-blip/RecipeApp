import 'package:flutter/material.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF6F6F2),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: 16),

              // Logo Aplikasi
              Center(
                child: Container(
                  width: 140,
                  height: 140,
                  padding: EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 16,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Color(0xFFC6EAE4),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.asset('images/icon.jpeg')
                        )
                      ],
                    ),
                  ),
                ),
              ),

              SizedBox(height: 36),

              Text(
                'Welcome back',
                style: TextStyle(
                  fontFamily: 'Viga',
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF232522),
                  letterSpacing: -0.5,
                ),
              ),

              SizedBox(height: 6),

              Text(
                'A little inspiration for your next meal.',
                style: TextStyle(
                  fontFamily: 'Viga',
                  fontSize: 15,
                  color: Color(0xFF6B6E68),
                ),
              ),

              SizedBox(height: 28),

              // Input Email
              Text(
                'Email address',
                style: TextStyle(
                  fontFamily: 'Viga',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF232522),
                ),
              ),

              SizedBox(height: 8),

              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                style: TextStyle(
                  fontFamily: 'Viga',
                  fontSize: 15, 
                  color: Color(0xFF232522)
                ),
                decoration: InputDecoration(
                  hintText: 'johndoe@example.com',
                  hintStyle: TextStyle(
                    fontFamily: 'Viga',
                    color: Color(0xFF8C8E89), 
                    fontSize: 15
                  ),
                  filled: true,
                  fillColor: Color(0xFFFCFCFA),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 16,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: Color(0xFFE7E8E3), 
                      width: 1.2
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: Color(0xFF43614A), 
                      width: 1.5
                    ),
                  ),
                ),
              ),

              SizedBox(height: 20),

              // Input Password
              Text(
                'Password',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF232522),
                ),
              ),

              SizedBox(height: 8),

              TextField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                style:  TextStyle(
                  fontFamily: 'Viga',
                  fontSize: 15, 
                  color: Color(0xFF232522)
                ),
                decoration: InputDecoration(
                  hintText: 'Enter your password',
                  hintStyle:  TextStyle(
                    fontFamily: 'Viga',
                    color: Color(0xFF8C8E89), 
                    fontSize: 15
                  ),
                  filled: true,
                  fillColor: Color(0xFFFCFCFA),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 16,
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(_obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      color: Color(0xFF6B6E68),
                      size: 22,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: Color(0xFFE7E8E3),
                      width: 1.2
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: Color(0xFF43614A), 
                      width: 1.5
                      ),
                  ),
                ),
              ),

              SizedBox(height: 42),

              // Button Login
              SizedBox(
                height: 54,
                child: ElevatedButton(
                  onPressed: () {
                    // Navigator untuk Proses Backend Login
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF43614A),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child:  Text(
                    'Log in',
                    style: TextStyle(
                      fontFamily: 'Viga',
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              SizedBox(height: 24),

              // Menu untuk Register, Jika Belum Punya Akun
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'New to PantryPick?',
                    style: TextStyle(
                      fontFamily: 'Viga',
                      fontSize: 14,
                      color: Color(0xFF6B6E68),
                    ),
                  ),
                  
                  SizedBox(width: 3),

                  GestureDetector(
                    onTap: () {
                      // Navigator untuk Mengarahkan ke Halaman Register
                    },
                    child:  Text(
                      'Register',
                      style: TextStyle(
                        fontFamily: 'Viga',
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF43614A),
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 56),

              // Tagline
              Text(
                'Good ingredients. Great ideas. Your community.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Viga',
                  fontSize: 13,
                  color: Color(0xFF8C8E89),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}