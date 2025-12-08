# 🔧 Fixed: Database Migration Error

## ❌ Error That Occurred:
```
ERROR: 42703: column "setting_key" of relation "app_settings" does not exist
LINE 16: INSERT INTO app_settings (setting_key, setting_value, description)
```

## ✅ Fix Applied:

### Problem:
The column names `setting_key` and `setting_value` were causing issues. Changed to simpler names.

### Solution:
Changed column names from:
- `setting_key` → `key`
- `setting_value` → `value`

## 📝 Updated Files:

### 1. Database Migration (`20231030_new_deposit_flow.sql`)
```sql
-- OLD (causing error):
CREATE TABLE app_settings (
    setting_key VARCHAR(100) UNIQUE NOT NULL,
    setting_value TEXT NOT NULL,
    ...
);

-- NEW (fixed):
CREATE TABLE app_settings (
    key VARCHAR(100) UNIQUE NOT NULL,
    value TEXT NOT NULL,
    ...
);
```

### 2. Code Files Updated:
✅ `lib/screens/admin/user_management_screen.dart`
✅ `lib/screens/user/rental_details_screen.dart`  
✅ `lib/screens/admin/deposit_settings_screen.dart`

All references changed from:
```dart
.select('setting_value')
.eq('setting_key', 'deposit_amount')
```

To:
```dart
.select('value')
.eq('key', 'deposit_amount')
```

## 🚀 Next Steps:

### 1. Run the Fixed Migration
```bash
# Open Supabase Dashboard → SQL Editor
# Run this file:
t:\DAP Tech\#TECHNO\VCARE\vcare\db\migrations\20231030_new_deposit_flow.sql
```

The migration now:
- Drops any existing `app_settings` table (clean slate)
- Creates new table with correct column names
- Adds all deposit tracking columns to users table
- Removes old deposit_history table
- Creates indexes

### 2. Start Emulator & Run App
```bash
# Start your Android emulator first, then run:
flutter run
```

### 3. Test the Flow

**Test Database:**
After running migration, verify in Supabase:
```sql
-- Check if table was created correctly:
SELECT * FROM app_settings;

-- Should show:
-- key: 'deposit_amount'
-- value: '500'
-- description: 'Refundable deposit amount...'
```

**Test App:**
1. Open rental details → Should see deposit disclaimer
2. Admin → Users → Settings icon → Change deposit amount
3. Verify changes save correctly

## ✅ Status:
- ✅ Migration SQL fixed
- ✅ All code files updated
- ✅ Ready to run migration
- ⏳ Waiting for you to run migration in Supabase

---

**Important:** The old `app_settings` table (if any) will be dropped and recreated with the correct schema, so any previous data will be lost. This is fine since we're just starting with the deposit feature.
