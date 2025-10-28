-- ============================================================================
-- VCARE TOY RENTAL - COMPLETE DATABASE SCHEMA
-- ============================================================================
-- This SQL script sets up the complete database schema for the VCare toy rental app
-- 
-- FEATURES:
-- ✅ User authentication with role-based access (admin/user)
-- ✅ Toy inventory management with categories and age ranges
-- ✅ Rental order system with pickup dates and notifications
-- ✅ Wishlist functionality for users
-- ✅ Row Level Security (RLS) policies for data protection
-- ✅ Indexes for optimal query performance
-- ✅ Auto-updating timestamps on record changes
--
-- TABLES:
-- - users: User accounts with roles and authentication
-- - toys: Toy inventory with details, pricing, and stock
-- - rental_orders: Rental bookings with status tracking
-- - wishlists: User wishlist items
--
-- USAGE:
-- 1. Open Supabase Dashboard → SQL Editor
-- 2. Copy and paste this entire script
-- 3. Click "Run" to execute
-- 4. Verify all tables and policies are created
--
-- Last Updated: October 18, 2025
-- Database Version: 1.2 (with persistent login support)
-- ============================================================================

-- CORRECTED DATABASE SCHEMA FOR SUPABASE
-- Run this in your Supabase SQL Editor

-- Users Table (with snake_case columns)
-- Note: full_name and phone are required for the app to function properly
CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY REFERENCES auth.users(id),
    email TEXT NOT NULL,
    full_name TEXT NOT NULL DEFAULT '',
    phone TEXT NOT NULL DEFAULT '',
    role TEXT NOT NULL DEFAULT 'user',
    accepted_disclaimer BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Toys Table (with snake_case columns)
CREATE TABLE IF NOT EXISTS toys (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name TEXT NOT NULL,
    description TEXT NOT NULL,
    price INTEGER NOT NULL,
    image_url TEXT,
    stock INTEGER NOT NULL DEFAULT 0,
    category TEXT DEFAULT 'General',
    age_min INTEGER DEFAULT 0,
    age_max INTEGER DEFAULT 12,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Rental Orders Table (with snake_case columns)
CREATE TABLE IF NOT EXISTS rental_orders (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id),
    child_name TEXT NOT NULL,
    phone TEXT NOT NULL,
    toy_ids TEXT[] NOT NULL,
    status TEXT NOT NULL DEFAULT 'pending',
    pickup_date TIMESTAMP WITH TIME ZONE,
    notify_when_available BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Wishlists Table (for wishlist functionality)
CREATE TABLE IF NOT EXISTS wishlists (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id),
    toy_id UUID NOT NULL REFERENCES toys(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(user_id, toy_id)
);

-- Set up Row Level Security (RLS)
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE toys ENABLE ROW LEVEL SECURITY;
ALTER TABLE rental_orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE wishlists ENABLE ROW LEVEL SECURITY;

-- DROP existing policies if they exist
DROP POLICY IF EXISTS "Users can view their own data" ON users;
DROP POLICY IF EXISTS "Users can insert their own data" ON users;
DROP POLICY IF EXISTS "Users can update their own data" ON users;
DROP POLICY IF EXISTS "Admins can view all users" ON users;
DROP POLICY IF EXISTS "Admins can update all users" ON users;
DROP POLICY IF EXISTS "Admins can delete users" ON users;
DROP POLICY IF EXISTS "Anyone can view toys" ON toys;
DROP POLICY IF EXISTS "Only admins can insert toys" ON toys;
DROP POLICY IF EXISTS "Only admins can update toys" ON toys;
DROP POLICY IF EXISTS "Only admins can delete toys" ON toys;
DROP POLICY IF EXISTS "Users can view their own orders" ON rental_orders;
DROP POLICY IF EXISTS "Admins can view all orders" ON rental_orders;
DROP POLICY IF EXISTS "Users can insert their own orders" ON rental_orders;
DROP POLICY IF EXISTS "Only admins can update orders" ON rental_orders;
DROP POLICY IF EXISTS "Only admins can delete orders" ON rental_orders;
DROP POLICY IF EXISTS "Users can view their own wishlist" ON wishlists;
DROP POLICY IF EXISTS "Users can insert their own wishlist items" ON wishlists;
DROP POLICY IF EXISTS "Users can delete their own wishlist items" ON wishlists;

-- Policies for users table
CREATE POLICY "Users can view their own data"
  ON users FOR SELECT
  USING (auth.uid() = id);

CREATE POLICY "Admins can view all users"
  ON users FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM users
      WHERE id = auth.uid() AND role = 'admin'
    )
  );

CREATE POLICY "Users can insert their own data"
  ON users FOR INSERT
  WITH CHECK (auth.uid() = id);

CREATE POLICY "Users can update their own data"
  ON users FOR UPDATE
  USING (auth.uid() = id);

CREATE POLICY "Admins can update all users"
  ON users FOR UPDATE
  USING (
    EXISTS (
      SELECT 1 FROM users
      WHERE id = auth.uid() AND role = 'admin'
    )
  );

CREATE POLICY "Admins can delete users"
  ON users FOR DELETE
  USING (
    EXISTS (
      SELECT 1 FROM users
      WHERE id = auth.uid() AND role = 'admin'
    )
  );

-- Policies for toys table (public read, admin write)
CREATE POLICY "Anyone can view toys"
  ON toys FOR SELECT
  USING (true);

CREATE POLICY "Only admins can insert toys"
  ON toys FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM users
      WHERE id = auth.uid() AND role = 'admin'
    )
  );

CREATE POLICY "Only admins can update toys"
  ON toys FOR UPDATE
  USING (
    EXISTS (
      SELECT 1 FROM users
      WHERE id = auth.uid() AND role = 'admin'
    )
  );

CREATE POLICY "Only admins can delete toys"
  ON toys FOR DELETE
  USING (
    EXISTS (
      SELECT 1 FROM users
      WHERE id = auth.uid() AND role = 'admin'
    )
  );

-- Policies for rental_orders table
CREATE POLICY "Users can view their own orders"
  ON rental_orders FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Admins can view all orders"
  ON rental_orders FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM users
      WHERE id = auth.uid() AND role = 'admin'
    )
  );

CREATE POLICY "Users can insert their own orders"
  ON rental_orders FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Only admins can update orders"
  ON rental_orders FOR UPDATE
  USING (
    EXISTS (
      SELECT 1 FROM users
      WHERE id = auth.uid() AND role = 'admin'
    )
  );

CREATE POLICY "Only admins can delete orders"
  ON rental_orders FOR DELETE
  USING (
    EXISTS (
      SELECT 1 FROM users
      WHERE id = auth.uid() AND role = 'admin'
    )
  );

-- Policies for wishlists table
CREATE POLICY "Users can view their own wishlist"
  ON wishlists FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own wishlist items"
  ON wishlists FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete their own wishlist items"
  ON wishlists FOR DELETE
  USING (auth.uid() = user_id);

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_users_role ON users(role);
CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);
CREATE INDEX IF NOT EXISTS idx_toys_category ON toys(category);
CREATE INDEX IF NOT EXISTS idx_toys_stock ON toys(stock);
CREATE INDEX IF NOT EXISTS idx_rental_orders_user_id ON rental_orders(user_id);
CREATE INDEX IF NOT EXISTS idx_rental_orders_status ON rental_orders(status);
CREATE INDEX IF NOT EXISTS idx_rental_orders_created_at ON rental_orders(created_at);
CREATE INDEX IF NOT EXISTS idx_wishlists_user_id ON wishlists(user_id);
CREATE INDEX IF NOT EXISTS idx_wishlists_toy_id ON wishlists(toy_id);

-- Create a function to automatically update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create triggers to automatically update updated_at
DROP TRIGGER IF EXISTS update_users_updated_at ON users;
CREATE TRIGGER update_users_updated_at
    BEFORE UPDATE ON users
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_toys_updated_at ON toys;
CREATE TRIGGER update_toys_updated_at
    BEFORE UPDATE ON toys
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_rental_orders_updated_at ON rental_orders;
CREATE TRIGGER update_rental_orders_updated_at
    BEFORE UPDATE ON rental_orders
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- Insert sample toys data
INSERT INTO toys (name, description, price, stock, category, age_min, age_max, image_url) VALUES
('LEGO City Police Station', 'Build and play with this amazing police station set. Includes police cars, helicopters, and mini-figures.', 199, 5, 'Building Blocks', 5, 12, 'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=400'),
('Remote Control Car', 'Fast racing car with remote control. Perfect for outdoor play and racing competitions.', 149, 8, 'RC Vehicles', 6, 14, 'https://images.unsplash.com/photo-1464207687429-7505649dae38?w=400'),
('Dollhouse Mansion', 'Beautiful three-story dollhouse with furniture and accessories. Hours of imaginative play.', 249, 3, 'Dolls & Accessories', 3, 10, 'https://images.unsplash.com/photo-1558618047-3c8c76ca7d13?w=400'),
('Art & Craft Set', 'Complete art set with crayons, markers, paint, and paper. Perfect for creative kids.', 89, 10, 'Arts & Crafts', 4, 12, 'https://images.unsplash.com/photo-1513475382585-d06e58bcb0e0?w=400'),
('Puzzle Adventure', '1000-piece jigsaw puzzle featuring beautiful landscapes. Great for family time.', 59, 15, 'Puzzles & Games', 8, 16, 'https://images.unsplash.com/photo-1606092195730-5d7b9af1efc5?w=400'),
('Robot Builder Kit', 'Build your own robot with this educational STEM kit. Includes motors, sensors, and programming guide.', 299, 4, 'STEM & Learning', 10, 16, 'https://images.unsplash.com/photo-1485827404703-89b55fcc595e?w=400')
ON CONFLICT DO NOTHING;

-- ============================================================================
-- VERIFICATION QUERIES
-- ============================================================================
-- Run these queries after setup to verify everything is working correctly

-- Check if all tables exist
-- SELECT table_name FROM information_schema.tables 
-- WHERE table_schema = 'public' 
-- ORDER BY table_name;

-- Check if sample toys were inserted
-- SELECT COUNT(*) as toy_count FROM toys;

-- View all RLS policies
-- SELECT schemaname, tablename, policyname, permissive, roles, cmd, qual
-- FROM pg_policies
-- WHERE schemaname = 'public'
-- ORDER BY tablename, policyname;

-- Check indexes
-- SELECT tablename, indexname FROM pg_indexes 
-- WHERE schemaname = 'public' 
-- ORDER BY tablename;

-- ============================================================================
-- ADMIN USER SETUP
-- ============================================================================
-- After running this script:
-- 1. Sign up a user through your app
-- 2. Go to Supabase Dashboard → Authentication → Users
-- 3. Click on the user you want to make admin
-- 4. Go to the Users table in Table Editor
-- 5. Update the 'role' field from 'user' to 'admin'
--
-- Or run this SQL (replace the email):
-- UPDATE users SET role = 'admin' WHERE email = 'your-admin@example.com';

-- ============================================================================
-- TROUBLESHOOTING
-- ============================================================================
-- If you get permission errors:
-- 1. Check RLS is enabled: SELECT tablename FROM pg_tables WHERE schemaname = 'public' AND rowsecurity = true;
-- 2. Check your user's role: SELECT role FROM users WHERE id = auth.uid();
-- 3. Verify policies exist: SELECT * FROM pg_policies WHERE schemaname = 'public';
--
-- If triggers aren't working:
-- 1. Check triggers exist: SELECT * FROM information_schema.triggers WHERE trigger_schema = 'public';
-- 2. Manually test: UPDATE toys SET name = name WHERE id = 'some-id'; (updated_at should change)
--
-- If you need to reset:
-- DROP TABLE IF EXISTS wishlists CASCADE;
-- DROP TABLE IF EXISTS rental_orders CASCADE;
-- DROP TABLE IF EXISTS toys CASCADE;
-- DROP TABLE IF EXISTS users CASCADE;
-- DROP FUNCTION IF EXISTS update_updated_at_column CASCADE;
-- (Then re-run this entire script)

-- ============================================================================
-- NOTES
-- ============================================================================
-- ⚠️ Column Names: All database columns use snake_case (e.g., image_url, age_min)
--    The Dart models automatically map these to camelCase (e.g., imageUrl, ageMin)
--
-- 🔒 Security: Row Level Security (RLS) is enabled on all tables
--    - Users can only see their own orders and wishlist
--    - Admins can see and manage everything
--    - Anyone can view toys (public catalog)
--
-- 🔄 Timestamps: created_at and updated_at are managed automatically
--    - created_at set on INSERT
--    - updated_at updated on every UPDATE via triggers
--
-- 📦 Sample Data: 6 sample toys are inserted automatically
--    You can add more toys through the admin panel in the app
--
-- 🎯 Rental System: 
--    - Max 7 days rental period
--    - Pickup time between 10 AM - 5 PM
--    - Status tracking: pending, confirmed, completed, cancelled
--
-- ✅ Setup Complete! Your database is ready for the VCare app.
