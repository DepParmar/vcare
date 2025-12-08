-- Add deposit status column to users table
ALTER TABLE users ADD COLUMN IF NOT EXISTS deposit_status text DEFAULT 'pending' CHECK (deposit_status IN ('pending', 'confirmed', 'rejected'));

-- Add child DOB column to rental_orders table
ALTER TABLE rental_orders ADD COLUMN IF NOT EXISTS child_dob date;