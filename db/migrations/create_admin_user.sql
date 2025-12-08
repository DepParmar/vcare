-- Create an admin user for V Care app
-- Run this in your Supabase SQL editor after setting up the database

-- First, you need to create an auth user in Supabase dashboard:
-- 1. Go to Authentication > Users
-- 2. Click "Invite user" or "Create user"
-- 3. Use email: admin@vcare.com
-- 4. Use password: VCareAdmin@123
-- 5. Copy the user ID from the created auth user

-- Then run this SQL with the actual user ID:
INSERT INTO users (id, email, role, accepted_disclaimer, created_at, updated_at)
VALUES (
  'YOUR_AUTH_USER_ID_HERE', -- Replace with actual user ID from auth.users table
  'admin@vcare.com',
  'admin',
  true,
  NOW(),
  NOW()
) ON CONFLICT (id) DO UPDATE SET
  role = 'admin',
  accepted_disclaimer = true,
  updated_at = NOW();

-- Alternative: If you know the auth user ID, you can also do:
-- UPDATE users SET role = 'admin' WHERE email = 'admin@vcare.com';

-- To check if the admin user exists:
-- SELECT * FROM users WHERE role = 'admin';

-- To check auth users:
-- SELECT * FROM auth.users WHERE email = 'admin@vcare.com';