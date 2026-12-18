import 'package:flutter/material.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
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

              // Logo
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
                'Create your account',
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
                'Discover, save and share recipes.',
                style: TextStyle(
                  fontFamily: 'Viga',
                  fontSize: 15,
                  color: Color(0xFF6B6E68),
                ),
              ),

              SizedBox(height: 28),

              // Input Full Name
              Text(
                'Full name',
                style: TextStyle(
                  fontFamily: 'Viga',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF232522),
                ),
              ),

              SizedBox(height: 8),

              TextField(
                controller: _nameController,
                keyboardType: TextInputType.name,
                textCapitalization: TextCapitalization.words,
                style: TextStyle(
                  fontFamily: 'Viga',
                  fontSize: 15, 
                  color: Color(0xFF232522)
                ),
                decoration: InputDecoration(
                  hintText: 'Your full name',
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

              SizedBox(height: 8),

              // Input User Name
              Text(
                'User name',
                style: TextStyle(
                  fontFamily: 'Viga',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF232522),
                ),
              ),

              SizedBox(height: 8),

              TextField(
                controller: _usernameController,
                keyboardType: TextInputType.name,
                textCapitalization: TextCapitalization.words,
                style: TextStyle(
                  fontFamily: 'Viga',
                  fontSize: 15, 
                  color: Color(0xFF232522)
                ),
                decoration: InputDecoration(
                  hintText: 'Your user name',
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
                  hintText: 'you@example.com',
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
                  fontFamily: 'Viga',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF232522),
                ),
              ),

              SizedBox(height: 8),

              TextField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                style: TextStyle(
                  fontFamily: 'Viga',
                  fontSize: 15, 
                  color: Color(0xFF232522)
                ),
                decoration: InputDecoration(
                  hintText: 'Create a password',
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
                      width: 1.2),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: Color(0xFF43614A), 
                      width: 1.5),
                  ),
                ),
              ),

              SizedBox(height: 36),

              // Button Register
              SizedBox(
                height: 54,
                child: ElevatedButton(
                  onPressed: () {
                    // Navigator untuk Proses Backend Register
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF43614A),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    'Create account',
                    style: TextStyle(
                      fontFamily: 'Viga',
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              SizedBox(height: 24),

              // Menu untuk Login, Jika Sudah Punya Akun
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Already have an account?',
                    style: TextStyle(
                      fontFamily: 'Viga',
                      fontSize: 14,
                      color: Color(0xFF6B6E68),
                    ),
                  ),

                  SizedBox(width: 3),

                  GestureDetector(
                    onTap: () {
                      // Navigator untuk Mengarahkan ke Halaman Login
                    },
                    child: Text(
                      'Log in',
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
            ],
          ),
        ),
      ),
    );
  }
}