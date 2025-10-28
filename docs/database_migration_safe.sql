-- ============================================================================
-- VCARE TOY RENTAL - SAFE MIGRATION SCRIPT
-- ============================================================================
-- This script safely updates existing database or creates new one
-- It preserves all existing data and adds missing columns/tables
--
-- SAFE TO RUN MULTIPLE TIMES - Won't lose data!
--
-- Last Updated: October 18, 2025
-- ============================================================================

-- ============================================================================
-- STEP 1: CREATE OR UPDATE USERS TABLE
-- ============================================================================

-- Create users table if it doesn't exist
CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY,
    email TEXT NOT NULL,
    full_name TEXT DEFAULT '',
    phone TEXT DEFAULT '',
    role TEXT NOT NULL DEFAULT 'user',
    accepted_disclaimer BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Add missing columns if they don't exist
DO $$ 
BEGIN
    -- Add email column if missing
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name='users' AND column_name='email') THEN
        ALTER TABLE users ADD COLUMN email TEXT NOT NULL DEFAULT '';
    END IF;
    
    -- Add full_name column if missing
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name='users' AND column_name='full_name') THEN
        ALTER TABLE users ADD COLUMN full_name TEXT DEFAULT '';
    END IF;
    
    -- Add phone column if missing
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name='users' AND column_name='phone') THEN
        ALTER TABLE users ADD COLUMN phone TEXT DEFAULT '';
    END IF;
    
    -- Add role column if missing
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name='users' AND column_name='role') THEN
        ALTER TABLE users ADD COLUMN role TEXT NOT NULL DEFAULT 'user';
    END IF;
    
    -- Add accepted_disclaimer column if missing
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name='users' AND column_name='accepted_disclaimer') THEN
        ALTER TABLE users ADD COLUMN accepted_disclaimer BOOLEAN NOT NULL DEFAULT false;
    END IF;
    
    -- Add created_at column if missing
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name='users' AND column_name='created_at') THEN
        ALTER TABLE users ADD COLUMN created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW();
    END IF;
    
    -- Add updated_at column if missing
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name='users' AND column_name='updated_at') THEN
        ALTER TABLE users ADD COLUMN updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW();
    END IF;
END $$;

-- Update existing users to have default values for full_name and phone
UPDATE users 
SET full_name = COALESCE(NULLIF(full_name, ''), split_part(email, '@', 1))
WHERE full_name = '' OR full_name IS NULL;

UPDATE users 
SET phone = COALESCE(NULLIF(phone, ''), 'Not provided')
WHERE phone = '' OR phone IS NULL;

-- Add foreign key constraint to auth.users if not exists
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.table_constraints 
        WHERE constraint_name = 'users_id_fkey' AND table_name = 'users'
    ) THEN
        ALTER TABLE users ADD CONSTRAINT users_id_fkey 
        FOREIGN KEY (id) REFERENCES auth.users(id) ON DELETE CASCADE;
    END IF;
END $$;

-- ============================================================================
-- STEP 2: CREATE OR UPDATE TOYS TABLE
-- ============================================================================

-- Create toys table if it doesn't exist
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

-- Add missing columns if they don't exist
DO $$ 
BEGIN
    -- Add image_url column if missing (or imageurl)
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name='toys' AND column_name='image_url') THEN
        -- Check if old column exists
        IF EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name='toys' AND column_name='imageurl') THEN
            ALTER TABLE toys RENAME COLUMN imageurl TO image_url;
        ELSE
            ALTER TABLE toys ADD COLUMN image_url TEXT;
        END IF;
    END IF;
    
    -- Add category column if missing
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name='toys' AND column_name='category') THEN
        ALTER TABLE toys ADD COLUMN category TEXT DEFAULT 'General';
    END IF;
    
    -- Add age_min column if missing (or agemin)
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name='toys' AND column_name='age_min') THEN
        IF EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name='toys' AND column_name='agemin') THEN
            ALTER TABLE toys RENAME COLUMN agemin TO age_min;
        ELSE
            ALTER TABLE toys ADD COLUMN age_min INTEGER DEFAULT 0;
        END IF;
    END IF;
    
    -- Add age_max column if missing (or agemax)
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name='toys' AND column_name='age_max') THEN
        IF EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name='toys' AND column_name='agemax') THEN
            ALTER TABLE toys RENAME COLUMN agemax TO age_max;
        ELSE
            ALTER TABLE toys ADD COLUMN age_max INTEGER DEFAULT 12;
        END IF;
    END IF;
    
    -- Add created_at column if missing
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name='toys' AND column_name='created_at') THEN
        ALTER TABLE toys ADD COLUMN created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW();
    END IF;
    
    -- Add updated_at column if missing
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name='toys' AND column_name='updated_at') THEN
        ALTER TABLE toys ADD COLUMN updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW();
    END IF;
END $$;

-- ============================================================================
-- STEP 3: CREATE OR UPDATE RENTAL_ORDERS TABLE
-- ============================================================================

-- Create rental_orders table if it doesn't exist
CREATE TABLE IF NOT EXISTS rental_orders (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL,
    child_name TEXT NOT NULL,
    phone TEXT NOT NULL,
    toy_ids TEXT[] NOT NULL,
    status TEXT NOT NULL DEFAULT 'pending',
    pickup_date TIMESTAMP WITH TIME ZONE,
    notify_when_available BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Add missing columns if they don't exist
DO $$ 
BEGIN
    -- Add user_id column if missing (or userid)
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name='rental_orders' AND column_name='user_id') THEN
        IF EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name='rental_orders' AND column_name='userid') THEN
            ALTER TABLE rental_orders RENAME COLUMN userid TO user_id;
        ELSE
            ALTER TABLE rental_orders ADD COLUMN user_id UUID NOT NULL DEFAULT uuid_generate_v4();
        END IF;
    END IF;
    
    -- Add child_name column if missing (or childname)
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name='rental_orders' AND column_name='child_name') THEN
        IF EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name='rental_orders' AND column_name='childname') THEN
            ALTER TABLE rental_orders RENAME COLUMN childname TO child_name;
        ELSE
            ALTER TABLE rental_orders ADD COLUMN child_name TEXT NOT NULL DEFAULT '';
        END IF;
    END IF;
    
    -- Add toy_ids column if missing (or toyids)
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name='rental_orders' AND column_name='toy_ids') THEN
        IF EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name='rental_orders' AND column_name='toyids') THEN
            ALTER TABLE rental_orders RENAME COLUMN toyids TO toy_ids;
        ELSE
            ALTER TABLE rental_orders ADD COLUMN toy_ids TEXT[] NOT NULL DEFAULT '{}';
        END IF;
    END IF;
    
    -- Add pickup_date column if missing (or pickupdate)
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name='rental_orders' AND column_name='pickup_date') THEN
        IF EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name='rental_orders' AND column_name='pickupdate') THEN
            ALTER TABLE rental_orders RENAME COLUMN pickupdate TO pickup_date;
        ELSE
            ALTER TABLE rental_orders ADD COLUMN pickup_date TIMESTAMP WITH TIME ZONE;
        END IF;
    END IF;
    
    -- Add notify_when_available column if missing
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name='rental_orders' AND column_name='notify_when_available') THEN
        IF EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name='rental_orders' AND column_name='notifywhenavailable') THEN
            ALTER TABLE rental_orders RENAME COLUMN notifywhenavailable TO notify_when_available;
        ELSE
            ALTER TABLE rental_orders ADD COLUMN notify_when_available BOOLEAN DEFAULT false;
        END IF;
    END IF;
    
    -- Add created_at column if missing
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name='rental_orders' AND column_name='created_at') THEN
        ALTER TABLE rental_orders ADD COLUMN created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW();
    END IF;
    
    -- Add updated_at column if missing
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name='rental_orders' AND column_name='updated_at') THEN
        ALTER TABLE rental_orders ADD COLUMN updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW();
    END IF;
END $$;

-- Add foreign key constraint to users if not exists
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.table_constraints 
        WHERE constraint_name = 'rental_orders_user_id_fkey' AND table_name = 'rental_orders'
    ) THEN
        ALTER TABLE rental_orders ADD CONSTRAINT rental_orders_user_id_fkey 
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;
    END IF;
END $$;

-- ============================================================================
-- STEP 4: CREATE OR UPDATE WISHLISTS TABLE
-- ============================================================================

-- Create wishlists table if it doesn't exist
CREATE TABLE IF NOT EXISTS wishlists (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL,
    toy_id UUID NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Add missing columns if they don't exist
DO $$ 
BEGIN
    -- Add user_id column if missing
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name='wishlists' AND column_name='user_id') THEN
        IF EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name='wishlists' AND column_name='userid') THEN
            ALTER TABLE wishlists RENAME COLUMN userid TO user_id;
        ELSE
            ALTER TABLE wishlists ADD COLUMN user_id UUID NOT NULL DEFAULT uuid_generate_v4();
        END IF;
    END IF;
    
    -- Add toy_id column if missing
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name='wishlists' AND column_name='toy_id') THEN
        IF EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name='wishlists' AND column_name='toyid') THEN
            ALTER TABLE wishlists RENAME COLUMN toyid TO toy_id;
        ELSE
            ALTER TABLE wishlists ADD COLUMN toy_id UUID NOT NULL DEFAULT uuid_generate_v4();
        END IF;
    END IF;
    
    -- Add created_at column if missing
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name='wishlists' AND column_name='created_at') THEN
        ALTER TABLE wishlists ADD COLUMN created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW();
    END IF;
END $$;

-- Add foreign key constraints if not exist
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.table_constraints 
        WHERE constraint_name = 'wishlists_user_id_fkey' AND table_name = 'wishlists'
    ) THEN
        ALTER TABLE wishlists ADD CONSTRAINT wishlists_user_id_fkey 
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;
    END IF;
    
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.table_constraints 
        WHERE constraint_name = 'wishlists_toy_id_fkey' AND table_name = 'wishlists'
    ) THEN
        ALTER TABLE wishlists ADD CONSTRAINT wishlists_toy_id_fkey 
        FOREIGN KEY (toy_id) REFERENCES toys(id) ON DELETE CASCADE;
    END IF;
END $$;

-- Add unique constraint if not exists
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.table_constraints 
        WHERE constraint_name = 'wishlists_user_id_toy_id_key' AND table_name = 'wishlists'
    ) THEN
        ALTER TABLE wishlists ADD CONSTRAINT wishlists_user_id_toy_id_key 
        UNIQUE (user_id, toy_id);
    END IF;
END $$;

-- ============================================================================
-- STEP 5: ENABLE ROW LEVEL SECURITY
-- ============================================================================

ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE toys ENABLE ROW LEVEL SECURITY;
ALTER TABLE rental_orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE wishlists ENABLE ROW LEVEL SECURITY;

-- ============================================================================
-- STEP 6: DROP OLD POLICIES (Safe - won't fail if they don't exist)
-- ============================================================================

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

-- ============================================================================
-- STEP 7: CREATE NEW POLICIES
-- ============================================================================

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

-- ============================================================================
-- STEP 8: CREATE INDEXES (Safe - won't fail if they exist)
-- ============================================================================

CREATE INDEX IF NOT EXISTS idx_users_role ON users(role);
CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);
CREATE INDEX IF NOT EXISTS idx_toys_category ON toys(category);
CREATE INDEX IF NOT EXISTS idx_toys_stock ON toys(stock);
CREATE INDEX IF NOT EXISTS idx_rental_orders_user_id ON rental_orders(user_id);
CREATE INDEX IF NOT EXISTS idx_rental_orders_status ON rental_orders(status);
CREATE INDEX IF NOT EXISTS idx_rental_orders_created_at ON rental_orders(created_at);
CREATE INDEX IF NOT EXISTS idx_wishlists_user_id ON wishlists(user_id);
CREATE INDEX IF NOT EXISTS idx_wishlists_toy_id ON wishlists(toy_id);

-- ============================================================================
-- STEP 9: CREATE TRIGGERS FOR AUTO-UPDATING TIMESTAMPS
-- ============================================================================

-- Create function (replaces if exists)
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create triggers (drops and recreates)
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

-- ============================================================================
-- STEP 10: INSERT SAMPLE DATA (Only if table is empty)
-- ============================================================================

INSERT INTO toys (name, description, price, stock, category, age_min, age_max, image_url)
SELECT * FROM (VALUES
    ('LEGO City Police Station', 'Build and play with this amazing police station set. Includes police cars, helicopters, and mini-figures.', 199, 5, 'Building Blocks', 5, 12, 'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=400'),
    ('Remote Control Car', 'Fast racing car with remote control. Perfect for outdoor play and racing competitions.', 149, 8, 'RC Vehicles', 6, 14, 'https://images.unsplash.com/photo-1464207687429-7505649dae38?w=400'),
    ('Dollhouse Mansion', 'Beautiful three-story dollhouse with furniture and accessories. Hours of imaginative play.', 249, 3, 'Dolls & Accessories', 3, 10, 'https://images.unsplash.com/photo-1558618047-3c8c76ca7d13?w=400'),
    ('Art & Craft Set', 'Complete art set with crayons, markers, paint, and paper. Perfect for creative kids.', 89, 10, 'Arts & Crafts', 4, 12, 'https://images.unsplash.com/photo-1513475382585-d06e58bcb0e0?w=400'),
    ('Puzzle Adventure', '1000-piece jigsaw puzzle featuring beautiful landscapes. Great for family time.', 59, 15, 'Puzzles & Games', 8, 16, 'https://images.unsplash.com/photo-1606092195730-5d7b9af1efc5?w=400'),
    ('Robot Builder Kit', 'Build your own robot with this educational STEM kit. Includes motors, sensors, and programming guide.', 299, 4, 'STEM & Learning', 10, 16, 'https://images.unsplash.com/photo-1485827404703-89b55fcc595e?w=400')
) AS t(name, description, price, stock, category, age_min, age_max, image_url)
WHERE NOT EXISTS (SELECT 1 FROM toys WHERE toys.name = t.name)
ON CONFLICT DO NOTHING;

-- ============================================================================
-- MIGRATION COMPLETE!
-- ============================================================================

-- Verify the migration
SELECT 
    'users' as table_name, 
    COUNT(*) as row_count 
FROM users
UNION ALL
SELECT 
    'toys' as table_name, 
    COUNT(*) as row_count 
FROM toys
UNION ALL
SELECT 
    'rental_orders' as table_name, 
    COUNT(*) as row_count 
FROM rental_orders
UNION ALL
SELECT 
    'wishlists' as table_name, 
    COUNT(*) as row_count 
FROM wishlists;

-- ============================================================================
-- SUCCESS MESSAGE
-- ============================================================================
-- ✅ Migration completed successfully!
-- ✅ All tables created/updated
-- ✅ All columns added (snake_case)
-- ✅ All foreign keys added
-- ✅ All RLS policies created
-- ✅ All indexes created
-- ✅ All triggers created
-- ✅ Sample data inserted (if needed)
-- ✅ Existing data preserved
--
-- Next steps:
-- 1. Make your first user an admin:
--    UPDATE users SET role = 'admin' WHERE email = 'your-email@example.com';
-- 2. Test the app!
-- ============================================================================
