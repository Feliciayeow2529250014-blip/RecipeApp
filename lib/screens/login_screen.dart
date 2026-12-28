import 'dart:io';
import 'package:flutter/material.dart';
import 'package:pantrypick/main.dart';
import 'package:pantrypick/screens/register_screen.dart';
import 'package:pantrypick/services/database_manager.dart' as database;
import 'package:pantrypick/widgets/error_message.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  final db = database.DatabaseManager();

  String _errorTextEmail = '';
  String _errorTextPassword = '';
  bool _isLoading = false;

  bool _obscurePassword = true;

  void showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        duration: Duration(seconds: 3),
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  void login() async {
    String email = _emailController.text;
    String password = _passwordController.text;

    setState(() {
      if(email.isEmpty){
        _errorTextEmail = ErrorMessageAuth.emailNoInput;
      } else if(email.contains(RegExp(r'\s'))){
        _errorTextEmail = ErrorMessageAuth.emailContainSpace;
      } else if(!email.contains(RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$'))){
        _errorTextEmail = ErrorMessageAuth.emailInvalid;
      } else {
        _errorTextEmail = '';
      }

      if(password.isEmpty){
        _errorTextPassword = ErrorMessageAuth.passwordNoInput;
      } else if(!password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))){
        _errorTextPassword = ErrorMessageAuth.passwordMin1Symbol;
      } else if(password.length < 8){
        _errorTextPassword = ErrorMessageAuth.passwordMin8Character;
      } else {
        _errorTextPassword = '';
      }
    });

    if(_errorTextEmail.isNotEmpty || _errorTextPassword.isNotEmpty){
      return;
    }

    // Set isLoading jadi true untuk proses login agar user tidak dapat spam button Login
    setState(() {
      _isLoading = true;
    });

    try {
      // Memanggil method untuk login berdasarkan input data user
      await db.login(email.trim(), password);

      if (!mounted) return;

      // Jika email dan password benar, Arahkan user ke MainScreen
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => MainScreen()),
        (route) => false,
      );
      // Case ketika tidak ada koneksi internet di perangkat user
    } on SocketException {
      if(!mounted) return;
      // Menampilkan pesan error melalui SnackBar
      showErrorSnackBar('No internet connection. Please check your network and try again.');
      // Case ketika server supabase sedang ganggauan atau koneksi internet buruk
    } on AuthRetryableFetchException {
      if(!mounted) return;
      // Menampilkan pesan error melalui SnackBar
      showErrorSnackBar('Unable to connect to server. Please check your internet connection.');
      // Case ketika server supabase merespon login user dan mengembalikan respon berupa error
    } on AuthException catch (e) {
      if(!mounted) return;
      String errorMessage = '';
      switch(e.code){
        // Email atau Password salah
        case 'invalid_credentials':
          errorMessage = 'Email or Password is invalid.';
          break;
        // Terlalu banyak percobaan gagal
        case 'over_request_rate_limit':
          errorMessage = 'Too many request. Retry after 5 minutes.';
          break;
        // Koneksi internet lambat atau server supabase terlambat respon
        case 'request_timeout':
          errorMessage = 'Request timeout. Try again.';
          break;
        // Tidak ada error yang diberikan (Kemungkinan besar karena saat proses login, tiba-tiba koneksi internet terputus)
        default:
          errorMessage = 'Login failed. Try again.';
          break;
      }
      // Menampilkan pesan error melalui SnackBar
      showErrorSnackBar(errorMessage);
    } catch (e) {
      if(!mounted) return;
      // Menampilkan pesan error melalui SnackBar
      showErrorSnackBar('An error occurred. Try again.');
    } finally {
      if(mounted) {
        setState((){
          _isLoading = false;
        });
      }
    }
  }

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
                  errorText: _errorTextEmail.isNotEmpty ? _errorTextEmail : null,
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
                  errorText: _errorTextPassword.isNotEmpty ? _errorTextPassword : null,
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
                  onPressed: _isLoading ? null : () => login(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF43614A),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _isLoading ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Loading...', 
                        style: TextStyle(
                          fontFamily: 'Viga'
                        )
                      ),

                      SizedBox(width: 10),

                      SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ) : Text(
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
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => RegisterScreen()),
                      );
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