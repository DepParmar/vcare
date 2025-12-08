-- Quick Fix for Deposit Amount Update Issue
-- Run this in Supabase SQL Editor if you already ran the main migration

-- Create trigger function to auto-update updated_at timestamp
CREATE OR REPLACE FUNCTION update_app_settings_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create trigger for app_settings table
DROP TRIGGER IF EXISTS set_app_settings_updated_at ON app_settings;
CREATE TRIGGER set_app_settings_updated_at
    BEFORE UPDATE ON app_settings
    FOR EACH ROW
    EXECUTE FUNCTION update_app_settings_updated_at();

-- Verify it works
SELECT key, value, updated_at FROM app_settings WHERE key = 'deposit_amount';
