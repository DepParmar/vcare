-- Add 'incomplete' status support to rental_orders table
-- This allows tracking rentals that are in progress but not yet OTP-verified
-- The status field is TEXT/VARCHAR, so no ENUM changes needed

-- No schema changes required - status column accepts any text value
-- The app code now supports the 'incomplete' status value

-- RLS policies are already permissive (FOR SELECT USING (true))
-- So no policy changes needed

-- Add an index on status if not already present for better query performance
CREATE INDEX IF NOT EXISTS idx_rental_orders_status ON rental_orders(status);

-- Example query to see incomplete rentals for a user:
-- SELECT * FROM rental_orders 
-- WHERE user_id = 'specific-user-uuid' AND status = 'incomplete' 
-- ORDER BY created_at DESC;

-- Example query to see all incomplete rentals (admin):
-- SELECT * FROM rental_orders 
-- WHERE status = 'incomplete' 
-- ORDER BY created_at DESC;

-- Verify the rental_orders table has the status column:
SELECT 
    column_name, 
    data_type, 
    is_nullable
FROM information_schema.columns 
WHERE table_name = 'rental_orders' AND column_name = 'status';
