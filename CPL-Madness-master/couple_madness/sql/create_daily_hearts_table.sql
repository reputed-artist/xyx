-- ============================================================
-- SQL Migration: Create daily_hearts table
-- Tracks daily heart taps per user (resets each day)
-- Run this in your Supabase SQL Editor
-- ============================================================

-- 1. Create the daily_hearts table
CREATE TABLE IF NOT EXISTS daily_hearts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  heart_date DATE NOT NULL DEFAULT CURRENT_DATE,
  count INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(user_id, heart_date)
);

-- 2. Enable Row Level Security
ALTER TABLE daily_hearts ENABLE ROW LEVEL SECURITY;

-- 3. RLS Policies
-- Users can read their own daily hearts
CREATE POLICY "Users can view own daily hearts"
  ON daily_hearts FOR SELECT
  USING (auth.uid() = user_id);

-- Users can insert their own daily hearts
CREATE POLICY "Users can insert own daily hearts"
  ON daily_hearts FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- Users can update their own daily hearts
CREATE POLICY "Users can update own daily hearts"
  ON daily_hearts FOR UPDATE
  USING (auth.uid() = user_id);

-- 4. Auto-update updated_at column
CREATE TRIGGER set_updated_at_daily_hearts
  BEFORE UPDATE ON daily_hearts
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();