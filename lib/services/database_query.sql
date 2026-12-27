-- CONFIG QUERY DATABASE PANTRY PICK (JANGAN DI SENTUH / MODIFIKASI)

-- Table Profiles (Email tidak dimasukkan karena sudah ada di table auth.users bawaan Supabase)
CREATE TABLE IF NOT EXISTS public.profiles ( 
    id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE PRIMARY KEY,
    username VARCHAR(40) UNIQUE NOT NULL CHECK (username ~ '^[a-zA-Z0-9._]+$'),
    fullname VARCHAR(50) NOT NULL,
    gender VARCHAR(10) NOT NULL,
    avatar_url TEXT DEFAULT NULL,
    bio TEXT DEFAULT NULL,
    location VARCHAR(2) DEFAULT 'id',
    created_at TIMESTAMP DEFAULT NOW()
);

-- Table Category
CREATE TABLE IF NOT EXISTS public.category (
    id uuid NOT NULL PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL
);

-- Table Recipes
CREATE TABLE IF NOT EXISTS public.recipes (
    id uuid NOT NULL PRIMARY KEY DEFAULT gen_random_uuid(),
    idUser uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    title VARCHAR(50) NOT NULL,
    description TEXT NOT NULL,
    image_url TEXT NOT NULL,
    instructions TEXT NOT NULL,
    cooking_time INT,
    idCategory uuid NOT NULL REFERENCES public.category(id) ON DELETE CASCADE,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

-- Table Ingredients
CREATE TABLE IF NOT EXISTS public.ingredients (
    id uuid NOT NULL PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL
);

-- Table Recipe Ingredients
CREATE TABLE IF NOT EXISTS public.recipe_ingredients (
    id uuid NOT NULL PRIMARY KEY DEFAULT gen_random_uuid(),
    idRecipes uuid NOT NULL REFERENCES public.recipes(id) ON DELETE CASCADE,
    idIngredients uuid NOT NULL REFERENCES public.ingredients(id) ON DELETE CASCADE,
    quantity INT NOT NULL,
    unit VARCHAR(20) NOT NULL
);

-- Table User Saved Recipes
CREATE TABLE IF NOT EXISTS public.user_saved_recipes (
    id uuid NOT NULL PRIMARY KEY DEFAULT gen_random_uuid(),
    idUser uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    idRecipes uuid NOT NULL REFERENCES public.recipes(id) ON DELETE CASCADE,
    created_at TIMESTAMP DEFAULT NOW(),
    UNIQUE(idUser, idRecipes)
);

-- Table User Like Recipes
CREATE TABLE IF NOT EXISTS public.user_like_recipes (
    id uuid NOT NULL PRIMARY KEY DEFAULT gen_random_uuid(),
    idUser uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    idRecipes uuid NOT NULL REFERENCES public.recipes(id) ON DELETE CASCADE,
    created_at TIMESTAMP DEFAULT NOW(),
    UNIQUE(idUser, idRecipes)
);

-- Table User Followers
CREATE TABLE IF NOT EXISTS public.user_followers (
    id uuid NOT NULL PRIMARY KEY DEFAULT gen_random_uuid(),
    idUserFollowing uuid REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
    idUserFollower uuid REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
    created_at TIMESTAMP DEFAULT NOW(),
    UNIQUE(idUserFollower, idUserFollowing),
    CHECK (idUserFollower <> idUserFollowing)
);

-- Aktifkan RLS agar tidak mudah dijebol / akses oleh orang asing
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.category ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.recipes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ingredients ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.recipe_ingredients ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_saved_recipes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_like_recipes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_followers ENABLE ROW LEVEL SECURITY;

-- Rule untuk User bisa membaca data profile
CREATE POLICY "ALLOW READ profiles" ON public.profiles FOR SELECT TO authenticated USING (true);

-- Rule untuk User bisa menambahkan detail profile nya sendiri secara otomatis
CREATE POLICY "ALLOW INSERT profiles" ON public.profiles FOR INSERT TO authenticated WITH CHECK (auth.uid() = id);

-- Rule untuk User bisa mengedit profile nya sendiri dan tidak bisa edit data profile user lain
CREATE POLICY "ALLOW UPDATE profiles" ON public.profiles FOR UPDATE TO authenticated USING (auth.uid() = id);

-- Rule untuk User bisa membaca data ingredients (Tidak bisa edit, tambah dan hapus karena sifatnya data master)
CREATE POLICY "ALLOW READ ingredients" ON public.ingredients FOR SELECT TO authenticated USING (true);

-- Rule untuk User bisa membaca data category (Tidak bisa edit, tambah dan hapus karena sifatnya data master)
CREATE POLICY "ALLOW READ category" ON public.category FOR SELECT TO authenticated USING (true);

-- Rule untuk User bisa membaca data recipes
CREATE POLICY "ALLOW READ recipes" ON public.recipes FOR SELECT TO authenticated USING (true);

-- Rule untuk User bisa menambah data recipes
CREATE POLICY "ALLOW INSERT recipes" ON public.recipes FOR INSERT TO authenticated WITH CHECK (auth.uid() = idUser);

-- Rule untuk User bisa ngedit data recipes yang ditambahkan user tersebut
CREATE POLICY "ALLOW UPDATE recipes" ON public.recipes FOR UPDATE TO authenticated USING (auth.uid() = idUser);

-- Rule untuk User bisa menghapus data recipes yang hanya ditambahkan user tersebut
CREATE POLICY "ALLOW DELETE recipes" ON public.recipes FOR DELETE TO authenticated USING (auth.uid() = idUser);

-- Rule untuk User hanya bisa membaca data ingredients dari sebuah recipe
CREATE POLICY "ALLOW READ recipe_ingredients" ON public.recipe_ingredients FOR SELECT TO authenticated USING (true);

-- Rule untuk User hanya bisa menambahkan ingredients ke resep yang ditambahkan user tersebut
CREATE POLICY "ALLOW INSERT recipe_ingredients" ON public.recipe_ingredients FOR INSERT TO authenticated WITH CHECK (
    EXISTS (
        SELECT 1 FROM public.recipes WHERE recipes.id = recipe_ingredients.idRecipes AND recipes.idUser = auth.uid()
    )
);

-- Rule untuk User hanya bisa mengedit ingredients ke resep yang ditambahkan user tersebut
CREATE POLICY "ALLOW UPDATE recipe_ingredients" ON public.recipe_ingredients FOR UPDATE TO authenticated USING (
    EXISTS (
        SELECT 1 FROM public.recipes WHERE recipes.id = recipe_ingredients.idRecipes AND recipes.idUser = auth.uid()
    )
);

-- Rule untuk User hanya bisa menghapus ingredients ke resep yang ditambahkan user tersebut
CREATE POLICY "ALLOW DELETE recipe_ingredients" ON public.recipe_ingredients FOR DELETE TO authenticated USING (
    EXISTS (
        SELECT 1 FROM public.recipes WHERE recipes.id = recipe_ingredients.idRecipes AND recipes.idUser = auth.uid()
    )
);

-- Rule untuk User bisa membaca recipe dari daftar saved
CREATE POLICY "ALLOW READ user_saved_recipes" ON public.user_saved_recipes FOR SELECT TO authenticated USING (auth.uid() = idUser);

-- RUle untuk User bisa menambahkan recipe ke daftar saved
CREATE POLICY "ALLOW INSERT user_saved_recipes" ON public.user_saved_recipes FOR INSERT TO authenticated WITH CHECK (auth.uid() = idUser);

-- Rule untuk User bisa menghapus recipe dari daftar saved
CREATE POLICY "ALLOW DELETE user_saved_recipes" ON public.user_saved_recipes FOR DELETE TO authenticated USING (auth.uid() = idUser);

-- Rule untuk User bisa membaca recipe dari daftar like
CREATE POLICY "ALLOW READ user_like_recipes" ON public.user_like_recipes FOR SELECT TO authenticated USING (auth.uid() = idUser);

-- Rule untuk User bisa menambahkan recipe ke daftar like
CREATE POLICY "ALLOW INSERT user_like_recipes" ON public.user_like_recipes FOR INSERT TO authenticated WITH CHECK (auth.uid() = idUser);

-- Rule untuk User bisa menghapus recipe dari daftar like
CREATE POLICY "ALLOW DELETE user_like_recipes" ON public.user_like_recipes FOR DELETE TO authenticated USING (auth.uid() = idUser);

-- Rule untuk User bisa membaca data follower
CREATE POLICY "ALLOW READ user_followers" ON public.user_followers FOR SELECT TO authenticated USING (true);

-- Rule untuk User bisa menambahkan data ke data follower
CREATE POLICY "ALLOW INSERT user_followers" ON public.user_followers FOR INSERT TO authenticated WITH CHECK (auth.uid() = idUserFollower);

-- Rule untuk User bisa menghapus data dari daftar follower
CREATE POLICY "ALLOW DELETE user_followers" ON public.user_followers FOR DELETE TO authenticated USING (auth.uid() = idUserFollower);

-- Function untuk Cek Apakah Username yang ingin di daftarkan sudah ada di Database atau belum
CREATE OR REPLACE FUNCTION public.usernameExist(inputusername TEXT)
RETURNS boolean
LANGUAGE SQL
SECURITY DEFINER
SET search_path = public, auth
AS $$
SELECT EXISTS (
    SELECT 1 FROM public.profiles
    WHERE LOWER(username) = LOWER(TRIM(inputUsername))
);
$$;

-- Function untuk Cek Apakah Email yang ingin di daftarkan sudah ada di Database atau belum
CREATE OR REPLACE FUNCTION public.emailExist(inputemail TEXT)
RETURNS boolean
LANGUAGE SQL
SECURITY DEFINER
SET search_path = public, auth
AS $$
SELECT EXISTS (
    SELECT 1 FROM auth.users
    WHERE LOWER(email) = LOWER(TRIM(inputEmail))
);
$$;

-- Function untuk Update data user
CREATE OR REPLACE FUNCTION public.updateDataUser( 
    inputusername VARCHAR(40),
    inputfullname VARCHAR(50),
    inputgender VARCHAR(10),
    inputavatar_url TEXT,
    inputbio TEXT,
    inputlocation VARCHAR(2)
)
RETURNS boolean
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE public.profiles SET 
        username = COALESCE(NULLIF(inputusername, ''), username),
        fullname = COALESCE(NULLIF(TRIM(inputfullname), ''), fullname),
        gender = inputgender,
        avatar_url = inputavatar_url,
        bio = inputbio,
        location = inputlocation
    WHERE id = auth.uid();

    RETURN FOUND;
END;
$$;

-- Function untuk Menghapus data User
CREATE OR REPLACE FUNCTION public.deleteDataUser()
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, auth
AS $$
BEGIN
    DELETE FROM auth.users WHERE id = auth.uid();

    RETURN FOUND;
END;
$$;

-- Rule untuk Hanya user yang sudah login bisa hapus akun
REVOKE EXECUTE ON FUNCTION public.deleteDataUser() FROM anon;
GRANT EXECUTE ON FUNCTION public.deleteDataUser() TO authenticated;

-- Function untuk Memasukkan Recipes ke Daftar Saved
CREATE OR REPLACE FUNCTION public.addSavedRecipes(inputrecipes uuid)
RETURNS boolean
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO public.user_saved_recipes(idUser, idRecipes) VALUES (auth.uid(), inputRecipes) ON CONFLICT(idUser, idRecipes) DO NOTHING;
    RETURN FOUND;
END;
$$;

-- Function untuk Menghapus Saved sebuah Recipes
CREATE OR REPLACE FUNCTION public.removeSavedRecipes(inputrecipes uuid)
RETURNS boolean
LANGUAGE plpgsql
AS $$
BEGIN
    DELETE FROM public.user_saved_recipes WHERE idUser = auth.uid() AND idRecipes = inputrecipes;
    RETURN FOUND;
END;
$$;

-- Function untuk Mendapatkan Total Recipes yang disimpan
CREATE OR REPLACE FUNCTION public.getSavedRecipesCount(inputuser uuid)
RETURNS INT
LANGUAGE SQL
SECURITY DEFINER
SET search_path = public
AS $$ 
SELECT COUNT(*)::INT FROM public.user_saved_recipes WHERE idUser = inputUser
$$;

-- Function untuk Menambahkan Follower sebuah User
CREATE OR REPLACE FUNCTION public.addUserFollower(inputuserfollowing uuid)
RETURNS BOOLEAN
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO public.user_followers (idUserFollower, idUserFollowing) VALUES (auth.uid(), inputuserfollowing) ON CONFLICT(idUserFollower, idUserFollowing) DO NOTHING;
    RETURN FOUND;
END;
$$;

-- Function untuk menghapus Follower sebuah User
CREATE OR REPLACE FUNCTION public.removeUserFollower(inputuserfollowing uuid)
RETURNS BOOLEAN
LANGUAGE plpgsql
AS $$
BEGIN
    DELETE FROM public.user_followers WHERE idUserFollower = auth.uid() AND idUserFollowing = inputuserfollowing;
    RETURN FOUND;
END;
$$;

-- Function untuk mndapatkan Total User yang memfollow
CREATE OR REPLACE FUNCTION public.getFollowersCount(inputuser uuid)
RETURNS INT
LANGUAGE SQL
AS $$
SELECT COUNT(*)::INT FROM public.user_followers WHERE idUserFollowing = inputUser
$$;

-- Function untuk mendapatkan Total User yang di follow
CREATE OR REPLACE FUNCTION public.getFollowingCount(inputuser uuid)
RETURNS INT
LANGUAGE SQL
AS $$
SELECT COUNT(*)::INT FROM public.user_followers WHERE idUserFollower = inputUser
$$;

-- Function untuk menambahkan Recipe
CREATE OR REPLACE FUNCTION public.addRecipe(
    inputtitle TEXT,
    inputdescription TEXT,
    inputimage TEXT,
    inputinstructions TEXT,
    inputcooking_time INT,
    inputingredients jsonb,
    inputcategory uuid
)
RETURNS BOOLEAN
LANGUAGE plpgsql
AS $$
DECLARE
    idRecipe uuid;
BEGIN
    INSERT INTO public.recipes (
        idUser, title, description, image_url, instructions, cooking_time, idCategory
    ) VALUES (
        auth.uid(), inputtitle, inputdescription, inputimage, inputinstructions, inputcooking_time, inputcategory
    ) RETURNING id INTO idRecipe;
    
    INSERT INTO public.recipe_ingredients (
        idRecipes,
        idIngredients,
        quantity,
        unit
    ) SELECT idRecipe,
        (attribute_ingredients->>'idIngredients')::uuid,
        (attribute_ingredients->>'quantity')::INT,
        (attribute_ingredients->>'unit')::TEXT
        FROM jsonb_array_elements(inputingredients) as attribute_ingredients;

    RETURN TRUE;
END;
$$;


-- Function untuk menghapus Recipe
CREATE OR REPLACE FUNCTION public.removeRecipe(inputrecipe uuid)
RETURNS BOOLEAN
LANGUAGE plpgsql
AS $$
BEGIN
    DELETE FROM public.recipes WHERE id = inputrecipe AND idUser = auth.uid();
    RETURN FOUND;
END;
$$;

-- Function untuk update recipe
CREATE OR REPLACE FUNCTION public.updateRecipe(
    inputrecipe uuid,
    inputtitle TEXT,
    inputdescription TEXT,
    inputimage TEXT,
    inputinstructions TEXT,
    inputcooking_time INT,
    inputingredients jsonb,
    inputcategory uuid
)
RETURNS BOOLEAN
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE public.recipes SET
        title = inputtitle,
        description = inputdescription,
        image_url = inputimage,
        instructions = inputinstructions,
        cooking_time = inputcooking_time,
        idCategory = inputcategory,
        updated_at = NOW()
    WHERE id = inputrecipe AND idUser = auth.uid();

    IF NOT FOUND 
        THEN RETURN FALSE;
    END IF;

    DELETE FROM public.recipe_ingredients WHERE idRecipes = inputrecipe;
    
    INSERT INTO public.recipe_ingredients (
        idRecipes,
        idIngredients,
        quantity,
        unit
    ) SELECT inputrecipe,
        (attribute_ingredients->>'idIngredients')::uuid,
        (attribute_ingredients->>'quantity')::INT,
        (attribute_ingredients->>'unit')::TEXT
        FROM jsonb_array_elements(inputingredients) as attribute_ingredients;

    RETURN TRUE;
END;
$$;

-- Funtion untuk mendapatkan total recipes yang dibuat
CREATE OR REPLACE FUNCTION public.getRecipesCount(inputuser uuid)
RETURNS INT
LANGUAGE SQL
AS $$
SELECT COUNT(*)::INT FROM public.recipes WHERE idUser = inputuser;
$$;

-- Function untuk menambahkan recipe ke daftar like
CREATE OR REPLACE FUNCTION public.addLikeRecipes(inputrecipes uuid)
RETURNS boolean
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO public.user_like_recipes(idUser, idRecipes) VALUES (auth.uid(), inputRecipes) ON CONFLICT(idUser, idRecipes) DO NOTHING;
    RETURN FOUND;
END;
$$;

-- Function untuk menghapus recipe dari daftar like
CREATE OR REPLACE FUNCTION public.removeLikeRecipes(inputrecipes uuid)
RETURNS boolean
LANGUAGE plpgsql
AS $$
BEGIN
    DELETE FROM public.user_like_recipes WHERE idUser = auth.uid() AND idRecipes = inputrecipes;
    RETURN FOUND;
END;
$$;

-- Function untuk mkendapatkan total likes dari recipe yang di post oleh user tersebut
CREATE OR REPLACE FUNCTION public.getLikeRecipesCount(inputuser uuid)
RETURNS INT
LANGUAGE SQL
SECURITY DEFINER
SET search_path = public
AS $$ 
SELECT COUNT(*)::INT FROM public.user_like_recipes JOIN public.recipes AS recipes ON recipes.id = public.user_like_recipes.idRecipes WHERE recipes.idUser = inputuser;
$$;

-- Function untuk mendapatkan top 3 recipe dengan likes terbanyak
CREATE OR REPLACE FUNCTION public.getTopLikedRecipes()
RETURNS TABLE (
    id uuid,
    title VARCHAR(50),
    image_url TEXT,
    total_likes INT,
    total_saves INT
)
LANGUAGE SQL
SECURITY DEFINER
SET search_path = public
AS $$
    SELECT recipes.id, recipes.title, recipes.image_url, COUNT(DISTINCT likes.id)::INT AS total_likes, COUNT(DISTINCT saves.id)::INT AS total_saves FROM public.recipes AS recipes
    LEFT JOIN public.user_like_recipes AS likes ON likes.idRecipes = recipes.id 
    LEFT JOIN public.user_saved_recipes AS saves ON saves.idRecipes = recipes.id
    GROUP BY recipes.id, recipes.title, recipes.image_url
    ORDER BY total_likes DESC
    LIMIT 3;
$$;

-- Function untuk mendapatkan top 3 user dengan follower terbanyak
CREATE OR REPLACE FUNCTION public.getTopUserFollowers()
RETURNS TABLE (
    id uuid,
    fullname VARCHAR(50),
    avatar_url TEXT,
    total_followers INT
)
LANGUAGE SQL
SECURITY DEFINER
SET search_path = public
AS $$
    SELECT profiles.id, profiles.fullname, profiles.avatar_url, COUNT(DISTINCT followers.id)::INT AS total_followers FROM public.profiles AS profiles
    LEFT JOIN public.user_followers AS followers ON followers.idUserFollowing = profiles.id
    GROUP BY profiles.id, profiles.fullname, profiles.avatar_url
    ORDER BY total_followers DESC
    LIMIT 3;
$$;

-- Function untuk mendapatkan top 3 rekomendasi recipe berdasarkan ingredient dan category yang sering muncul dari daftar saved
CREATE OR REPLACE FUNCTION public.getRecommendedRecipes()
RETURNS TABLE (
    id uuid,
    title VARCHAR(50),
    image_url TEXT,
    total_likes INT,
    total_saves INT
)
LANGUAGE SQL
SECURITY DEFINER
SET search_path = public
AS $$
    WITH top_category AS (
        SELECT recipe.idCategory
        FROM public.user_saved_recipes user_saved_recipes
        JOIN public.recipes AS recipe ON recipe.id = user_saved_recipes.idRecipes
        WHERE user_saved_recipes.idUser = auth.uid()
        GROUP BY recipe.idCategory
        ORDER BY COUNT(*) DESC
        LIMIT 1
    ),
    top_ingredients AS (
        SELECT recipe_ingredients.idIngredients
        FROM public.user_saved_recipes AS user_saved_recipes
        JOIN public.recipe_ingredients recipe_ingredients ON recipe_ingredients.idRecipes = user_saved_recipes.idRecipes
        WHERE user_saved_recipes.idUser = auth.uid()
        GROUP BY recipe_ingredients.idIngredients
        ORDER BY COUNT(*) DESC
        LIMIT 3
    )
    SELECT 
        recipe.id,
        recipe.title,
        recipe.image_url,
        COUNT(DISTINCT likes.id)::INT AS total_likes,
        COUNT(DISTINCT saves.id)::INT AS total_saves
    FROM public.recipes recipe
    LEFT JOIN public.recipe_ingredients recipe_ingredients ON recipe_ingredients.idRecipes = recipe.id
    LEFT JOIN public.user_like_recipes likes ON likes.idRecipes = recipe.id
    LEFT JOIN public.user_saved_recipes saves ON saves.idRecipes = recipe.id
    WHERE recipe.id NOT IN (
        SELECT usr.idRecipes
        FROM public.user_saved_recipes usr
        WHERE usr.idUser = auth.uid()
    )
    GROUP BY recipe.id, recipe.title, recipe.image_url, recipe.idCategory
    ORDER BY (
        CASE WHEN recipe.idCategory IN (SELECT idCategory FROM top_category) THEN 3 ELSE 0 END
        + COUNT(DISTINCT CASE WHEN recipe_ingredients.idIngredients IN (SELECT idIngredients FROM top_ingredients) THEN recipe_ingredients.idIngredients END)
    ) DESC, total_likes DESC
    LIMIT 3;
$$;