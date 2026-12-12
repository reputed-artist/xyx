-- ============================================================
-- SQL Functions: Heart increment/decrement for moments
-- Run this in your Supabase SQL Editor
-- ============================================================

-- Increment heart count
CREATE OR REPLACE FUNCTION increment_heart(moment_id UUID)
RETURNS void AS $$
BEGIN
  UPDATE moments SET heart_count = heart_count + 1 WHERE id = moment_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Decrement heart count
CREATE OR REPLACE FUNCTION decrement_heart(moment_id UUID)
RETURNS void AS $$
BEGIN
  UPDATE moments SET heart_count = GREATEST(heart_count - 1, 0) WHERE id = moment_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;