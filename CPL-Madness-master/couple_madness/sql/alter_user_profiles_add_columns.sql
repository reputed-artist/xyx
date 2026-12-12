-- ============================================================
-- SQL Migration: Add missing columns to existing user_profiles table
-- Run this in your Supabase SQL Editor if table already exists
-- ============================================================

-- Add missing columns (IF NOT EXISTS prevents errors if already added)
ALTER TABLE user_profiles ADD COLUMN IF NOT EXISTS gender TEXT CHECK (gender IN ('male', 'female', 'non-binary', 'prefer-not-to-say'));
ALTER TABLE user_profiles ADD COLUMN IF NOT EXISTS background_picture_url TEXT DEFAULT '';
ALTER TABLE user_profiles ADD COLUMN IF NOT EXISTS username TEXT UNIQUE;
ALTER TABLE user_profiles ADD COLUMN IF NOT EXISTS status_line TEXT DEFAULT '💕 Living our love story';
ALTER TABLE user_profiles ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ DEFAULT NOW();

-- Set NOT NULL on columns that can't be null after adding them
-- (only if they were just added and are currently null)
UPDATE user_profiles SET gender = 'prefer-not-to-say' WHERE gender IS NULL;
UPDATE user_profiles SET username = 'user_' || id WHERE username IS NULL;

-- Now set NOT NULL constraints
ALTER TABLE user_profiles ALTER COLUMN gender SET NOT NULL;
ALTER TABLE user_profiles ALTER COLUMN username SET NOT NULL;

-- Enable Row Level Security if not already enabled
ALTER TABLE user_profiles ENABLE ROW LEVEL SECURITY;

-- Drop existing policies if any (to avoid duplicates)
DROP POLICY IF EXISTS "Users can view own profile" ON user_profiles;
DROP POLICY IF EXISTS "Users can insert own profile" ON user_profiles;
DROP POLICY IF EXISTS "Users can update own profile" ON user_profiles;
DROP POLICY IF EXISTS "Partner can view profile" ON user_profiles;

-- Recreate policies
CREATE POLICY "Users can view own profile"
  ON user_profiles FOR SELECT
  USING (auth.uid() = id);

CREATE POLICY "Users can insert own profile"
  ON user_profiles FOR INSERT
  WITH CHECK (auth.uid() = id);

CREATE POLICY "Users can update own profile"
  ON user_profiles FOR UPDATE
  USING (auth.uid() = id);

CREATE POLICY "Partner can view profile"
  ON user_profiles FOR SELECT
  USING (
    auth.uid() IN (
      SELECT user_id FROM partner_connections WHERE partner_id = id
      UNION
      SELECT partner_id FROM partner_connections WHERE user_id = id
    )
  );

-- Auto-update updated_at column (safe to run even if function/trigger exists)
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS set_updated_at ON user_profiles;
CREATE TRIGGER set_updated_at
  BEFORE UPDATE ON user_profiles
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();