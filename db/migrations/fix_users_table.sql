-- Fix users table to allow phone-based user creation
-- Run this in Supabase SQL Editor if you encounter "fail to create user" errors
-- 
-- CRITICAL: This removes the foreign key constraint so users can be created
-- without existing in auth.users (for phone-only authentication)

-- STEP 1: Remove the foreign key constraint
-- This is the MOST IMPORTANT step to fix the "fail to create user" error
ALTER TABLE users 
  DROP CONSTRAINT IF EXISTS users_id_fkey;

-- STEP 2: Update RLS policies to allow user creation
-- Update RLS policies for users table
DROP POLICY IF EXISTS "Users can insert their own profile" ON users;
DROP POLICY IF EXISTS "Anyone can insert users" ON users;

-- Allow anyone to create a user profile (for phone auth without password)
CREATE POLICY "Allow user creation"
  ON users
  FOR INSERT
  WITH CHECK (true);

-- Users can view their own profile
DROP POLICY IF EXISTS "Users can view own profile" ON users;
CREATE POLICY "Users can view own profile"
  ON users
  FOR SELECT
  USING (true); -- Allow reading any user for now (can restrict later)

-- Users can update their own profile
DROP POLICY IF EXISTS "Users can update own profile" ON users;
CREATE POLICY "Users can update own profile"
  ON users
  FOR UPDATE
  USING (id = auth.uid())
  WITH CHECK (id = auth.uid());

-- Admins can do everything
DROP POLICY IF EXISTS "Admins have full access to users" ON users;
CREATE POLICY "Admins have full access to users"
  ON users
  FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM users 
      WHERE id = auth.uid() 
      AND role = 'admin'
    )
  );

-- STEP 3: Verify the constraint was removed
-- Run this to check - should return 0 rows
SELECT conname, contype 
FROM pg_constraint 
WHERE conrelid = 'users'::regclass 
AND conname = 'users_id_fkey';

-- SUCCESS! You should now be able to create users via phone authentication
-- The error "fail to create user" should be resolved.
