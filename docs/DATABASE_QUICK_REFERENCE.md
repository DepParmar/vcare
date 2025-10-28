# Database Quick Reference Card

## 🗄️ Table Structure

### users
```
id              UUID (PK)          - Supabase Auth user ID
email           TEXT               - User email
role            TEXT               - 'user' or 'admin'
accepted_disclaimer BOOLEAN       - Terms acceptance
created_at      TIMESTAMPTZ        - Auto-set
updated_at      TIMESTAMPTZ        - Auto-updated
```

### toys
```
id              UUID (PK)          - Auto-generated
name            TEXT               - Toy name
description     TEXT               - Full description
price           INTEGER            - Price in INR
image_url       TEXT               - Image URL
stock           INTEGER            - Available quantity
category        TEXT               - Toy category
age_min         INTEGER            - Minimum age
age_max         INTEGER            - Maximum age
created_at      TIMESTAMPTZ        - Auto-set
updated_at      TIMESTAMPTZ        - Auto-updated
```

### rental_orders
```
id              UUID (PK)          - Auto-generated
user_id         UUID (FK)          - References users(id)
child_name      TEXT               - Child's name
phone           TEXT               - Contact number
toy_ids         TEXT[]             - Array of toy IDs
status          TEXT               - Order status
pickup_date     TIMESTAMPTZ        - Scheduled pickup
notify_when_available BOOLEAN     - Notification flag
created_at      TIMESTAMPTZ        - Auto-set
updated_at      TIMESTAMPTZ        - Auto-updated
```

### wishlists
```
id              UUID (PK)          - Auto-generated
user_id         UUID (FK)          - References users(id)
toy_id          UUID (FK)          - References toys(id)
created_at      TIMESTAMPTZ        - Auto-set
UNIQUE(user_id, toy_id)           - One entry per user/toy
```

---

## 🔐 Access Control Matrix

### Users Table
```
SELECT:  Own data ✓  |  All data (admin) ✓  |  Guest ✗
INSERT:  Own data ✓  |  Guest ✗
UPDATE:  Own data ✓  |  All data (admin) ✓
DELETE:  Admin only ✓
```

### Toys Table
```
SELECT:  Everyone ✓ (public catalog)
INSERT:  Admin only ✓
UPDATE:  Admin only ✓
DELETE:  Admin only ✓
```

### Rental Orders Table
```
SELECT:  Own orders ✓  |  All orders (admin) ✓  |  Guest ✗
INSERT:  Own orders ✓  |  Guest ✗
UPDATE:  Admin only ✓
DELETE:  Admin only ✓
```

### Wishlists Table
```
SELECT:  Own wishlist ✓  |  Guest ✗
INSERT:  Own items ✓  |  Guest ✗
DELETE:  Own items ✓  |  Guest ✗
```

---

## 📊 Common Queries

### Get All Toys (with stock):
```sql
SELECT * FROM toys 
WHERE stock > 0 
ORDER BY name;
```

### Get User's Orders:
```sql
SELECT * FROM rental_orders 
WHERE user_id = auth.uid() 
ORDER BY created_at DESC;
```

### Get User's Wishlist:
```sql
SELECT t.* FROM wishlists w
JOIN toys t ON w.toy_id = t.id
WHERE w.user_id = auth.uid();
```

### Get Toys by Category:
```sql
SELECT * FROM toys 
WHERE category = 'Building Blocks' 
  AND stock > 0
ORDER BY price;
```

### Get Low Stock Toys (Admin):
```sql
SELECT name, stock, category 
FROM toys 
WHERE stock < 3
ORDER BY stock ASC;
```

### Get Pending Orders (Admin):
```sql
SELECT * FROM rental_orders 
WHERE status = 'pending' 
ORDER BY created_at ASC;
```

### Get Orders by Date Range (Admin):
```sql
SELECT * FROM rental_orders 
WHERE created_at BETWEEN '2025-10-01' AND '2025-10-31'
ORDER BY created_at DESC;
```

### Search Toys by Name:
```sql
SELECT * FROM toys 
WHERE name ILIKE '%lego%'
ORDER BY name;
```

---

## 🔧 Admin Operations

### Make User Admin:
```sql
UPDATE users 
SET role = 'admin' 
WHERE email = 'admin@example.com';
```

### Update Order Status:
```sql
UPDATE rental_orders 
SET status = 'confirmed' 
WHERE id = '<order-id>';
```

### Update Toy Stock:
```sql
UPDATE toys 
SET stock = stock - 1 
WHERE id = '<toy-id>';
```

### Add New Toy:
```sql
INSERT INTO toys (name, description, price, stock, category, age_min, age_max, image_url)
VALUES (
  'New Toy Name',
  'Description here',
  199,
  10,
  'Building Blocks',
  5,
  12,
  'https://example.com/image.jpg'
);
```

### Delete Order:
```sql
DELETE FROM rental_orders 
WHERE id = '<order-id>';
```

---

## 📈 Analytics Queries (Admin)

### Total Orders Count:
```sql
SELECT COUNT(*) as total_orders FROM rental_orders;
```

### Orders by Status:
```sql
SELECT status, COUNT(*) as count 
FROM rental_orders 
GROUP BY status;
```

### Most Popular Toys:
```sql
SELECT t.name, COUNT(*) as rental_count
FROM rental_orders ro, unnest(ro.toy_ids) toy_id
JOIN toys t ON t.id::text = toy_id
GROUP BY t.id, t.name
ORDER BY rental_count DESC
LIMIT 10;
```

### Revenue by Month:
```sql
SELECT 
  DATE_TRUNC('month', created_at) as month,
  COUNT(*) as order_count
FROM rental_orders
GROUP BY month
ORDER BY month DESC;
```

### User Registration Over Time:
```sql
SELECT 
  DATE_TRUNC('day', created_at) as date,
  COUNT(*) as new_users
FROM users
GROUP BY date
ORDER BY date DESC;
```

---

## 🚨 Emergency Commands

### Reset All Toys Stock:
```sql
UPDATE toys SET stock = 10;
```

### Cancel All Pending Orders:
```sql
UPDATE rental_orders 
SET status = 'cancelled' 
WHERE status = 'pending';
```

### Clear All Wishlists:
```sql
DELETE FROM wishlists;
```

### View All Admins:
```sql
SELECT email, created_at 
FROM users 
WHERE role = 'admin';
```

### Check Database Size:
```sql
SELECT 
  pg_size_pretty(pg_database_size(current_database())) as db_size;
```

### Check Table Sizes:
```sql
SELECT 
  schemaname,
  tablename,
  pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename)) as size
FROM pg_tables
WHERE schemaname = 'public'
ORDER BY pg_total_relation_size(schemaname||'.'||tablename) DESC;
```

---

## 🔍 Debugging Queries

### Check Current User:
```sql
SELECT auth.uid() as current_user_id;
```

### Check User Role:
```sql
SELECT role FROM users WHERE id = auth.uid();
```

### Check RLS Status:
```sql
SELECT tablename, rowsecurity 
FROM pg_tables 
WHERE schemaname = 'public';
```

### Check Active Policies:
```sql
SELECT tablename, policyname, cmd 
FROM pg_policies 
WHERE schemaname = 'public'
ORDER BY tablename;
```

### Check Indexes:
```sql
SELECT 
  tablename,
  indexname,
  indexdef
FROM pg_indexes 
WHERE schemaname = 'public'
ORDER BY tablename;
```

### Check Triggers:
```sql
SELECT 
  trigger_name,
  event_object_table,
  action_timing,
  event_manipulation
FROM information_schema.triggers
WHERE trigger_schema = 'public';
```

---

## 💡 Tips & Tricks

### Bulk Update Stock:
```sql
UPDATE toys SET stock = stock + 5 WHERE category = 'Building Blocks';
```

### Find Orders Without Pickup Date:
```sql
SELECT * FROM rental_orders WHERE pickup_date IS NULL;
```

### Count Items in Wishlist:
```sql
SELECT 
  u.email,
  COUNT(w.id) as wishlist_count
FROM users u
LEFT JOIN wishlists w ON u.id = w.user_id
GROUP BY u.id, u.email
ORDER BY wishlist_count DESC;
```

### Find Expensive Toys:
```sql
SELECT * FROM toys WHERE price > 200 ORDER BY price DESC;
```

### Archive Old Orders (>6 months):
```sql
-- First create archive table if needed
-- Then move old orders
-- INSERT INTO rental_orders_archive SELECT * FROM rental_orders 
-- WHERE created_at < NOW() - INTERVAL '6 months';
-- DELETE FROM rental_orders WHERE created_at < NOW() - INTERVAL '6 months';
```

---

## 📝 Column Naming Convention

**Database:** snake_case
```sql
image_url, age_min, child_name, pickup_date
```

**Dart Code:** camelCase
```dart
imageUrl, ageMin, childName, pickupDate
```

**Mapping happens automatically in models via fromMap() and toMap() methods.**

---

## 🎯 Quick Setup

1. Copy `database_setup_corrected.sql`
2. Open Supabase → SQL Editor
3. Paste and Run
4. Make first user admin:
   ```sql
   UPDATE users SET role = 'admin' WHERE email = 'your@email.com';
   ```
5. Done! ✅

---

**Last Updated:** October 18, 2025  
**Version:** 1.2  
**Status:** Production Ready
