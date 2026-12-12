-- ============================================================
-- SQL Migration: Create user_profiles table
-- Run this in your Supabase SQL Editor
-- ============================================================

-- 1. Create the user_profiles table
CREATE TABLE IF NOT EXISTS user_profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  username TEXT UNIQUE NOT NULL,
  display_name TEXT NOT NULL,
  gender TEXT NOT NULL CHECK (gender IN ('male', 'female')),
  password TEXT NOT NULL, -- stored as bcrypt hash; Supabase Auth handles this, kept for reference
  profile_url TEXT DEFAULT '',
  background_picture_url TEXT DEFAULT '',
  status_line TEXT DEFAULT '💕 Living our love story',
  bio TEXT DEFAULT '',
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2. Enable Row Level Security
ALTER TABLE user_profiles ENABLE ROW LEVEL SECURITY;

-- 3. RLS Policies

-- Users can read their own profile
CREATE POLICY "Users can view own profile"
  ON user_profiles FOR SELECT
  USING (auth.uid() = id);

-- Users can insert their own profile on signup
CREATE POLICY "Users can insert own profile"
  ON user_profiles FOR INSERT
  WITH CHECK (auth.uid() = id);

-- Users can update their own profile
CREATE POLICY "Users can update own profile"
  ON user_profiles FOR UPDATE
  USING (auth.uid() = id);

-- Partners can read each other's profiles (optional, for connection feature)
CREATE POLICY "Partner can view profile"
  ON user_profiles FOR SELECT
  USING (
    auth.uid() IN (
      SELECT user_id FROM partner_connections WHERE partner_id = id
      UNION
      SELECT partner_id FROM partner_connections WHERE user_id = id
    )
  );

-- 4. Auto-update updated_at column
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER set_updated_at
  BEFORE UPDATE ON user_profiles
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();