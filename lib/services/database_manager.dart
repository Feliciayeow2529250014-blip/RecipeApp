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
      final bool exists = await supabase.rpc('usernameExist', params: {'inputusername': username});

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
      final bool exists = await supabase.rpc('emailExist', params: {'inputemail': email});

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
      final result = await supabase.rpc('updateDataUser', params: {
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
      final result = await supabase.rpc('deleteDataUser');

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
      final result = await supabase.rpc('addSavedRecipes', params: {'inputrecipes': idRecipes});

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
      final result = await supabase.rpc('removeSavedRecipes', params: {'inputrecipes': idRecipes});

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
      final recipesCount = await supabase.rpc('getSavedRecipesCount', params: {'inputuser': idUser });

      return recipesCount;
    } catch (e) {
      print("Failed to Get Saved Recipes Count\nError: " + e.toString());
      rethrow;
    }
  }

  // Method untuk menambahkan follower ke total follower user yang difollow
  Future<bool> addUserFollower(String idUserFollowing) async {
    try {
      final result = await supabase.rpc('addUserFollower', params: {'inputuserfollowing': idUserFollowing });

      return result;
    } catch (e) {
      print("Failed to Add User Follower\nError: " + e.toString());
      rethrow;
    }
  }

  // Method untuk menghapus follower dari total follower user yang difollow
  Future<bool> removeUserFollower(String idUserFollowing) async {
    try {
      final result = await supabase.rpc('removeUserFollower', params: {'inputuserfollowing': idUserFollowing });

      return result;
    } catch (e) {
      print("Failed to Remove User Follower\nError: " + e.toString());
      rethrow;
    }
  }

  // Method untuk mendapatkan total follower user
  Future<int> getFollowersCount(String idUser) async {
    try {
      final followersCount = await supabase.rpc('getFollowersCount', params: {'inputuser': idUser });

      return followersCount;
    } catch (e) {
      print("Failed to Get Followers Count\nError: " + e.toString());
      rethrow;
    }
  }

  // Method untuk mendapatkan total user yang difollow
  Future<int> getFollowingCount(String idUser) async {
    try {
      final followersCount = await supabase.rpc('getFollowingCount', params: {'inputuser': idUser });

      return followersCount;
    } catch (e) {
      print("Failed to Get Following Count\nError: " + e.toString());
      rethrow;
    }
  }

  // Method untuk menambahkan recipe
  Future<bool> addRecipe(String title, String description, String instructions, String image, int cooking_time, List ingredients, String category) async {
    try {
      final result = await supabase.rpc('addRecipe', params: {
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
      final result = await supabase.rpc('updateRecipe', params: {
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
      final result = await supabase.rpc('removeRecipe', params: {'inputrecipe': idRecipe});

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
      final recipesCount = await supabase.rpc('getRecipesCount', params: {'inputuser': idUser });

      return recipesCount;
    } catch (e) {
      print("Failed to Get Recipes Count\nError: " + e.toString());
      rethrow;
    }
  }

  // Method untuk menambahkan likes ke recipe
  Future<bool> addLikeRecipes(String idRecipes) async {
    try {
      final result = await supabase.rpc('addLikeRecipes', params: {'inputrecipes': idRecipes});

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
      final result = await supabase.rpc('removeLikeRecipes', params: {'inputrecipes': idRecipes});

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
      final recipesCount = await supabase.rpc('getLikeRecipesCount', params: {'inputuser': idUser });

      return recipesCount;
    } catch (e) {
      print("Failed to Get Like Recipes Count\nError: " + e.toString());
      rethrow;
    }
  }

  // Method untuk mendapatkan top 3 recipe dengan like terbanyak
  Future<List> getTopLikedRecipes() async {
    try {
      final List<dynamic> result = await supabase.rpc('getTopLikedRecipes');
      return List.from(result);
    } catch (e) {
      print("Failed to Get Top Liked Recipes\nError: " + e.toString());
      rethrow;
    }
  }

  // Method untuk mendapatkan top 3 user dengan follower terbanyak
  Future<List> getTopUserFollowers() async {
    try {
      final List<dynamic> result = await supabase.rpc('getTopUserFollowers');
      return List.from(result);
    } catch (e) {
      print("Failed to Get Top User Followers\nError: " + e.toString());
      rethrow;
    }
  }

  // Method untuk mendapatkan top 3 rekomendasi recipe berdasarkan ingredient dan category yang sering muncul dari daftar saved
  Future<List> getRecommendedRecipes() async {
    try {
      final List<dynamic> result = await supabase.rpc('getRecommendedRecipes');
      return List.from(result);
    } catch (e) {
      print("Failed to Get Top Recomended Recipes\nError: " + e.toString());
      rethrow;
    }
  }

  // Method untuk mencari nama ingredients berdasarkan query
 Future<List<String>> searchIngredients(String query) async {
    try {
      final List<dynamic> result = await supabase
          .from('ingredients')
          .select('name')
          .ilike('name', '%${query.trim()}%')
          .order('name')
          .limit(20);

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
  Future<List<Map<String, dynamic>>> searchRecipes({
    String? name,
    List<String> ingredients = const [],
    bool matchAllIngredients = true,
  }) async {
    try {
      final recipeName = name?.trim() ?? '';
      final selectedIngredients = ingredients
          .map((ingredient) => ingredient.trim())
          .where((ingredient) => ingredient.isNotEmpty)
          .toSet()
          .toList();
      Set<String>? matchingRecipeIds;

      if (selectedIngredients.isNotEmpty) {
        if (matchAllIngredients) {
          final List<Set<String>> ingredientRecipeIds =
              await Future.wait<Set<String>>(
            selectedIngredients.map<Future<Set<String>>>((ingredient) async {
              final List<dynamic> rows = await supabase
                  .from('recipe_ingredients')
                  .select('idRecipes, ingredients!inner(name)')
                  .eq('ingredients.name', ingredient);
              return rows.map((row) => row['idRecipes'] as String).toSet();
            }),
          );

          for (final recipeIds in ingredientRecipeIds) {
            if (matchingRecipeIds == null) {
              matchingRecipeIds = Set<String>.from(recipeIds);
            } else {
              matchingRecipeIds.removeWhere(
                (recipeId) => !recipeIds.contains(recipeId),
              );
            }
          }
        } else {
          final List<dynamic> rows = await supabase
              .from('recipe_ingredients')
              .select('idRecipes, ingredients!inner(name)')
              .inFilter('ingredients.name', selectedIngredients);
          matchingRecipeIds = rows
              .map((row) => row['idRecipes'] as String)
              .toSet();
        }

        if (matchingRecipeIds == null || matchingRecipeIds.length == 0) {
          return [];
        }
      }

      var query = supabase
          .from('recipes')
          .select('id, title, description, image_url, cooking_time');
      if (recipeName.isNotEmpty) {
        query = query.ilike('title', '%$recipeName%');
      }
      if (matchingRecipeIds != null) {
        query = query.inFilter('id', matchingRecipeIds.toList());
      }

      final List<dynamic> result = await query.order(
        'created_at',
        ascending: false,
      );
      return result
          .map((row) => Map<String, dynamic>.from(row))
          .toList();
    } catch (e) {
      print("Failed to Search Recipes\nError: " + e.toString());
      rethrow;
    }
  }
}