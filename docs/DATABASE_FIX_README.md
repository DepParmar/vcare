# Database Setup Instructions

## Critical Issue Fixed
The app was crashing because of a **database schema mismatch**. PostgreSQL/Supabase uses **snake_case** column names (e.g., `image_url`, `child_name`), but the Dart code was expecting **camelCase** (e.g., `imageUrl`, `childName`).

## What Was Fixed

### 1. Database Schema (`docs/database_setup_corrected.sql`)
- Created proper snake_case schema for all tables
- Added missing `wishlists` table
- Removed `child_name` from `users` table (it belongs in `rental_orders`)
- Fixed all column names to use snake_case convention

### 2. Dart Models
- **`lib/models/toy.dart`**: Updated `fromMap()` and `toMap()` to convert between snake_case (DB) and camelCase (Dart)
- **`lib/models/order.dart`**: Updated field mappings for all snake_case columns
- **`lib/state/session_model.dart`**: Removed queries for non-existent `child_name` column
- **`lib/screens/common/splash_router.dart`**: Simplified user data query
- **`lib/screens/user/phone_auth_screen.dart`**: Removed attempts to store `child_name` in users table
- **`lib/services/supabase_service.dart`**: Simplified `watchToys()` to use model mapping

## Setup Steps

### Step 1: Run the SQL Script in Supabase
1. Go to your Supabase dashboard: https://app.supabase.com
2. Select your project
3. Go to **SQL Editor** (left sidebar)
4. Click **New Query**
5. Copy the entire contents of `docs/database_setup_corrected.sql`
6. Paste into the query editor
7. Click **Run** (or press Ctrl+Enter)

### Step 2: Verify Tables Were Created
In the SQL Editor, run this query:
```sql
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public';
```

You should see:
- `users`
- `toys`
- `rental_orders`
- `wishlists`

### Step 3: Check Sample Data
Run this query to verify toys were inserted:
```sql
SELECT id, name, price, stock, image_url, age_min, age_max 
FROM toys;
```

You should see 6 sample toys.

### Step 4: Test the App
1. Stop the current app if running (press `q` in terminal)
2. Run: `flutter run`
3. The app should now launch without database errors
4. Try adding items to cart - they should now display correctly

## Database Schema Overview

### `users` Table (snake_case)
- `id` - UUID (references auth.users)
- `email` - TEXT
- `role` - TEXT (default: 'user')
- `accepted_disclaimer` - BOOLEAN (default: false)
- `created_at` - TIMESTAMP
- `updated_at` - TIMESTAMP

### `toys` Table (snake_case)
- `id` - UUID
- `name` - TEXT
- `description` - TEXT
- `price` - INTEGER
- `image_url` - TEXT
- `stock` - INTEGER
- `category` - TEXT
- `age_min` - INTEGER
- `age_max` - INTEGER
- `created_at` - TIMESTAMP
- `updated_at` - TIMESTAMP

### `rental_orders` Table (snake_case)
- `id` - UUID
- `user_id` - UUID (references users)
- `child_name` - TEXT (stored here, not in users!)
- `phone` - TEXT
- `toy_ids` - TEXT[] (array)
- `status` - TEXT
- `pickup_date` - TIMESTAMP
- `notify_when_available` - BOOLEAN
- `created_at` - TIMESTAMP
- `updated_at` - TIMESTAMP

### `wishlists` Table (snake_case)
- `id` - UUID
- `user_id` - UUID (references users)
- `toy_id` - UUID (references toys)
- `created_at` - TIMESTAMP

## How the Fix Works

### Before (BROKEN):
```dart
// Dart code expected:
Toy.fromMap(data) {
  imageUrl: data['imageUrl']  // ❌ Database has 'image_url'
}
```

### After (FIXED):
```dart
// Dart code now correctly maps:
Toy.fromMap(data) {
  imageUrl: data['image_url']  // ✅ Correctly reads snake_case from DB
}

Toy.toMap() {
  'image_url': imageUrl  // ✅ Correctly writes snake_case to DB
}
```

## Troubleshooting

### If you see "column does not exist" errors:
- Make sure you ran the SQL script in Step 1
- Check that your Supabase project URL in `.env` is correct
- Verify you're connected to the right database

### If cart items still don't show:
1. Check that toys have stock > 0:
   ```sql
   SELECT name, stock FROM toys;
   ```
2. Verify cart IDs are being stored:
   - Add a toy to cart
   - Check SharedPreferences debug output in console

### If you see RLS policy errors:
- The SQL script includes all necessary RLS policies
- Make sure you're logged in as a user (not anonymous)
- Admin users need `role = 'admin'` in the users table

## Next Steps

After running the database setup:
1. Test user registration and login
2. Test adding toys to cart
3. Test checkout process
4. Test admin login and dashboard
5. Test admin toy management

All database operations should now work correctly! 🎉
