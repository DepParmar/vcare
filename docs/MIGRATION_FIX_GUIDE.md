# 🛡️ SAFE DATABASE MIGRATION GUIDE

## ⚠️ The Problem

You got this error:
```
ERROR: 42703: column "user_id" does not exist
HINT: Perhaps you meant to reference the column "rental_orders.userid".
```

This means your database has **old column names** (camelCase like `userid`) but the app expects **new column names** (snake_case like `user_id`).

---

## ✅ The Solution

Use the **SAFE MIGRATION SCRIPT** that:
- ✅ Updates existing tables without losing data
- ✅ Renames old columns (userid → user_id)
- ✅ Adds missing columns
- ✅ Creates missing tables
- ✅ Safe to run multiple times
- ✅ Won't break if things already exist

---

## 🚀 Step-by-Step Instructions

### **Option 1: Use Safe Migration (RECOMMENDED)**

If you have **existing data** you want to keep:

1. **Open Supabase Dashboard**
   - Go to your project
   - Click "SQL Editor" in sidebar

2. **Run Safe Migration**
   - Copy entire contents of `database_migration_safe.sql`
   - Paste into SQL Editor
   - Click "Run"
   - Wait for success message

3. **Verify Results**
   - Check output at bottom
   - Should show row counts for each table
   - All existing data preserved!

4. **Make Admin User**
   ```sql
   UPDATE users SET role = 'admin' WHERE email = 'your-email@example.com';
   ```

5. **Test App**
   - Login and verify everything works
   - Check if old orders still show up
   - Try creating new order

---

### **Option 2: Fresh Start (If No Important Data)**

If you have **no important data** to keep:

1. **Drop All Tables**
   ```sql
   DROP TABLE IF EXISTS wishlists CASCADE;
   DROP TABLE IF EXISTS rental_orders CASCADE;
   DROP TABLE IF EXISTS toys CASCADE;
   DROP TABLE IF EXISTS users CASCADE;
   DROP FUNCTION IF EXISTS update_updated_at_column CASCADE;
   ```

2. **Run Clean Schema**
   - Copy entire contents of `database_setup_corrected.sql`
   - Paste into SQL Editor
   - Click "Run"

3. **Make Admin User**
   ```sql
   UPDATE users SET role = 'admin' WHERE email = 'your-email@example.com';
   ```

---

## 🔍 What the Safe Migration Does

### **Step-by-Step Process:**

1. **Creates Users Table** (if doesn't exist)
   - Adds missing columns
   - Links to auth.users

2. **Creates Toys Table** (if doesn't exist)
   - Renames: `imageurl` → `image_url`
   - Renames: `agemin` → `age_min`
   - Renames: `agemax` → `age_max`
   - Adds missing columns

3. **Creates Rental Orders Table** (if doesn't exist)
   - Renames: `userid` → `user_id` ⭐ (fixes your error!)
   - Renames: `childname` → `child_name`
   - Renames: `toyids` → `toy_ids`
   - Renames: `pickupdate` → `pickup_date`
   - Adds foreign key to users table

4. **Creates Wishlists Table** (if doesn't exist)
   - Renames: `userid` → `user_id`
   - Renames: `toyid` → `toy_id`
   - Adds foreign keys

5. **Enables Row Level Security**
   - Protects all tables

6. **Creates Security Policies**
   - 19 policies for access control

7. **Creates Indexes**
   - 9 indexes for performance

8. **Creates Triggers**
   - Auto-update timestamps

9. **Inserts Sample Data**
   - Only if toys table is empty

---

## 🧪 Verify Migration Success

After running the migration, check:

### **1. Check Tables Exist:**
```sql
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public' 
ORDER BY table_name;
```
Expected: users, toys, rental_orders, wishlists

### **2. Check Column Names (snake_case):**
```sql
SELECT column_name 
FROM information_schema.columns 
WHERE table_name = 'rental_orders';
```
Expected: id, **user_id** (not userid), **child_name**, phone, **toy_ids**, status, **pickup_date**, etc.

### **3. Check Your Data:**
```sql
-- Check users
SELECT COUNT(*) as user_count FROM users;

-- Check toys
SELECT COUNT(*) as toy_count FROM toys;

-- Check orders (should show your existing orders!)
SELECT COUNT(*) as order_count FROM rental_orders;

-- Check wishlists
SELECT COUNT(*) as wishlist_count FROM wishlists;
```

### **4. Check Policies:**
```sql
SELECT COUNT(*) as policy_count 
FROM pg_policies 
WHERE schemaname = 'public';
```
Expected: 19 policies

---

## 🐛 Troubleshooting

### **Error: "column user_id does not exist"**
**Cause:** Migration didn't run or failed partway
**Solution:** 
1. Check if migration ran completely
2. Run this to verify:
   ```sql
   SELECT column_name FROM information_schema.columns 
   WHERE table_name = 'rental_orders';
   ```
3. If still seeing `userid`, re-run migration

### **Error: "relation users does not exist"**
**Cause:** Users table not created
**Solution:**
1. Check if any user signed up
2. Sign up one user in your app first
3. Then run migration

### **Error: "permission denied"**
**Cause:** RLS policies blocking
**Solution:**
```sql
-- Temporarily disable RLS to check
ALTER TABLE rental_orders DISABLE ROW LEVEL SECURITY;
-- Try your query
-- Then re-enable:
ALTER TABLE rental_orders ENABLE ROW LEVEL SECURITY;
```

### **Migration runs but no changes**
**Cause:** IF NOT EXISTS prevents changes
**Solution:**
1. Check current column names:
   ```sql
   SELECT column_name FROM information_schema.columns 
   WHERE table_name = 'rental_orders';
   ```
2. If you see `userid` (old name), manually rename:
   ```sql
   ALTER TABLE rental_orders RENAME COLUMN userid TO user_id;
   ALTER TABLE rental_orders RENAME COLUMN childname TO child_name;
   ALTER TABLE rental_orders RENAME COLUMN toyids TO toy_ids;
   ALTER TABLE rental_orders RENAME COLUMN pickupdate TO pickup_date;
   ```

---

## 📊 Before vs After

### **Before Migration:**
```
rental_orders table:
├── userid          ❌ (camelCase)
├── childname       ❌ (camelCase)
├── toyids          ❌ (camelCase)
└── pickupdate      ❌ (camelCase)

ERROR: column "user_id" does not exist
```

### **After Migration:**
```
rental_orders table:
├── user_id         ✅ (snake_case)
├── child_name      ✅ (snake_case)
├── toy_ids         ✅ (snake_case)
├── pickup_date     ✅ (snake_case)
└── All data preserved! ✅

App works perfectly! 🎉
```

---

## 🎯 Quick Fix Commands

If migration script is too complex, try these manual fixes:

```sql
-- Fix rental_orders column names
ALTER TABLE rental_orders RENAME COLUMN userid TO user_id;
ALTER TABLE rental_orders RENAME COLUMN childname TO child_name;
ALTER TABLE rental_orders RENAME COLUMN toyids TO toy_ids;
ALTER TABLE rental_orders RENAME COLUMN pickupdate TO pickup_date;
ALTER TABLE rental_orders RENAME COLUMN notifywhenavailable TO notify_when_available;

-- Fix toys column names
ALTER TABLE toys RENAME COLUMN imageurl TO image_url;
ALTER TABLE toys RENAME COLUMN agemin TO age_min;
ALTER TABLE toys RENAME COLUMN agemax TO age_max;

-- Fix wishlists column names
ALTER TABLE wishlists RENAME COLUMN userid TO user_id;
ALTER TABLE wishlists RENAME COLUMN toyid TO toy_id;

-- Add foreign keys if missing
ALTER TABLE rental_orders 
ADD CONSTRAINT rental_orders_user_id_fkey 
FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;

-- Verify fix
SELECT column_name FROM information_schema.columns 
WHERE table_name = 'rental_orders';
```

---

## ✅ Success Checklist

After migration, verify:

- [ ] All 4 tables exist (users, toys, rental_orders, wishlists)
- [ ] All columns use snake_case (user_id not userid)
- [ ] Existing data still there (check counts)
- [ ] 19 RLS policies active
- [ ] 9 indexes created
- [ ] 3 triggers working
- [ ] Sample toys inserted (if was empty)
- [ ] Admin user created
- [ ] App connects successfully
- [ ] No more "column does not exist" errors
- [ ] Orders show up in app
- [ ] Can create new orders

---

## 🆘 Need Help?

### **Check Supabase Logs:**
1. Go to Supabase Dashboard
2. Click "Logs" in sidebar
3. Look for errors

### **Check Column Names:**
```sql
-- See exact column names in rental_orders
SELECT column_name, data_type 
FROM information_schema.columns 
WHERE table_name = 'rental_orders'
ORDER BY ordinal_position;
```

### **Test Query:**
```sql
-- This should work after migration
SELECT * FROM rental_orders WHERE user_id = auth.uid();
```

If it works, migration successful! ✅

---

## 📝 Summary

**Your Error:** `column "user_id" does not exist`

**Root Cause:** Database has `userid` (old camelCase) but app expects `user_id` (new snake_case)

**Solution:** Run `database_migration_safe.sql` which:
- Renames all columns to snake_case
- Preserves all existing data
- Updates schema to match app

**Result:** App works perfectly with existing data! 🎉

---

**Choose your option:**
- **Have existing data?** → Use `database_migration_safe.sql` ✅
- **Fresh start OK?** → Drop tables, use `database_setup_corrected.sql`

**Both will work, first one is safer!** 🛡️
