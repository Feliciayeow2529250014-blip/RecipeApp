-- CONFIG QUERY DATABASE PANTY PICK (JANGAN DI SENTUH / MODIFIKASI!!!)

-- Table Profiles dalam Schema Public (Email tidak dimasukkan karena sudah ada di table auth.users bawaan Supabase)
CREATE TABLE public.profiles ( 
    id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE PRIMARY KEY,
    username TEXT UNIQUE NOT NULL,
    fullname TEXT NOT NULL,
    avatar_url TEXT DEFAULT NULL,
    bio TEXT DEFAULT NULL,
    location TEXT DEFAULT 'id',
    created_at TIMESTAMP DEFAULT NOW()
);

-- Mengaktifkan RLS agar tidak mudah dijebol / akses oleh orang asing
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

-- Membuat Rule untuk User bisa membaca data profile nya sendiri dan tidak bisa baca data profile user lain
CREATE POLICY "ALLOW READ profiles" ON public.profiles TO authenticated USING (auth.uid() = id);

-- Membuat Rule untuk User bisa menambahkan detail profile nya sendiri secara otomatis
CREATE POLICY "ALLOW INSERT profiles" ON public.profiles TO authenticated WITH CHECK (auth.uid() = id);

-- Membuat Rule untuk User bisa mengedit profile nya sendiri dan tidak bisa edit data profile user lain
CREATE POLICY "ALLOW UPDATE profiles" ON public.profiles FOR UPDATE TO authenticated USING (auth.uid() = id);

-- Membuat Function untuk Cek Apakah Username yang ingin di daftarkan sudah ada di Database atau belum
CREATE OR REPLACE FUNCTION public.usernameExist(inputUsername TEXT)
RETURNS boolean
LANGUAGE sql
SECURITY DEFINER
AS $$
SELECT EXISTS (
    SELECT 1 FROM public.profiles
    WHERE LOWER(username) = LOWER(TRIM(inputUsername))
);
$$;

-- Membuat Function untuk Cek Apakah Email yang ingin di daftarkan sudah ada di Database atau belum
CREATE OR REPLACE FUNCTION public.emailExist(inputEmail TEXT)
RETURNS boolean
LANGUAGE sql
SECURITY DEFINER
AS $$
SELECT EXISTS (
    SELECT 1 FROM auth.users
    WHERE LOWER(email) = LOWER(TRIM(inputEmail))
);
$$;