-- CONFIG QUERY DATABASE PANTRY PICK (JANGAN DI SENTUH / MODIFIKASI)

-- Table Profiles (Email tidak dimasukkan karena sudah ada di table auth.users bawaan Supabase)
CREATE TABLE IF NOT EXISTS public.profiles ( 
    id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE PRIMARY KEY,
    username VARCHAR(40) UNIQUE NOT NULL CHECK (username ~ '^[a-zA-Z0-9._]+$'),
    fullname VARCHAR(50) NOT NULL,
    gender VARCHAR(10) NOT NULL,
    avatar_url TEXT DEFAULT "NULL",
    bio TEXT DEFAULT "No Bio Added",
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
    iduser uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    title VARCHAR(50) NOT NULL,
    description TEXT NOT NULL,
    image_url TEXT NOT NULL,
    instructions TEXT NOT NULL,
    cooking_time INT,
    idcategory uuid NOT NULL REFERENCES public.category(id) ON DELETE CASCADE,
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
    idrecipes uuid NOT NULL REFERENCES public.recipes(id) ON DELETE CASCADE,
    idingredients uuid NOT NULL REFERENCES public.ingredients(id) ON DELETE CASCADE,
    quantity INT NOT NULL,
    unit VARCHAR(20) NOT NULL
);

-- Table User Saved Recipes
CREATE TABLE IF NOT EXISTS public.user_saved_recipes (
    id uuid NOT NULL PRIMARY KEY DEFAULT gen_random_uuid(),
    iduser uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    idrecipes uuid NOT NULL REFERENCES public.recipes(id) ON DELETE CASCADE,
    created_at TIMESTAMP DEFAULT NOW(),
    UNIQUE(iduser, idrecipes)
);

-- Table User Like Recipes
CREATE TABLE IF NOT EXISTS public.user_like_recipes (
    id uuid NOT NULL PRIMARY KEY DEFAULT gen_random_uuid(),
    iduser uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    idrecipes uuid NOT NULL REFERENCES public.recipes(id) ON DELETE CASCADE,
    created_at TIMESTAMP DEFAULT NOW(),
    UNIQUE(iduser, idrecipes)
);

-- Table User Followers
CREATE TABLE IF NOT EXISTS public.user_followers (
    id uuid NOT NULL PRIMARY KEY DEFAULT gen_random_uuid(),
    iduserfollowing uuid REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
    iduserfollower uuid REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
    created_at TIMESTAMP DEFAULT NOW(),
    UNIQUE(iduserfollower, iduserfollowing),
    CHECK (iduserfollower <> iduserfollowing)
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
CREATE POLICY "ALLOW INSERT recipes" ON public.recipes FOR INSERT TO authenticated WITH CHECK (auth.uid() = iduser);

-- Rule untuk User bisa ngedit data recipes yang ditambahkan user tersebut
CREATE POLICY "ALLOW UPDATE recipes" ON public.recipes FOR UPDATE TO authenticated USING (auth.uid() = iduser);

-- Rule untuk User bisa menghapus data recipes yang hanya ditambahkan user tersebut
CREATE POLICY "ALLOW DELETE recipes" ON public.recipes FOR DELETE TO authenticated USING (auth.uid() = iduser);

-- Rule untuk User hanya bisa membaca data ingredients dari sebuah recipe
CREATE POLICY "ALLOW READ recipe_ingredients" ON public.recipe_ingredients FOR SELECT TO authenticated USING (true);

-- Rule untuk User hanya bisa menambahkan ingredients ke resep yang ditambahkan user tersebut
CREATE POLICY "ALLOW INSERT recipe_ingredients" ON public.recipe_ingredients FOR INSERT TO authenticated WITH CHECK (
    EXISTS (
        SELECT 1 FROM public.recipes WHERE recipes.id = recipe_ingredients.idrecipes AND recipes.iduser = auth.uid()
    )
);

-- Rule untuk User hanya bisa mengedit ingredients ke resep yang ditambahkan user tersebut
CREATE POLICY "ALLOW UPDATE recipe_ingredients" ON public.recipe_ingredients FOR UPDATE TO authenticated USING (
    EXISTS (
        SELECT 1 FROM public.recipes WHERE recipes.id = recipe_ingredients.idrecipes AND recipes.iduser = auth.uid()
    )
);

-- Rule untuk User hanya bisa menghapus ingredients ke resep yang ditambahkan user tersebut
CREATE POLICY "ALLOW DELETE recipe_ingredients" ON public.recipe_ingredients FOR DELETE TO authenticated USING (
    EXISTS (
        SELECT 1 FROM public.recipes WHERE recipes.id = recipe_ingredients.idrecipes AND recipes.iduser = auth.uid()
    )
);

-- Rule untuk User bisa membaca recipe dari daftar saved
CREATE POLICY "ALLOW READ user_saved_recipes" ON public.user_saved_recipes FOR SELECT TO authenticated USING (auth.uid() = iduser);

-- Rule untuk User bisa menambahkan recipe ke daftar saved
CREATE POLICY "ALLOW INSERT user_saved_recipes" ON public.user_saved_recipes FOR INSERT TO authenticated WITH CHECK (auth.uid() = iduser);

-- Rule untuk User bisa menghapus recipe dari daftar saved
CREATE POLICY "ALLOW DELETE user_saved_recipes" ON public.user_saved_recipes FOR DELETE TO authenticated USING (auth.uid() = iduser);

-- Rule untuk User bisa membaca recipe dari daftar like
CREATE POLICY "ALLOW READ user_like_recipes" ON public.user_like_recipes FOR SELECT TO authenticated USING (auth.uid() = iduser);

-- Rule untuk User bisa menambahkan recipe ke daftar like
CREATE POLICY "ALLOW INSERT user_like_recipes" ON public.user_like_recipes FOR INSERT TO authenticated WITH CHECK (auth.uid() = iduser);

-- Rule untuk User bisa menghapus recipe dari daftar like
CREATE POLICY "ALLOW DELETE user_like_recipes" ON public.user_like_recipes FOR DELETE TO authenticated USING (auth.uid() = iduser);

-- Rule untuk User bisa membaca data follower
CREATE POLICY "ALLOW READ user_followers" ON public.user_followers FOR SELECT TO authenticated USING (true);

-- Rule untuk User bisa menambahkan data ke data follower
CREATE POLICY "ALLOW INSERT user_followers" ON public.user_followers FOR INSERT TO authenticated WITH CHECK (auth.uid() = iduserfollower);

-- Rule untuk User bisa menghapus data dari daftar follower
CREATE POLICY "ALLOW DELETE user_followers" ON public.user_followers FOR DELETE TO authenticated USING (auth.uid() = iduserfollower);

-- Function untuk Cek Apakah Username yang ingin di daftarkan sudah ada di Database atau belum
CREATE OR REPLACE FUNCTION public.usernameexist(inputusername TEXT)
RETURNS boolean
LANGUAGE SQL
SECURITY DEFINER
SET search_path = public, auth
AS $$
SELECT EXISTS (
    SELECT 1 FROM public.profiles
    WHERE LOWER(username) = LOWER(TRIM(inputusername))
);
$$;

-- Function untuk Cek Apakah Email yang ingin di daftarkan sudah ada di Database atau belum
CREATE OR REPLACE FUNCTION public.emailexist(inputemail TEXT)
RETURNS boolean
LANGUAGE SQL
SECURITY DEFINER
SET search_path = public, auth
AS $$
SELECT EXISTS (
    SELECT 1 FROM auth.users
    WHERE LOWER(email) = LOWER(TRIM(inputemail))
);
$$;

-- Function untuk Update data user
CREATE OR REPLACE FUNCTION public.updatedatauser( 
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
CREATE OR REPLACE FUNCTION public.deletedatauser()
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
REVOKE EXECUTE ON FUNCTION public.deletedatauser() FROM anon;
GRANT EXECUTE ON FUNCTION public.deletedatauser() TO authenticated;

-- Function untuk Memasukkan Recipes ke Daftar Saved
CREATE OR REPLACE FUNCTION public.addsavedrecipes(inputrecipes uuid)
RETURNS boolean
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO public.user_saved_recipes(iduser, idrecipes) VALUES (auth.uid(), inputrecipes) ON CONFLICT(iduser, idrecipes) DO NOTHING;
    RETURN FOUND;
END;
$$;

-- Function untuk Menghapus Saved sebuah Recipes
CREATE OR REPLACE FUNCTION public.removesavedrecipes(inputrecipes uuid)
RETURNS boolean
LANGUAGE plpgsql
AS $$
BEGIN
    DELETE FROM public.user_saved_recipes WHERE iduser = auth.uid() AND idrecipes = inputrecipes;
    RETURN FOUND;
END;
$$;

-- Function untuk Mendapatkan Total Recipes yang disimpan
CREATE OR REPLACE FUNCTION public.getsavedrecipesCount(inputuser uuid)
RETURNS INT
LANGUAGE SQL
SECURITY DEFINER
SET search_path = public
AS $$ 
SELECT COUNT(*)::INT FROM public.user_saved_recipes WHERE iduser = inputuser
$$;

-- Rule untuk hanya User yang sudah login bisa melihat Daftar Saved Recipes
REVOKE EXECUTE ON FUNCTION public.getsavedrecipescount(uuid) FROM anon;
GRANT EXECUTE ON FUNCTION public.getsavedrecipescount(uuid) TO authenticated;

-- Function untuk Menambahkan Follower sebuah User
CREATE OR REPLACE FUNCTION public.adduserfollower(inputuserfollowing uuid)
RETURNS BOOLEAN
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO public.user_followers (iduserfollower, iduserfollowing) VALUES (auth.uid(), inputuserfollowing) ON CONFLICT(iduserfollower, iduserfollowing) DO NOTHING;
    RETURN FOUND;
END;
$$;

-- Function untuk menghapus Follower sebuah User
CREATE OR REPLACE FUNCTION public.removeuserfollower(inputuserfollowing uuid)
RETURNS BOOLEAN
LANGUAGE plpgsql
AS $$
BEGIN
    DELETE FROM public.user_followers WHERE iduserfollower = auth.uid() AND iduserfollowing = inputuserfollowing;
    RETURN FOUND;
END;
$$;

-- Function untuk mendapatkan Total User yang memfollow
CREATE OR REPLACE FUNCTION public.getfollowerscount(inputuser uuid)
RETURNS INT
LANGUAGE SQL
AS $$
SELECT COUNT(*)::INT FROM public.user_followers WHERE iduserfollowing = inputuser
$$;

-- Function untuk mendapatkan Total User yang di follow
CREATE OR REPLACE FUNCTION public.getfollowingcount(inputuser uuid)
RETURNS INT
LANGUAGE SQL
AS $$
SELECT COUNT(*)::INT FROM public.user_followers WHERE iduserfollower = inputuser
$$;

-- Function untuk menambahkan Recipe
CREATE OR REPLACE FUNCTION public.addrecipe(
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
    idrecipe uuid;
BEGIN
    INSERT INTO public.recipes (
        iduser, title, description, image_url, instructions, cooking_time, idcategory
    ) VALUES (
        auth.uid(), inputtitle, inputdescription, inputimage, inputinstructions, inputcooking_time, inputcategory
    ) RETURNING id INTO idrecipe;
    
    INSERT INTO public.recipe_ingredients (
        idrecipes,
        idingredients,
        quantity,
        unit
    ) SELECT idrecipe,
        (attribute_ingredients->>'idingredients')::uuid,
        (attribute_ingredients->>'quantity')::INT,
        (attribute_ingredients->>'unit')::TEXT
        FROM jsonb_array_elements(inputingredients) as attribute_ingredients;

    RETURN TRUE;
END;
$$;


-- Function untuk menghapus Recipe
CREATE OR REPLACE FUNCTION public.removerecipe(inputrecipe uuid)
RETURNS BOOLEAN
LANGUAGE plpgsql
AS $$
BEGIN
    DELETE FROM public.recipes WHERE id = inputrecipe AND iduser = auth.uid();
    RETURN FOUND;
END;
$$;

-- Function untuk update recipe
CREATE OR REPLACE FUNCTION public.updaterecipe(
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
        idcategory = inputcategory,
        updated_at = NOW()
    WHERE id = inputrecipe AND iduser = auth.uid();

    IF NOT FOUND 
        THEN RETURN FALSE;
    END IF;

    DELETE FROM public.recipe_ingredients WHERE idrecipes = inputrecipe;
    
    INSERT INTO public.recipe_ingredients (
        idrecipes,
        idingredients,
        quantity,
        unit
    ) SELECT inputrecipe,
        (attribute_ingredients->>'idingredients')::uuid,
        (attribute_ingredients->>'quantity')::INT,
        (attribute_ingredients->>'unit')::TEXT
        FROM jsonb_array_elements(inputingredients) as attribute_ingredients;

    RETURN TRUE;
END;
$$;

-- Function untuk mendapatkan total recipes yang dibuat
CREATE OR REPLACE FUNCTION public.getrecipescount(inputuser uuid)
RETURNS INT
LANGUAGE SQL
AS $$
SELECT COUNT(*)::INT FROM public.recipes WHERE iduser = inputuser;
$$;

-- Function untuk menambahkan recipe ke daftar like
CREATE OR REPLACE FUNCTION public.addlikerecipes(inputrecipes uuid)
RETURNS boolean
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO public.user_like_recipes(iduser, idrecipes) VALUES (auth.uid(), inputrecipes) ON CONFLICT(iduser, idrecipes) DO NOTHING;
    RETURN FOUND;
END;
$$;

-- Function untuk menghapus recipe dari daftar like
CREATE OR REPLACE FUNCTION public.removelikerecipes(inputrecipes uuid)
RETURNS boolean
LANGUAGE plpgsql
AS $$
BEGIN
    DELETE FROM public.user_like_recipes WHERE iduser = auth.uid() AND idrecipes = inputrecipes;
    RETURN FOUND;
END;
$$;

-- Function untuk mendapatkan total likes dari recipe yang di post oleh user tersebut
CREATE OR REPLACE FUNCTION public.getlikerecipescount(inputuser uuid)
RETURNS INT
LANGUAGE SQL
SECURITY DEFINER
SET search_path = public
AS $$ 
SELECT COUNT(*)::INT FROM public.user_like_recipes JOIN public.recipes AS recipes ON recipes.id = public.user_like_recipes.idrecipes WHERE recipes.iduser = inputuser;
$$;

-- Rule untuk hanya User yang sudah login bisa melihat Daftar Like Recipes
REVOKE EXECUTE ON FUNCTION public.getlikerecipescount(uuid) FROM anon;
GRANT EXECUTE ON FUNCTION public.getlikerecipescount(uuid) TO authenticated;

-- Function untuk mendapatkan top 3 recipe dengan likes terbanyak
CREATE OR REPLACE FUNCTION public.gettoplikedrecipes()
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
    LEFT JOIN public.user_like_recipes AS likes ON likes.idrecipes = recipes.id 
    LEFT JOIN public.user_saved_recipes AS saves ON saves.idrecipes = recipes.id
    GROUP BY recipes.id, recipes.title, recipes.image_url
    ORDER BY total_likes DESC
    LIMIT 3;
$$;

REVOKE EXECUTE ON FUNCTION public.gettoplikedrecipes() FROM anon;
GRANT EXECUTE ON FUNCTION public.gettoplikedrecipes() TO authenticated;

-- Function untuk mendapatkan top 3 user dengan follower terbanyak
CREATE OR REPLACE FUNCTION public.gettopuserfollowers()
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
    LEFT JOIN public.user_followers AS followers ON followers.iduserfollowing = profiles.id
    GROUP BY profiles.id, profiles.fullname, profiles.avatar_url
    ORDER BY total_followers DESC
    LIMIT 3;
$$;

-- Rule untuk hanya User yang sudah login bisa melihat Top 3 User dengan Follower terbanyak
REVOKE EXECUTE ON FUNCTION public.gettopuserfollowers() FROM anon;
GRANT EXECUTE ON FUNCTION public.gettopuserfollowers() TO authenticated;

-- Function untuk mendapatkan top 3 rekomendasi recipe berdasarkan ingredient dan category yang sering muncul dari daftar saved
CREATE OR REPLACE FUNCTION public.getrecommendedrecipes()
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
        SELECT recipe.idcategory
        FROM public.user_saved_recipes user_saved_recipes
        JOIN public.recipes AS recipe ON recipe.id = user_saved_recipes.idrecipes
        WHERE user_saved_recipes.iduser = auth.uid()
        GROUP BY recipe.idcategory
        ORDER BY COUNT(*) DESC
        LIMIT 1
    ),
    top_ingredients AS (
        SELECT recipe_ingredients.idingredients
        FROM public.user_saved_recipes AS user_saved_recipes
        JOIN public.recipe_ingredients recipe_ingredients ON recipe_ingredients.idrecipes = user_saved_recipes.idrecipes
        WHERE user_saved_recipes.iduser = auth.uid()
        GROUP BY recipe_ingredients.idingredients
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
    LEFT JOIN public.recipe_ingredients recipe_ingredients ON recipe_ingredients.idrecipes = recipe.id
    LEFT JOIN public.user_like_recipes likes ON likes.idrecipes = recipe.id
    LEFT JOIN public.user_saved_recipes saves ON saves.idrecipes = recipe.id
    WHERE recipe.id NOT IN (
        SELECT usr.idrecipes
        FROM public.user_saved_recipes usr
        WHERE usr.iduser = auth.uid()
    )
    GROUP BY recipe.id, recipe.title, recipe.image_url, recipe.idcategory
    ORDER BY (
        CASE WHEN recipe.idcategory IN (SELECT idcategory FROM top_category) THEN 3 ELSE 0 END
        + COUNT(DISTINCT CASE WHEN recipe_ingredients.idingredients IN (SELECT idingredients FROM top_ingredients) THEN recipe_ingredients.idingredients END)
    ) DESC, total_likes DESC
    LIMIT 3;
$$;

-- Rule untuk hanya User yang sudah login bisa melihat Recommended Recipes
REVOKE EXECUTE ON FUNCTION public.getrecommendedrecipes() FROM anon;
GRANT EXECUTE ON FUNCTION public.getrecommendedrecipes() TO authenticated;

-- Function untuk cari ingredients berdasarkan input user
CREATE OR REPLACE FUNCTION public.searchingredients(query TEXT)
RETURNS TABLE(name TEXT)
LANGUAGE sql
SECURITY INVOKER
AS $$
    SELECT ingredients.name
    FROM public.ingredients AS ingredients
    WHERE ingredients.name ILIKE '%' || TRIM(query) || '%'
    ORDER BY ingredients.name
    LIMIT 10;
$$;

-- Function untuk cari Recipes berdasarkan input user
CREATE OR REPLACE FUNCTION public.searchrecipes(
    name TEXT DEFAULT '',
    ingredients_list TEXT[] DEFAULT '{}',
    match_all BOOLEAN DEFAULT TRUE
)
RETURNS TABLE (
    id uuid,
    title VARCHAR(50),
    description TEXT,
    image_url TEXT,
    cooking_time INT
)
LANGUAGE sql
SECURITY INVOKER
AS $$
    SELECT recipes.id, recipes.title, recipes.description, recipes.image_url, recipes.cooking_time FROM public.recipes AS recipes
    WHERE (
        COALESCE(TRIM(name), '') = ''
        OR recipes.title ILIKE '%' || TRIM(name) || '%'
    )
    AND (
        COALESCE(ARRAY_LENGTH(ingredients_list, 1), 0) = 0
        OR (
            CASE
                WHEN match_all THEN (
                    SELECT COUNT(DISTINCT LOWER(ingredients.name)) FROM public.recipe_ingredients AS recipe_ingredients
                    JOIN public.ingredients AS ingredients
                    ON ingredients.id = recipe_ingredients.idingredients
                    WHERE recipe_ingredients.idrecipes = recipes.id AND LOWER(ingredients.name) = ANY (
                        SELECT LOWER(TRIM(ingredient_name))
                        FROM UNNEST(ingredients_list) AS ingredient_name
                    )
                ) = (
                    SELECT COUNT(DISTINCT LOWER(TRIM(ingredient_name)))
                    FROM UNNEST(ingredients_list) AS ingredient_name
                    WHERE TRIM(ingredient_name) <> ''
                )
            ELSE
                EXISTS (
                    SELECT 1 FROM public.recipe_ingredients AS recipe_ingredients
                    JOIN public.ingredients AS ingredients
                    ON ingredients.id = recipe_ingredients.idingredients
                    WHERE recipe_ingredients.idrecipes = recipes.id
                    AND LOWER(ingredients.name) = ANY(
                        SELECT LOWER(TRIM(ingredient_name))
                        FROM UNNEST(ingredients_list) AS ingredient_name
                    )
                )
            END
        )
        )
    ORDER BY recipes.created_at DESC;
$$;

-- Function untuk mendapatkan data Category
CREATE OR REPLACE FUNCTION public.getdatacategorys()
RETURNS TABLE (
    id uuid,
    name TEXT
)
LANGUAGE sql
SECURITY INVOKER
AS $$
    SELECT category.id, category.name
    FROM public.category AS category
    ORDER BY category.name ASC;
$$;

-- Function untuk mendapatkan data Ingredients
CREATE OR REPLACE FUNCTION public.getdataingredients()
RETURNS TABLE (
    id uuid,
    name TEXT
)
LANGUAGE sql
SECURITY INVOKER
AS $$
    SELECT ingredients.id, ingredients.name
    FROM public.ingredients AS ingredients
    ORDER BY ingredients.name ASC;
$$;

-- Function untuk cek apakah user memfollow akun atau tidak
CREATE OR REPLACE FUNCTION public.checkuserfollowstatus(inputuser uuid)
RETURNS BOOLEAN
LANGUAGE SQL
AS $$
    SELECT EXISTS (
        SELECT 1
        FROM public.user_followers
        WHERE iduserfollower = auth.uid()
        AND iduserfollowing = inputuser
    );
$$;

-- Function untuk mendapatkan detail recipe
CREATE OR REPLACE FUNCTION public.getdetailrecipe(inputrecipe uuid)
RETURNS TABLE (
    id uuid,
    title VARCHAR(50),
    description TEXT,
    image_url TEXT,
    cooking_time INT,
    category TEXT,
    instructions TEXT,
    ingredients jsonb,
    like_count INT,
    save_count INT,
    is_liked BOOLEAN,
    is_saved BOOLEAN,
    author_id uuid,
    author_name TEXT,
    author_image TEXT,
    author_follower_count INT,
    is_following BOOLEAN,
    is_own_recipe BOOLEAN
)
LANGUAGE sql
STABLE
AS $$
    SELECT
        recipe.id,
        recipe.title,
        recipe.description,
        recipe.image_url,
        recipe.cooking_time,
        category.name AS category,
        recipe.instructions,
        COALESCE(
            (
                SELECT jsonb_agg(
                    jsonb_build_object(
                        'id', ingredient.id,
                        'name', ingredient.name,
                        'quantity', recipe_ingredients.quantity,
                        'unit', recipe_ingredients.unit
                    )
                )
                FROM public.recipe_ingredients recipe_ingredients
                JOIN public.ingredients ingredient ON ingredient.id = recipe_ingredients.idingredients
                WHERE recipe_ingredients.idrecipes = recipe.id
            ),
            '[]'::jsonb
        ) AS ingredients,
        (
            SELECT COUNT(*)::INT
            FROM public.user_like_recipes user_like_recipes
            WHERE user_like_recipes.idrecipes = recipe.id
        ) AS like_count,
        (
            SELECT COUNT(*)::INT
            FROM public.user_saved_recipes user_saved_recipes
            WHERE user_saved_recipes.idrecipes = recipe.id
        ) AS save_count,
        EXISTS (
            SELECT 1
            FROM public.user_like_recipes user_like_recipes
            WHERE user_like_recipes.idrecipes = recipe.id
            AND user_like_recipes.iduser = auth.uid()
        ) AS is_liked,
        EXISTS (
            SELECT 1
            FROM public.user_saved_recipes user_saved_recipes
            WHERE user_saved_recipes.idrecipes = recipe.id
            AND user_saved_recipes.iduser = auth.uid()
        ) AS is_saved,
        recipe.iduser AS author_id,
        profile.fullname AS author_name,
        profile.avatar_url AS author_image,
        (
            SELECT COUNT(*)::INT
            FROM public.user_followers user_followers
            WHERE user_followers.iduserfollowing = recipe.iduser
        ) AS author_follower_count,
        public.checkuserfollowstatus(recipe.iduser) AS is_following,
        COALESCE(recipe.iduser = auth.uid(), FALSE) AS is_own_recipe
    FROM public.recipes recipe
    JOIN public.category category ON category.id = recipe.idcategory
    LEFT JOIN public.profiles profile ON profile.id = recipe.iduser
    WHERE recipe.id = inputrecipe;
$$;

-- Function untuk mendapatkan recipe yang di save oleh user
CREATE OR REPLACE FUNCTION public.getsavedrecipes()
RETURNS jsonb
LANGUAGE sql
SECURITY DEFINER
AS $$
    SELECT COALESCE(
        jsonb_agg(
            jsonb_build_object(
                'id', recipe.id,
                'title', recipe.title,
                'image_url', recipe.image_url,
                'cooking_time', recipe.cooking_time,
                'category', category.name,
                'is_saved', true,
                'ingredients', (
                    SELECT COALESCE(jsonb_agg(ingredient.name), '[]'::jsonb) FROM (
                        SELECT ingredient.name
                        FROM public.recipe_ingredients recipe_ingredients
                        JOIN public.ingredients ingredient ON ingredient.id = recipe_ingredients.idingredients
                        WHERE recipe_ingredients.idrecipes = recipe.id
                        LIMIT 3
                    ) ingredient
                )
            )
            ORDER BY user_saved_recipes.created_at DESC
        ),
        '[]'::jsonb
    )
    FROM public.user_saved_recipes user_saved_recipes
    JOIN public.recipes recipe ON recipe.id = user_saved_recipes.idrecipes
    LEFT JOIN public.category category ON category.id = recipe.idcategory
    WHERE user_saved_recipes.iduser = auth.uid();
$$;

-- Function untuk mendapatkan detail user
CREATE OR REPLACE FUNCTION public.getdetailuser(inputuser uuid)
RETURNS json
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    current_user_id uuid := auth.uid();
    result json;
BEGIN
    SELECT json_build_object(
        'user_id', profile.id,
        'username', profile.username,
        'full_name', profile.fullname,
        'avatar_url', profile.avatar_url,
        'gender', profile.gender,
        'bio', profile.bio,
        'followers_count', 
        (
            SELECT COUNT(*) FROM public.user_followers user_follower WHERE user_follower.iduserfollowing = profile.id
        ),
        'following_count', (
            SELECT COUNT(*)
            FROM public.user_followers user_follower
            WHERE user_follower.iduserfollower = profile.id
        ),
        'is_following', EXISTS (
            SELECT 1
            FROM public.user_followers user_follower
            WHERE user_follower.iduserfollower = current_user_id
            AND user_follower.iduserfollowing = profile.id
        ),
        'is_own_profile', (current_user_id = profile.id),
        'recipes', COALESCE((
            SELECT json_agg(
                json_build_object(
                    'id', recipe.id,
                    'title', recipe.title,
                    'image_url', recipe.image_url,
                    'cooking_time', recipe.cooking_time,
                    'category', category.name,
                    'ingredients', COALESCE((
                        SELECT json_agg(ingredient.name) FROM (
                            SELECT ingredient.name
                            FROM public.recipe_ingredients recipe_ingredient
                            JOIN public.ingredients ingredient ON ingredient.id = recipe_ingredient.idingredients
                            WHERE recipe_ingredient.idrecipes = recipe.id
                            LIMIT 3
                        ) ingredient
                    ), '[]'::json)
                )
                ORDER BY recipe.created_at DESC
            ) FROM public.recipes recipe
            LEFT JOIN public.category category ON category.id = recipe.idcategory
            WHERE recipe.iduser = profile.id
        ), '[]'::json)
    )
    INTO result
    FROM public.profiles profile
    WHERE profile.id = inputuser;

    RETURN result;
END;
$$;

-- Data Category
INSERT INTO public.category (name) VALUES ('Breakfast'), ('Snack'), ('Dessert'), ('Beverage'), ('Soup'), ('Salad'), ('Pasta & Noodles'), ('Rice & Bowls'), ('Seafood'), ('Baking'), ('Vegetarian'), ('Fast & Easy'), ('Indonesian'), ('Asian'), ('Western');

-- Data Ingredients
INSERT INTO public.ingredients (name) VALUES ('Chicken'), ('Chicken Breast'), ('Chicken Thigh'), ('Chicken Wings'), ('Ground Chicken'), ('Chicken Liver'), ('Chicken Gizzard'), ('Beef'), ('Ground Beef'), ('Beef Ribs'), ('Beef Brisket'), ('Beef Tripe'), ('Beef Tendon'), ('Smoked Beef'), ('Corned Beef'), ('Lamb'), ('Goat Meat'), ('Pork'), ('Pork Belly'), ('Bacon'), ('Ham'), ('Sausage'), ('Meatball'), ('Duck'), ('Turkey'), ('Egg'), ('Quail Egg'), ('Salted Egg'), ('Century Egg'), ('Tofu'), ('Silken Tofu'), ('Tempeh'), ('Fish'), ('Salmon'), ('Tuna'), ('Mackerel'), ('Dory'), ('Sardines'), ('Catfish'), ('Snapper'), ('Tilapia'), ('Milkfish'), ('Grouper'), ('Shrimp'), ('Squid'), ('Cuttlefish'), ('Octopus'), ('Crab'), ('Mussels'), ('Clams'), ('Scallops'), ('Oysters'), ('Anchovies'), ('Fish Cake'), ('White Rice'), ('Brown Rice'), ('Jasmine Rice'), ('Basmati Rice'), ('Glutinous Rice'), ('Noodle'), ('Egg Noodle'), ('Instant Noodle'), ('Glass Noodle'), ('Rice Noodle'), ('Udon'), ('Ramen Noodle'), ('Soba Noodle'), ('Pasta'), ('Spaghetti'), ('Macaroni'), ('Penne'), ('Fettuccine'), ('Fusilli'), ('Lasagna Sheet'), ('Bread'), ('Baguette'), ('Puff Pastry'), ('Spring Roll Wrapper'), ('Dumpling Wrapper'), ('Tortilla'), ('Potato'), ('Sweet Potato'), ('Cassava'), ('Oats'), ('Quinoa'), ('All-Purpose Flour'), ('Bread Flour'), ('Cake Flour'), ('Cornstarch'), ('Tapioca Flour'), ('Rice Flour'), ('Glutinous Rice Flour'), ('Breadcrumbs'), ('Yeast'), ('Garlic'), ('Onion'), ('Red Onion'), ('Shallot'), ('Scallion'), ('Leek'), ('Chili'), ('Red Chili'), ('Bird Eye Chili'), ('Green Chili'), ('Jalapeno'), ('Bell Pepper'), ('Tomato'), ('Cherry Tomato'), ('Carrot'), ('Cabbage'), ('Red Cabbage'), ('Napa Cabbage'), ('Bok Choy'), ('Choy Sum'), ('Spinach'), ('Water Spinach'), ('Kale'), ('Arugula'), ('Broccoli'), ('Cauliflower'), ('Brussels Sprouts'), ('Cucumber'), ('Lettuce'), ('Romaine Lettuce'), ('Eggplant'), ('Green Beans'), ('Long Beans'), ('Bean Sprouts'), ('Corn'), ('Baby Corn'), ('Peas'), ('Snow Peas'), ('Sugar Snap Peas'), ('Pumpkin'), ('Butternut Squash'), ('Zucchini'), ('Celery'), ('Asparagus'), ('Beetroot'), ('Radish'), ('Turnip'), ('Chayote'), ('Bitter Melon'), ('Petai'), ('Jengkol'), ('Taro'), ('Yam'), ('Mushroom'), ('Shiitake Mushroom'), ('Oyster Mushroom'), ('Enoki Mushroom'), ('Wood Ear Mushroom'), ('Portobello Mushroom'), ('Bamboo Shoots'), ('Edamame'), ('Red Beans'), ('Black Beans'), ('White Beans'), ('Mung Beans'), ('Chickpeas'), ('Lentils'), ('Soybeans'), ('Peanuts'), ('Cashews'), ('Almonds'), ('Walnuts'), ('Pecans'), ('Pistachios'), ('Hazelnuts'), ('Macadamia'), ('Pine Nuts'), ('Sesame Seeds'), ('Salt'), ('Sugar'), ('Brown Sugar'), ('Palm Sugar'), ('Powdered Sugar'), ('Black Pepper'), ('White Pepper'), ('Chicken Bouillon'), ('Beef Bouillon'), ('Mushroom Bouillon'), ('Chili Powder'), ('Paprika'), ('Smoked Paprika'), ('Cayenne Pepper'), ('Coriander'), ('Cumin'), ('Turmeric'), ('Ginger'), ('Galangal'), ('Aromatic Ginger'), ('Lemongrass'), ('Bay Leaf'), ('Kaffir Lime Leaf'), ('Pandan Leaf'), ('Basil'), ('Thai Basil'), ('Parsley'), ('Cilantro'), ('Mint Leaves'), ('Chives'), ('Dill'), ('Oregano'), ('Thyme'), ('Rosemary'), ('Sage'), ('Cinnamon'), ('Nutmeg'), ('Cloves'), ('Star Anise'), ('Fennel Seeds'), ('Saffron'), ('Sumac'), ('Curry Powder'), ('Garam Masala'), ('Five-Spice Powder'), ('Candlenut'), ('Tamarind'), ('Water'), ('Cooking Oil'), ('Olive Oil'), ('Extra Virgin Olive Oil'), ('Sesame Oil'), ('Peanut Oil'), ('Canola Oil'), ('Coconut Oil'), ('Avocado Oil'), ('Butter'), ('Unsalted Butter'), ('Margarine'), ('Ghee'), ('Sweet Soy Sauce'), ('Soy Sauce'), ('Dark Soy Sauce'), ('Fish Sauce'), ('Oyster Sauce'), ('Worcestershire Sauce'), ('Hoisin Sauce'), ('Teriyaki Sauce'), ('Barbecue Sauce'), ('Chili Sauce'), ('Sweet Chili Sauce'), ('Sriracha'), ('Tomato Sauce'), ('Tomato Paste'), ('Mayonnaise'), ('Mustard'), ('Dijon Mustard'), ('Vinegar'), ('Rice Vinegar'), ('Apple Cider Vinegar'), ('Balsamic Vinegar'), ('Mirin'), ('Gochujang'), ('Gochugaru'), ('Miso Paste'), ('Shrimp Paste'), ('Tahini'), ('Pesto'), ('Peanut Butter'), ('Milk'), ('Condensed Milk'), ('Evaporated Milk'), ('Oat Milk'), ('Almond Milk'), ('Soy Milk'), ('Coconut Milk'), ('Heavy Cream'), ('Whipping Cream'), ('Sour Cream'), ('Yogurt'), ('Greek Yogurt'), ('Cheese'), ('Cheddar Cheese'), ('Mozzarella Cheese'), ('Parmesan Cheese'), ('Cream Cheese'), ('Feta Cheese'), ('Ricotta'), ('Lime'), ('Lemon'), ('Orange'), ('Banana'), ('Apple'), ('Pear'), ('Peach'), ('Grape'), ('Strawberry'), ('Blueberry'), ('Raspberry'), ('Blackberry'), ('Cranberries'), ('Mango'), ('Avocado'), ('Pineapple'), ('Watermelon'), ('Melon'), ('Kiwi'), ('Lychee'), ('Passion Fruit'), ('Dragon Fruit'), ('Papaya'), ('Jackfruit'), ('Dates'), ('Raisins'), ('Honey'), ('Maple Syrup'), ('Agave Syrup'), ('Chocolate'), ('Dark Chocolate'), ('White Chocolate'), ('Cocoa Powder'), ('Vanilla Extract'), ('Baking Powder'), ('Baking Soda'), ('Gelatin'), ('Agar-Agar'), ('Coconut Flakes'), ('Chia Seeds'), ('Flax Seeds'), ('Sunflower Seeds'), ('Pumpkin Seeds'), ('Coffee'), ('Espresso'), ('Tea'), ('Matcha Powder'), ('Ice Cubes');