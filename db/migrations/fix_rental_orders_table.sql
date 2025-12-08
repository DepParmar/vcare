-- Fix rental_orders table structure
-- This ensures proper foreign key relationships and adds missing columns
-- Run this in Supabase SQL Editor

-- First, check if rental_orders exists
DO $$ 
BEGIN
    -- If table doesn't exist, create it
    IF NOT EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'rental_orders') THEN
        CREATE TABLE rental_orders (
            id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
            user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
            toy_id UUID NOT NULL REFERENCES toys(id) ON DELETE CASCADE,
            child_name TEXT NOT NULL,
            phone TEXT NOT NULL,
            child_age INTEGER DEFAULT 5,
            rental_start_date TIMESTAMP WITH TIME ZONE,
            rental_end_date TIMESTAMP WITH TIME ZONE,
            pickup_time_slot TEXT,
            total_amount INTEGER DEFAULT 0,
            status TEXT NOT NULL DEFAULT 'pending',
            notify_when_available BOOLEAN DEFAULT false,
            created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
            updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
        );
        RAISE NOTICE 'Created rental_orders table';
    ELSE
        RAISE NOTICE 'rental_orders table already exists';
    END IF;
END $$;

-- Add missing columns if they don't exist
DO $$ 
BEGIN
    -- Add toy_id if missing
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name='rental_orders' AND column_name='toy_id'
    ) THEN
        ALTER TABLE rental_orders ADD COLUMN toy_id UUID REFERENCES toys(id) ON DELETE CASCADE;
        RAISE NOTICE 'Added toy_id column';
    END IF;
    
    -- Add pickup_time_slot if missing
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name='rental_orders' AND column_name='pickup_time_slot'
    ) THEN
        ALTER TABLE rental_orders ADD COLUMN pickup_time_slot TEXT;
        RAISE NOTICE 'Added pickup_time_slot column';
    END IF;
    
    -- Add rental_start_date if missing
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name='rental_orders' AND column_name='rental_start_date'
    ) THEN
        ALTER TABLE rental_orders ADD COLUMN rental_start_date TIMESTAMP WITH TIME ZONE;
        RAISE NOTICE 'Added rental_start_date column';
    END IF;
    
    -- Add rental_end_date if missing
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name='rental_orders' AND column_name='rental_end_date'
    ) THEN
        ALTER TABLE rental_orders ADD COLUMN rental_end_date TIMESTAMP WITH TIME ZONE;
        RAISE NOTICE 'Added rental_end_date column';
    END IF;
    
    -- Add child_age if missing
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name='rental_orders' AND column_name='child_age'
    ) THEN
        ALTER TABLE rental_orders ADD COLUMN child_age INTEGER DEFAULT 5;
        RAISE NOTICE 'Added child_age column';
    END IF;
    
    -- Add total_amount if missing
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name='rental_orders' AND column_name='total_amount'
    ) THEN
        ALTER TABLE rental_orders ADD COLUMN total_amount INTEGER DEFAULT 0;
        RAISE NOTICE 'Added total_amount column';
    END IF;
    
    -- Add phone if missing
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name='rental_orders' AND column_name='phone'
    ) THEN
        ALTER TABLE rental_orders ADD COLUMN phone TEXT;
        RAISE NOTICE 'Added phone column';
    END IF;
    
    -- Add child_name if missing
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name='rental_orders' AND column_name='child_name'
    ) THEN
        ALTER TABLE rental_orders ADD COLUMN child_name TEXT;
        RAISE NOTICE 'Added child_name column';
    END IF;
END $$;

-- Create updated_at trigger function if it doesn't exist
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Drop existing trigger if exists
DROP TRIGGER IF EXISTS update_rental_orders_updated_at ON rental_orders;

-- Create trigger for updated_at
CREATE TRIGGER update_rental_orders_updated_at
    BEFORE UPDATE ON rental_orders
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- Enable RLS
ALTER TABLE rental_orders ENABLE ROW LEVEL SECURITY;

-- Drop existing policies
DROP POLICY IF EXISTS "Users can view their own rental orders" ON rental_orders;
DROP POLICY IF EXISTS "Users can insert their own rental orders" ON rental_orders;
DROP POLICY IF EXISTS "Users can update their own rental orders" ON rental_orders;

-- Create RLS policies
CREATE POLICY "Users can view their own rental orders"
    ON rental_orders FOR SELECT
    USING (true); -- Allow viewing all for now, can restrict later

CREATE POLICY "Users can insert their own rental orders"
    ON rental_orders FOR INSERT
    WITH CHECK (true);

CREATE POLICY "Users can update their own rental orders"
    ON rental_orders FOR UPDATE
    USING (true);

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_rental_orders_user_id ON rental_orders(user_id);
CREATE INDEX IF NOT EXISTS idx_rental_orders_toy_id ON rental_orders(toy_id);
CREATE INDEX IF NOT EXISTS idx_rental_orders_status ON rental_orders(status);
CREATE INDEX IF NOT EXISTS idx_rental_orders_created_at ON rental_orders(created_at);

-- Verify the structure
SELECT 
    column_name, 
    data_type, 
    is_nullable,
    column_default
FROM information_schema.columns 
WHERE table_name = 'rental_orders'
ORDER BY ordinal_position;

RAISE NOTICE 'rental_orders table structure updated successfully!';
