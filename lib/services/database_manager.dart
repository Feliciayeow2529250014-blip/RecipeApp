import 'package:supabase_flutter/supabase_flutter.dart';

class DatabaseManager {
  // Mengambil instance Supabase yang sudah diinisialisasi di main.dart
  final SupabaseClient supabase = Supabase.instance.client;

  // Method untuk cek apakah user masih status login atau logout
  bool isSignedIn() {
    return supabase.auth.currentSession != null;
  }

  // Method untuk logout user
  Future<void> signOut() async {
    await supabase.auth.signOut();
  }

  // Method untuk cek apakah data yang diminta sudah ada di database atau belum
  Future<bool> checkUsernameExist(String username) async {
    try{
      final bool exists = await supabase.rpc('usernameexist', params: {'inputusername': username});

      if(exists){
        return true;
      } else {
        return false;
      }
    } catch(e) {
      print("Failed to fetch data from database\nError: " + e.toString());
      return false;
    }
  }

  // Method untuk cek apakah data yang diminta sudah ada di database atau belum
  Future<bool> checkEmailExist(String email) async {
    try{
      final bool exists = await supabase.rpc('emailexist', params: {'inputemail': email});

      if(exists){
        return true;
      } else {
        return false;
      }
    } catch(e) {
      print("Failed to fetch data from database\nError: " + e.toString());
      return false;
    }
  }

  // Method untuk register user data ke database
  Future<bool> register(String name, String username, String email, String password) async {
    try {
      final AuthResponse res = await supabase.auth.signUp(
        email: email,
        password: password
      );

      final User? user = res.user;
      if(user == null) return false;

      await supabase.from('profiles').insert({
        'id': user.id,
        'username': username,
        'fullname': name
      });

      return true;
    } catch (e) {
      print('Failed to register user data\nError: ' + e.toString());
      rethrow;
    }
  }

  // Method untuk login user
  Future<AuthResponse> login(String email, String password) async {
    try{
      return await supabase.auth.signInWithPassword(
        email: email,
        password: password
      );
    } catch (e){
      print("Failed to Sign In User\nError: " + e.toString());
      rethrow;
    }
  }

}