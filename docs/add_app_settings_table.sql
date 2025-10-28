-- Add app_settings table to store admin PIN
CREATE TABLE IF NOT EXISTS app_settings (
  id INT PRIMARY KEY DEFAULT 1,
  admin_pin TEXT NOT NULL DEFAULT '1234',
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Only allow single row
CREATE UNIQUE INDEX IF NOT EXISTS idx_app_settings_single ON app_settings (id);

-- Insert default row
INSERT INTO app_settings (id, admin_pin) VALUES (1, '1234')
ON CONFLICT (id) DO NOTHING;

-- Allow admins to update settings
-- RLS policy
ALTER TABLE app_settings ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Anyone can read app settings" ON app_settings;
CREATE POLICY "Anyone can read app settings"
  ON app_settings FOR SELECT
  USING (true);

DROP POLICY IF EXISTS "Only admins can update app settings" ON app_settings;
CREATE POLICY "Only admins can update app settings"
  ON app_settings FOR UPDATE
  USING (
    EXISTS (
      SELECT 1 FROM users
      WHERE id = auth.uid() AND role = 'admin'
    )
  );
