-- Add deposit and payment tracking to users table
-- Run this in Supabase SQL Editor

DO $$
BEGIN
    -- Add deposit column to users table
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name='users' AND column_name='deposit_amount'
    ) THEN
        ALTER TABLE users 
        ADD COLUMN deposit_amount INTEGER DEFAULT 0;
        RAISE NOTICE 'Added deposit_amount column';
    END IF;

    -- Add payment_status column
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name='users' AND column_name='payment_status'
    ) THEN
        ALTER TABLE users 
        ADD COLUMN payment_status TEXT DEFAULT 'pending';
        -- Status: pending, paid, verified
        RAISE NOTICE 'Added payment_status column';
    END IF;

    -- Add payment_date column
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name='users' AND column_name='payment_date'
    ) THEN
        ALTER TABLE users 
        ADD COLUMN payment_date TIMESTAMP WITH TIME ZONE;
        RAISE NOTICE 'Added payment_date column';
    END IF;

    -- Add verified_by_admin column
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name='users' AND column_name='verified_by_admin'
    ) THEN
        ALTER TABLE users 
        ADD COLUMN verified_by_admin BOOLEAN DEFAULT false;
        RAISE NOTICE 'Added verified_by_admin column';
    END IF;

END $$;

-- Verify columns
SELECT column_name, data_type 
FROM information_schema.columns 
WHERE table_name = 'users'
ORDER BY ordinal_position;
