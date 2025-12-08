-- Fix for "invalid input syntax for type integer" error
-- Run this if you already ran the main migration and getting type errors

-- Change deposit_amount column type from DECIMAL to NUMERIC
-- NUMERIC is more compatible with Supabase/PostgREST
ALTER TABLE users 
ALTER COLUMN deposit_amount TYPE NUMERIC USING deposit_amount::NUMERIC;

-- Verify the change
SELECT column_name, data_type 
FROM information_schema.columns 
WHERE table_name = 'users' 
AND column_name = 'deposit_amount';
