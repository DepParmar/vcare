-- ============================================================================
-- FIX ADMIN ACCESS - ADD MISSING USER COLUMNS
-- ============================================================================
-- This script adds the missing columns to the users table
-- Run this in Supabase SQL Editor to fix admin user management
-- ============================================================================

-- Add full_name column if it doesn't exist
DO $$ 
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name='users' AND column_name='full_name') THEN
        ALTER TABLE users ADD COLUMN full_name TEXT DEFAULT '';
        RAISE NOTICE 'Added full_name column to users table';
    ELSE
        RAISE NOTICE 'full_name column already exists';
    END IF;
END $$;

-- Add phone column if it doesn't exist
DO $$ 
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name='users' AND column_name='phone') THEN
        ALTER TABLE users ADD COLUMN phone TEXT DEFAULT '';
        RAISE NOTICE 'Added phone column to users table';
    ELSE
        RAISE NOTICE 'phone column already exists';
    END IF;
END $$;

-- Update existing users to have default values if empty
UPDATE users 
SET full_name = COALESCE(NULLIF(full_name, ''), split_part(email, '@', 1))
WHERE full_name = '' OR full_name IS NULL;

UPDATE users 
SET phone = COALESCE(NULLIF(phone, ''), 'Not provided')
WHERE phone = '' OR phone IS NULL;

-- Verify the changes
SELECT 
    column_name, 
    data_type, 
    is_nullable,
    column_default
FROM information_schema.columns 
WHERE table_name = 'users'
ORDER BY ordinal_position;

-- Show current users
SELECT 
    id,
    email,
    full_name,
    phone,
    role,
    created_at
FROM users
ORDER BY created_at DESC;

-- ============================================================================
-- SUCCESS!
-- ============================================================================
-- ✅ full_name column added
-- ✅ phone column added
-- ✅ Existing users updated with default values
-- ✅ Admin user management should now work!
--
-- Next steps:
-- 1. Go back to your Flutter app
-- 2. Try accessing admin user management again
-- 3. It should work now! ✅
-- ============================================================================
