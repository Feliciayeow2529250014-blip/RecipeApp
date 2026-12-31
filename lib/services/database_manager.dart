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
  Future<bool> register(String name, String username, String gender, String email, String password) async {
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
        'fullname': name,
        'gender': gender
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

  // Method untuk update data user
  Future<bool> updateDataUser(String username, String name,String gender, String? image, String? bio, String? location) async {
    try {
      final result = await supabase.rpc('updatedatauser', params: {
        'inputusername': username,
        'inputfullname': name,
        'inputgender': gender,
        'inputavatar_url': image,
        'inputbio': bio,
        'inputlocation': location
      });

      if(result) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      print("Failed to Update Data User\nError: " + e.toString());
      rethrow;
    }
  }

  // Method untuk delete data user
  Future<bool> deleteDataUser() async {
    try {
      final result = await supabase.rpc('deletedatauser');

      if(result) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      print("Failed to Delete Data User\nError: " + e.toString());
      rethrow;
    }
  }

  // Method untuk menambahkan recipe ke daftar saved
  Future<bool> addSavedRecipes(String idRecipes) async {
    try {
      final result = await supabase.rpc('addsavedrecipes', params: {'inputrecipes': idRecipes});

      if(result) {
        return true;
      }

      return false;
    } catch(e) {
      print("Failed to Add Saved Recipes\nError: " + e.toString());
      rethrow;
    }
  }

  // Method untuk menghapus recipe dari daftar saved
  Future<bool> removeSavedRecipes(String idRecipes) async {
    try {
      final result = await supabase.rpc('removesavedrecipes', params: {'inputrecipes': idRecipes});

      if(result) {
        return true;
      }

      return false;
    } catch(e) {
      print("Failed to Remove Saved Recipes\nError: " + e.toString());
      rethrow;
    }
  }

  // Method untuk mendapatkan total daftar saved recipe
  Future<int> getSavedRecipesCount(String idUser) async {
    try {
      final recipesCount = await supabase.rpc('getsavedrecipescount', params: {'inputuser': idUser });

      return recipesCount;
    } catch (e) {
      print("Failed to Get Saved Recipes Count\nError: " + e.toString());
      rethrow;
    }
  }

  // Method untuk menambahkan follower ke total follower user yang difollow
  Future<bool> addUserFollower(String idUserFollowing) async {
    try {
      final result = await supabase.rpc('adduserfollower', params: {'inputuserfollowing': idUserFollowing });

      return result;
    } catch (e) {
      print("Failed to Add User Follower\nError: " + e.toString());
      rethrow;
    }
  }

  // Method untuk menghapus follower dari total follower user yang difollow
  Future<bool> removeUserFollower(String idUserFollowing) async {
    try {
      final result = await supabase.rpc('removeuserfollower', params: {'inputuserfollowing': idUserFollowing });

      return result;
    } catch (e) {
      print("Failed to Remove User Follower\nError: " + e.toString());
      rethrow;
    }
  }

  // Method untuk mendapatkan total follower user
  Future<int> getFollowersCount(String idUser) async {
    try {
      final followersCount = await supabase.rpc('getfollowerscount', params: {'inputuser': idUser });

      return followersCount;
    } catch (e) {
      print("Failed to Get Followers Count\nError: " + e.toString());
      rethrow;
    }
  }

  // Method untuk mendapatkan total user yang difollow
  Future<int> getFollowingCount(String idUser) async {
    try {
      final followersCount = await supabase.rpc('getfollowingcount', params: {'inputuser': idUser });

      return followersCount;
    } catch (e) {
      print("Failed to Get Following Count\nError: " + e.toString());
      rethrow;
    }
  }

  // Method untuk menambahkan recipe
  Future<bool> addRecipe(String title, String description, String instructions, String image, int cooking_time, List ingredients, String category) async {
    try {
      for (final item in ingredients) {
  print('item: $item | idingredients: ${item['idingredients']}');
}
      print(title);
      print(description);
      print(image);
      print(cooking_time);
      print(ingredients);
      print(instructions);
      print(category);
      final result = await supabase.rpc('addrecipe', params: {
        'inputtitle': title,
        'inputdescription': description,
        'inputimage': image,
        'inputinstructions': instructions,
        'inputcooking_time': cooking_time,
        'inputingredients': ingredients,
        'inputcategory': category
      });

      if(result) {
        return true;
      }

      return false;
    } catch (e) {
      print("Failed to Add Recipe\nError: " + e.toString());
      rethrow;
    }
  }

  // Method untuk mengupdate recipe
  Future<bool> updateRecipe(String recipe, String title, String description, String instructions, String image, int cooking_time, List ingredients, String category) async {
    try {
      final result = await supabase.rpc('updaterecipe', params: {
        'inputrecipe': recipe,
        'inputtitle': title,
        'inputdescription': description,
        'inputimage': image,
        'inputinstructions': instructions,
        'inputcooking_time': cooking_time,
        'inputingredients': ingredients,
        'inputcategory': category
      });

      if(result) {
        return true;
      }

      return false;
    } catch (e) {
      print("Failed to Update Recipe\nError: " + e.toString());
      rethrow;
    }
  }

  // Method untuk menghapus recipe
  Future<bool> removeRecipe(String idRecipe) async {
    try {
      final result = await supabase.rpc('removerecipe', params: {'inputrecipe': idRecipe});

      if(result) {
        return true;
      }

      return false;
    } catch(e) {
      print("Failed to Remove Recipe\nError: " + e.toString());
      rethrow;
    }
  }

  // Method untuk mendapatkan total recipe yang dibuat/post
  Future<int> getRecipesCount(String idUser) async {
    try {
      final recipesCount = await supabase.rpc('getrecipescount', params: {'inputuser': idUser });

      return recipesCount;
    } catch (e) {
      print("Failed to Get Recipes Count\nError: " + e.toString());
      rethrow;
    }
  }

  // Method untuk menambahkan likes ke recipe
  Future<bool> addLikeRecipes(String idRecipes) async {
    try {
      final result = await supabase.rpc('addlikerecipes', params: {'inputrecipes': idRecipes});

      if(result) {
        return true;
      }

      return false;
    } catch(e) {
      print("Failed to Add Like Recipes\nError: " + e.toString());
      rethrow;
    }
  }

  // Method untuk menghapus like dari recipe
  Future<bool> removeLikeRecipes(String idRecipes) async {
    try {
      final result = await supabase.rpc('removelikerecipes', params: {'inputrecipes': idRecipes});

      if(result) {
        return true;
      }

      return false;
    } catch(e) {
      print("Failed to Remove Like Recipes\nError: " + e.toString());
      rethrow;
    }
  }

  // Method untuk mendapatkan total daftar liked
  Future<int> getLikeRecipesCount(String idUser) async {
    try {
      final recipesCount = await supabase.rpc('getlikerecipescount', params: {'inputuser': idUser });

      return recipesCount;
    } catch (e) {
      print("Failed to Get Like Recipes Count\nError: " + e.toString());
      rethrow;
    }
  }

  // Method untuk mendapatkan top 3 recipe dengan like terbanyak
  Future<List> getTopLikedRecipes() async {
    try {
      final List<dynamic> result = await supabase.rpc('gettoplikedrecipes');
      return List.from(result);
    } catch (e) {
      print("Failed to Get Top Liked Recipes\nError: " + e.toString());
      rethrow;
    }
  }

  // Method untuk mendapatkan top 3 user dengan follower terbanyak
  Future<List> getTopUserFollowers() async {
    try {
      final List<dynamic> result = await supabase.rpc('gettopuserfollowers');
      return List.from(result);
    } catch (e) {
      print("Failed to Get Top User Followers\nError: " + e.toString());
      rethrow;
    }
  }

  // Method untuk mendapatkan top 3 rekomendasi recipe berdasarkan ingredient dan category yang sering muncul dari daftar saved
  Future<List> getRecommendedRecipes() async {
    try {
      final List<dynamic> result = await supabase.rpc('getrecommendedrecipes');
      return List.from(result);
    } catch (e) {
      print("Failed to Get Top Recomended Recipes\nError: " + e.toString());
      rethrow;
    }
  }

  // Method untuk mencari nama ingredients berdasarkan query
  Future<List<String>> searchIngredients(String query) async {
    try {
      final List<dynamic> result = await supabase.rpc('searchingredients', params: {'query': query });

      return result
          .map((row) => row['name'] as String)
          .toSet()
          .toList();
    } catch (e) {
      print("Failed to Search Ingredients\nError: " + e.toString());
      rethrow;
    }
  }

  // Method untuk mencari recipes berdasarkan nama dan ingredients
  Future<List<Map<String, dynamic>>> searchRecipes({ String? name, List<String> ingredients = const [], bool matchAllIngredients = true }) async {
    try {
      final cleanName = name?.trim() ?? '';
      final cleanIngredients = ingredients
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      // Kalau belum ada input, kembalikan data kosong
      if (cleanName.isEmpty && cleanIngredients.isEmpty) {
        return [];
      }

      final List<dynamic> result = await supabase.rpc(
        'searchrecipes',
        params: {
          'name': cleanName,
          'ingredients_list': cleanIngredients,
          'match_all': matchAllIngredients,
        },
      );
      return result
          .map((row) => Map<String, dynamic>.from(row))
          .toList();
    } catch (e) {
      print("Failed to Search Recipes\nError: " + e.toString());
      rethrow;
    }
  }

  // Method untuk mendapatkan data category
  Future<List> getDataCategorys() async {
    try {
      final result = await supabase.rpc('getdatacategorys');
      return List.from(result);
    } catch (e) {
      print("Failed to Get Data Categorys\nError: " + e.toString());
      rethrow;
    }
  }

  // Method untuk mendapatkan data Ingredients
  Future<List> getDataIngredients() async {
    try {
      final result = await supabase.rpc('getdataingredients');
      return List.from(result);
    } catch (e) {
      print("Failed to Get Data Ingredients\nError: " + e.toString());
      rethrow;
    }
  }

  // Method untuk mendapatkan detail recipe
  Future getDetailRecipe(String idRecipe) async {
    try {
      final List<dynamic> result = await supabase.rpc(
        'getdetailrecipe',
        params: {'inputrecipe': idRecipe},
      );

      return Map<String, dynamic>.from(result.first);
    } catch (e) {
      print('Failed to Get Detail Recipe\nError: $e');
      rethrow;
    }
  }

  // Method untuk mendapatkan recipe yang di save
  Future<List> getSavedRecipes() async {
    try {
      final response = await supabase.rpc('getsavedrecipes');
      return List.from(response ?? []);
    } catch (e) {
      rethrow;
    }
  }

  // Method untuk mendapatkan detail user
  Future getDetailUser(String userId) async {
    try {
      final response = await supabase.rpc( 'getdetailuser', params: {'inputuser': userId} );

      return Map<String, dynamic>.from(response as Map);
    } catch (e) {
      rethrow;
    }
  }
}