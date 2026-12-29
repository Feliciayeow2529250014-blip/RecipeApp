import 'dart:io';
import 'package:flutter/material.dart';
import 'package:pantrypick/screens/login_screen.dart';
import 'package:pantrypick/services/database_manager.dart' as database;
import 'package:pantrypick/widgets/error_message.dart';
import 'package:pantrypick/main.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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
  String? gender;

  final db = database.DatabaseManager();

  String _errorTextName = '';
  String _errorTextUsername = '';
  String _errorSelectedGender = '';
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
        duration: Duration(seconds: 2),
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  void register() async {
    String name = _nameController.text;
    String username = _usernameController.text;
    String email = _emailController.text;
    String password = _passwordController.text;

    setState(() {
      if(name.isEmpty){
        _errorTextName = ErrorMessageAuth.nameNoInput;
      } else {
        _errorTextName = '';
      }

      if(username.isEmpty){
        _errorTextUsername = ErrorMessageAuth.usernameNoInput;
      } else if(username.contains(RegExp(r'\s'))){
        _errorTextUsername = ErrorMessageAuth.usernameContainSpace;
      } else if(username.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))){
        _errorTextUsername = ErrorMessageAuth.usernameContainSymbol;
      } else {
        _errorTextUsername = '';
      }

      if((gender ?? '').isEmpty){
        _errorSelectedGender = ErrorMessageAuth.genderNoSelect;
      } else {
        _errorSelectedGender = '';
      }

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

    if(_errorTextName.isNotEmpty || _errorTextUsername.isNotEmpty || _errorSelectedGender.isNotEmpty || _errorTextEmail.isNotEmpty || _errorTextPassword.isNotEmpty){
      return;
    }

    // Set isLoading jadi true untuk proses register agar user tidak dapat spam button Create Account
    setState(() {
      _isLoading = true;
    });

    try {
      bool usernameExist = await db.checkUsernameExist(username.toLowerCase());
      bool emailExist = await db.checkEmailExist(email.toLowerCase());
      
      if(!mounted) return;

      if(usernameExist || emailExist) {
        setState(() {
          _errorTextUsername = usernameExist ? ErrorMessageAuth.usernameAlreadyTaken : '';
          _errorTextEmail = emailExist ? ErrorMessageAuth.emailAlreadyTaken : '';
        });
        return;
      }

      // Proses register ke databse menggunakan input data user
      bool success = await db.register(name, username.toLowerCase(), gender!, email.toLowerCase(), password);

      if(!mounted) return;

      // Jika registrasi berhasil, arahkan user ke MainScreen
      if(success) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => MainScreen()),
          (route) => false,
        );
      } else {
        // Case ketika gagal registrasi (register mengembalikan nilai false)
        showErrorSnackBar('Registration failed. Please try again.');
      }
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
      String errorMessage;
      switch (e.code) {
        // Terlalu banyak percobaan gagal
        case 'over_request_rate_limit':
          errorMessage = 'Too many requests. Please try again later.';
          break;
         // Koneksi internet lambat atau server supabase terlambat respon
        case 'request_timeout':
          errorMessage = 'Request timeout. Try again.';
          break;
        // Tidak ada error yang diberikan (Kemungkinan besar karena saat proses login, tiba-tiba koneksi internet terputus)
        default:
          errorMessage = 'Registration failed. Try again.';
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
                  errorText: _errorTextName.isNotEmpty ? _errorTextName : null,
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
                  errorText: _errorTextUsername.isNotEmpty ? _errorTextUsername : null,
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

              // Input Gender
              Text(
                'Gender',
                style: TextStyle(
                  fontFamily: 'Viga',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF232522),
                ),
              ),

              SizedBox(height: 8),

              DropdownButtonFormField<String>(
                initialValue: gender,
                style: TextStyle(
                  fontFamily: 'Viga',
                  fontSize: 15,
                  color: Color(0xFF232522),
                ),
                decoration: InputDecoration(
                  hintText: 'Select Gender',
                  hintStyle: TextStyle(
                    fontFamily: 'Viga',
                    color: Color(0xFF8C8E89),
                    fontSize: 15,
                  ),
                  errorText: _errorSelectedGender.isNotEmpty ? _errorSelectedGender : null,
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
                      width: 1.2,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: Color(0xFF43614A),
                      width: 1.5,
                    ),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: Colors.redAccent,
                      width: 1.2,
                    ),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: Colors.redAccent,
                      width: 1.5,
                    ),
                  ),
                ),
                items: [
                  DropdownMenuItem(value: 'male', child: Text('Male')),
                  DropdownMenuItem(value: 'female', child: Text('Female')),
                ],
                onChanged: (value) {
                  setState(() {
                    gender = value;
                    _errorSelectedGender = '';
                  });
                },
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
                  onPressed: _isLoading ? null : () => register(),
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
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => LoginScreen()),
                      );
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