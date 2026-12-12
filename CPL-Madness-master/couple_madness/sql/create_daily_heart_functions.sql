-- ============================================================
-- SQL Functions: Daily heart increment
-- Run this in your Supabase SQL Editor (AFTER the daily_hearts table)
-- ============================================================

-- Increment daily heart count (inserts row if not exists for today, increments otherwise)
CREATE OR REPLACE FUNCTION increment_daily_heart()
RETURNS INTEGER AS $$
DECLARE
  current_count INTEGER;
BEGIN
  INSERT INTO daily_hearts (user_id, heart_date, count)
  VALUES (auth.uid(), CURRENT_DATE, 1)
  ON CONFLICT (user_id, heart_date)
  DO UPDATE SET count = daily_hearts.count + 1
  RETURNING count INTO current_count;
  
  RETURN current_count;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Get today's heart count for the current user
CREATE OR REPLACE FUNCTION get_today_heart_count()
RETURNS INTEGER AS $$
DECLARE
  current_count INTEGER;
BEGIN
  SELECT count INTO current_count
  FROM daily_hearts
  WHERE user_id = auth.uid() AND heart_date = CURRENT_DATE;
  
  RETURN COALESCE(current_count, 0);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;