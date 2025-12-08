# Deposit Amount Update Fix

## Error: PostgreSQL Exception 22P02
**Status:** ✅ FIXED

---

## Problem

When trying to update the deposit amount in Admin → Deposit Settings, the app was throwing:
```
PostgreSQL Exception
code 22P02 (invalid_text_representation)
```

---

## Root Cause

The issue was caused by manually passing `updated_at` field in the upsert operation:

```dart
// ❌ BUGGY CODE:
await supa.client.from('app_settings').upsert({
  'key': 'deposit_amount',
  'value': amount,
  'description': 'Refundable deposit amount for first-time users',
  'updated_at': DateTime.now().toIso8601String(),  // ⚠️ Causing the error
}, onConflict: 'key');
```

**Why it failed:**
- Manually passing `updated_at` as a string can cause type conflicts
- PostgreSQL triggers should handle timestamp updates automatically
- The migration didn't have a trigger to auto-update `updated_at`

---

## Solution

### 1. Fixed the Dart Code ✅

**File:** `lib/screens/admin/deposit_settings_screen.dart`

Removed manual `updated_at` assignment:

```dart
// ✅ FIXED CODE:
await supa.client.from('app_settings').upsert({
  'key': 'deposit_amount',
  'value': amount,
  'description': 'Refundable deposit amount for first-time users',
  // Removed: 'updated_at': DateTime.now().toIso8601String(),
}, onConflict: 'key');
```

### 2. Updated Database Migration ✅

**File:** `db/migrations/20231030_new_deposit_flow.sql`

Added trigger to automatically update `updated_at` timestamp:

```sql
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
```

---

## How to Apply Fix

### If You Already Ran the Migration:

Run this SQL in Supabase SQL Editor:

```sql
-- Create trigger function
CREATE OR REPLACE FUNCTION update_app_settings_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create trigger
DROP TRIGGER IF EXISTS set_app_settings_updated_at ON app_settings;
CREATE TRIGGER set_app_settings_updated_at
    BEFORE UPDATE ON app_settings
    FOR EACH ROW
    EXECUTE FUNCTION update_app_settings_updated_at();
```

### If You Haven't Ran the Migration Yet:

Just run the updated migration file:
```
db/migrations/20231030_new_deposit_flow.sql
```

---

## Testing

After applying the fix:

1. **Test Deposit Update:**
   - Login as admin (tap logo 5x, PIN: 5555)
   - Go to Users tab → Tap ⚙️ icon (top right)
   - Change deposit amount (e.g., 500 → 600)
   - Tap "Save Changes"
   - ✅ Should show: "Deposit amount updated successfully"

2. **Verify Database:**
   ```sql
   SELECT * FROM app_settings WHERE key = 'deposit_amount';
   ```
   - Should show new value
   - `updated_at` should be automatically set to current timestamp

3. **Verify User Side:**
   - Logout and browse as regular user
   - Click "Rent Now" on any toy
   - ✅ Should show new deposit amount in disclaimer

---

## Status: ✅ RESOLVED

Both code and database migration have been fixed. The deposit amount can now be updated successfully without errors.

---

## Related Files Modified

1. `lib/screens/admin/deposit_settings_screen.dart` - Removed manual updated_at
2. `db/migrations/20231030_new_deposit_flow.sql` - Added auto-update trigger
