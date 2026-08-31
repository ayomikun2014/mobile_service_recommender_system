-- =======================================================
-- ArtisanLink Supabase Database Schema (SQL Edition)
-- Execute this entire script in your Supabase SQL Editor
-- =======================================================

-- 1. Enable UUID Extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 2. Profiles Table (Linked to auth.users)
CREATE TABLE IF NOT EXISTS public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email TEXT NOT NULL,
  full_name TEXT,
  phone TEXT,
  photo_url TEXT,
  role TEXT NOT NULL DEFAULT 'client',
  fcm_token TEXT,
  is_email_verified BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 3. Artisans Table
CREATE TABLE IF NOT EXISTS public.artisans (
  user_id UUID PRIMARY KEY REFERENCES public.profiles(id) ON DELETE CASCADE,
  business_name TEXT,
  description TEXT,
  phone TEXT,
  address TEXT,
  categories TEXT[] DEFAULT '{}',
  services JSONB DEFAULT '[]'::jsonb,
  base_price NUMERIC DEFAULT 0,
  experience_years INT DEFAULT 0,
  average_rating NUMERIC DEFAULT 0,
  total_reviews INT DEFAULT 0,
  is_available BOOLEAN DEFAULT TRUE,
  is_approved BOOLEAN DEFAULT TRUE,
  status TEXT DEFAULT 'approved',
  latitude NUMERIC DEFAULT 0,
  longitude NUMERIC DEFAULT 0,
  portfolio_urls TEXT[] DEFAULT '{}',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 4. Categories Table
CREATE TABLE IF NOT EXISTS public.categories (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  description TEXT,
  icon_name TEXT,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 5. Bookings Table
CREATE TABLE IF NOT EXISTS public.bookings (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  client_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  artisan_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  category_id TEXT,
  service_name TEXT,
  description TEXT,
  status TEXT NOT NULL DEFAULT 'pending',
  address TEXT,
  latitude NUMERIC DEFAULT 0,
  longitude NUMERIC DEFAULT 0,
  price NUMERIC DEFAULT 0,
  scheduled_date TIMESTAMPTZ NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 6. Chat Threads Table
CREATE TABLE IF NOT EXISTS public.chat_threads (
  id TEXT PRIMARY KEY,
  participant_ids TEXT[] NOT NULL,
  last_message TEXT,
  last_message_at TIMESTAMPTZ DEFAULT NOW(),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 7. Messages Table
CREATE TABLE IF NOT EXISTS public.messages (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  chat_id TEXT NOT NULL REFERENCES public.chat_threads(id) ON DELETE CASCADE,
  sender_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  text TEXT,
  image_url TEXT,
  type TEXT DEFAULT 'text',
  is_read BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 8. Notifications Table
CREATE TABLE IF NOT EXISTS public.notifications (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  body TEXT NOT NULL,
  type TEXT DEFAULT 'booking',
  data JSONB DEFAULT '{}'::jsonb,
  is_read BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 9. Favorites Table
CREATE TABLE IF NOT EXISTS public.favorites (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  client_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  artisan_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  artisan_name TEXT,
  artisan_logo TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  CONSTRAINT unique_client_artisan UNIQUE(client_id, artisan_id)
);

-- 10. Reviews Table
CREATE TABLE IF NOT EXISTS public.reviews (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  booking_id UUID NOT NULL,
  client_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  artisan_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  rating NUMERIC NOT NULL,
  comment TEXT,
  photos TEXT[] DEFAULT '{}',
  client_name TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 11. Complaints Table
CREATE TABLE IF NOT EXISTS public.complaints (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  reporter_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  reporter_name TEXT,
  against_user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE,
  subject TEXT NOT NULL,
  description TEXT NOT NULL,
  status TEXT DEFAULT 'open',
  created_at TIMESTAMPTZ DEFAULT NOW(),
  resolved_at TIMESTAMPTZ
);

-- 12. Announcements Table
CREATE TABLE IF NOT EXISTS public.announcements (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title TEXT NOT NULL,
  body TEXT NOT NULL,
  admin_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  audience TEXT DEFAULT 'all',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- =======================================================
-- AUTOMATIC PROFILE CREATION TRIGGER ON SIGNUP
-- =======================================================
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, email, full_name, role)
  VALUES (
    new.id,
    new.email,
    COALESCE(new.raw_user_meta_data->>'full_name', new.raw_user_meta_data->>'displayName', split_part(new.email, '@', 1)),
    COALESCE(new.raw_user_meta_data->>'role', 'client')
  )
  ON CONFLICT (id) DO NOTHING;
  RETURN new;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE PROCEDURE public.handle_new_user();

-- =======================================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- =======================================================
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.artisans ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.bookings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.chat_threads ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.favorites ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.complaints ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.announcements ENABLE ROW LEVEL SECURITY;

-- Allow read access to all authenticated users for basic queries
CREATE POLICY "Public Profiles Read" ON public.profiles FOR SELECT USING (true);
CREATE POLICY "Profiles Update Self" ON public.profiles FOR UPDATE USING (auth.uid() = id);

CREATE POLICY "Public Artisans Read" ON public.artisans FOR SELECT USING (true);
CREATE POLICY "Artisans Insert Self" ON public.artisans FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Artisans Update Self" ON public.artisans FOR UPDATE USING (auth.uid() = user_id);

CREATE POLICY "Categories Read All" ON public.categories FOR SELECT USING (true);
CREATE POLICY "Categories Modify Admin" ON public.categories FOR ALL USING (true);

CREATE POLICY "Bookings Access" ON public.bookings FOR ALL USING (true);
CREATE POLICY "ChatThreads Access" ON public.chat_threads FOR ALL USING (true);
CREATE POLICY "Messages Access" ON public.messages FOR ALL USING (true);
CREATE POLICY "Notifications Access" ON public.notifications FOR ALL USING (true);
CREATE POLICY "Favorites Access" ON public.favorites FOR ALL USING (true);
CREATE POLICY "Reviews Access" ON public.reviews FOR ALL USING (true);
CREATE POLICY "Complaints Access" ON public.complaints FOR ALL USING (true);
CREATE POLICY "Announcements Access" ON public.announcements FOR ALL USING (true);

-- =======================================================
-- STORAGE BUCKETS SETUP
-- Run in Supabase SQL Editor to initialize public storage
-- =======================================================
INSERT INTO storage.buckets (id, name, public) VALUES ('profiles', 'profiles', true) ON CONFLICT (id) DO NOTHING;
INSERT INTO storage.buckets (id, name, public) VALUES ('business', 'business', true) ON CONFLICT (id) DO NOTHING;
INSERT INTO storage.buckets (id, name, public) VALUES ('chats', 'chats', true) ON CONFLICT (id) DO NOTHING;
INSERT INTO storage.buckets (id, name, public) VALUES ('bookings', 'bookings', true) ON CONFLICT (id) DO NOTHING;

CREATE POLICY "Storage Profiles Select" ON storage.objects FOR SELECT USING (bucket_id IN ('profiles', 'business', 'chats', 'bookings'));
CREATE POLICY "Storage Profiles Insert" ON storage.objects FOR INSERT WITH CHECK (bucket_id IN ('profiles', 'business', 'chats', 'bookings'));
CREATE POLICY "Storage Profiles Delete" ON storage.objects FOR DELETE USING (bucket_id IN ('profiles', 'business', 'chats', 'bookings'));
