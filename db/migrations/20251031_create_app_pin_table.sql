-- Migration: create app_pin table to store admin PIN separately
-- Date: 2025-10-31

CREATE TABLE IF NOT EXISTS app_pin (
  id SERIAL PRIMARY KEY,
  pin VARCHAR(32) NOT NULL DEFAULT '1234',
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- Insert a default row if table is empty
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM app_pin) THEN
    INSERT INTO app_pin (pin) VALUES ('1234');
  END IF;
END$$;
