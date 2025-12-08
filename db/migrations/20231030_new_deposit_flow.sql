-- New Deposit Flow Migration
-- This changes the deposit flow to be payment-based rather than status-based
-- Deposit is shown at first rental only and is refundable

-- Drop old app_settings table if it exists (in case of previous failed attempts)
DROP TABLE IF EXISTS app_settings CASCADE;

-- Create settings table for global configuration
CREATE TABLE app_settings (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    key VARCHAR(100) UNIQUE NOT NULL,
    value TEXT NOT NULL,
    description TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Insert default deposit amount (500 rupees)
INSERT INTO app_settings (key, value, description)
VALUES ('deposit_amount', '500', 'Refundable deposit amount for first-time users');

-- Add deposit tracking columns to users table
ALTER TABLE users 
ADD COLUMN IF NOT EXISTS deposit_paid BOOLEAN DEFAULT FALSE,
ADD COLUMN IF NOT EXISTS deposit_amount NUMERIC DEFAULT 0,
ADD COLUMN IF NOT EXISTS deposit_paid_at TIMESTAMP WITH TIME ZONE,
ADD COLUMN IF NOT EXISTS deposit_refunded BOOLEAN DEFAULT FALSE,
ADD COLUMN IF NOT EXISTS deposit_refunded_at TIMESTAMP WITH TIME ZONE;

-- Remove old status-based columns (keep status for active/blocked management)
-- Update status to use only 'active' or 'blocked' (remove 'pending' and 'deposit_paid')
UPDATE users SET status = 'active' WHERE status IN ('pending', 'deposit_paid');

-- Drop old deposit_history table as we're tracking directly in users table
-- This will cascade and drop any associated triggers automatically
DROP TABLE IF EXISTS deposit_history CASCADE;

-- Drop old function if it exists (triggers are already dropped by CASCADE above)
DROP FUNCTION IF EXISTS update_user_status_on_deposit();

-- Create index for faster queries
CREATE INDEX IF NOT EXISTS idx_users_deposit_paid ON users(deposit_paid);
CREATE INDEX IF NOT EXISTS idx_users_status ON users(status);

-- Create trigger function to auto-update updated_at
CREATE OR REPLACE FUNCTION update_app_settings_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create trigger for app_settings
DROP TRIGGER IF EXISTS set_app_settings_updated_at ON app_settings;
CREATE TRIGGER set_app_settings_updated_at
    BEFORE UPDATE ON app_settings
    FOR EACH ROW
    EXECUTE FUNCTION update_app_settings_updated_at();

-- Add comments for documentation
COMMENT ON TABLE app_settings IS 'Global application settings including deposit amount';
COMMENT ON COLUMN app_settings.key IS 'Setting identifier (e.g., deposit_amount)';
COMMENT ON COLUMN app_settings.value IS 'Setting value as text';
COMMENT ON COLUMN users.deposit_paid IS 'Whether user has paid the refundable deposit';
COMMENT ON COLUMN users.deposit_amount IS 'Amount of deposit paid by user';
COMMENT ON COLUMN users.deposit_refunded IS 'Whether deposit has been refunded to user';
