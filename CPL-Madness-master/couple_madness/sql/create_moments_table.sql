-- ============================================================
-- SQL Migration: Create moments table
-- Run this in your Supabase SQL Editor
-- ============================================================

-- 1. Create the moments table
CREATE TABLE IF NOT EXISTS moments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  partner_id UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  text TEXT DEFAULT '',
  image_url TEXT,
  video_url TEXT,
  file_name TEXT,
  heart_count INTEGER DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2. Enable Row Level Security
ALTER TABLE moments ENABLE ROW LEVEL SECURITY;

-- 3. RLS Policies
-- Users can view their own moments and their partner's moments
CREATE POLICY "Users can view own and partner moments"
  ON moments FOR SELECT
  USING (
    auth.uid() = user_id
    OR
    auth.uid() = partner_id
  );

-- Users can insert their own moments
CREATE POLICY "Users can insert own moments"
  ON moments FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- Users can update their own moments
CREATE POLICY "Users can update own moments"
  ON moments FOR UPDATE
  USING (auth.uid() = user_id);

-- Users can delete their own moments
CREATE POLICY "Users can delete own moments"
  ON moments FOR DELETE
  USING (auth.uid() = user_id);

-- 4. Create storage bucket for moments
INSERT INTO storage.buckets (id, name, public)
VALUES ('moments', 'moments', true)
ON CONFLICT (id) DO NOTHING;

-- Allow authenticated users to upload to moments bucket
CREATE POLICY "Authenticated users can upload moments"
  ON storage.objects FOR INSERT
  WITH CHECK (
    bucket_id = 'moments'
    AND auth.role() = 'authenticated'
  );

-- Allow public to view moments
CREATE POLICY "Public can view moments"
  ON storage.objects FOR SELECT
  USING (bucket_id = 'moments');