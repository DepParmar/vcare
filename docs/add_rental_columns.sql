-- Add pickup_time_slot column to rental_orders table
-- Run this in Supabase SQL Editor

-- Add the column if it doesn't exist
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 
        FROM information_schema.columns 
        WHERE table_name='rental_orders' 
        AND column_name='pickup_time_slot'
    ) THEN
        ALTER TABLE rental_orders 
        ADD COLUMN pickup_time_slot TEXT;
        
        RAISE NOTICE 'Column pickup_time_slot added to rental_orders table';
    ELSE
        RAISE NOTICE 'Column pickup_time_slot already exists';
    END IF;
END $$;

-- Also add rental_start_date and rental_end_date if they don't exist
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 
        FROM information_schema.columns 
        WHERE table_name='rental_orders' 
        AND column_name='rental_start_date'
    ) THEN
        ALTER TABLE rental_orders 
        ADD COLUMN rental_start_date TIMESTAMP WITH TIME ZONE;
        
        RAISE NOTICE 'Column rental_start_date added to rental_orders table';
    END IF;
    
    IF NOT EXISTS (
        SELECT 1 
        FROM information_schema.columns 
        WHERE table_name='rental_orders' 
        AND column_name='rental_end_date'
    ) THEN
        ALTER TABLE rental_orders 
        ADD COLUMN rental_end_date TIMESTAMP WITH TIME ZONE;
        
        RAISE NOTICE 'Column rental_end_date added to rental_orders table';
    END IF;
    
    IF NOT EXISTS (
        SELECT 1 
        FROM information_schema.columns 
        WHERE table_name='rental_orders' 
        AND column_name='child_age'
    ) THEN
        ALTER TABLE rental_orders 
        ADD COLUMN child_age INTEGER DEFAULT 5;
        
        RAISE NOTICE 'Column child_age added to rental_orders table';
    END IF;
    
    IF NOT EXISTS (
        SELECT 1 
        FROM information_schema.columns 
        WHERE table_name='rental_orders' 
        AND column_name='total_amount'
    ) THEN
        ALTER TABLE rental_orders 
        ADD COLUMN total_amount INTEGER DEFAULT 0;
        
        RAISE NOTICE 'Column total_amount added to rental_orders table';
    END IF;
END $$;

-- Verify the changes
SELECT column_name, data_type 
FROM information_schema.columns 
WHERE table_name = 'rental_orders'
ORDER BY ordinal_position;
