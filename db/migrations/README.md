# VCare Database Migrations

This folder contains all SQL migration files for the VCare application.

## 📋 Migration Files

### 🆕 Latest Migrations (October 2025)
- `20231030_add_user_management.sql` - **User status, device token, deposit history** ⭐
- `20231030_add_deposit_status.sql` - Deposit status tracking

### 🔧 Core Setup
- `database_setup_corrected.sql` - Main database setup
- `database_migration_safe.sql` - Safe migration script
- `create_users_table.sql` - Users table creation
- `storage_setup.sql` - Storage bucket setup

### 👥 User Management
- `fix_users_table.sql` - Users table fixes
- `create_admin_user.sql` - Create admin user

### 📦 Rental Orders
- `fix_rental_orders_table.sql` - Rental orders fixes
- `add_rental_columns.sql` - Add rental columns
- `add_incomplete_status_to_rental_orders.sql` - Add incomplete status

### 💰 Deposits & Payments
- `add_deposit_tracking.sql` - Deposit tracking
- `20231030_add_user_management.sql` - Includes deposit_history table

### ⚙️ Settings & Admin
- `add_app_settings_table.sql` - App settings table
- `fix_admin_access.sql` - Admin access fixes

### 🎲 Sample Data
- `sample_toys_data.sql` - Sample toy data for testing

## 🚀 How to Run Migrations

### First Time Setup (New Database)
Run in this order:
1. `database_setup_corrected.sql` - Creates all tables
2. `storage_setup.sql` - Sets up storage buckets
3. `create_admin_user.sql` - Creates admin account
4. `20231030_add_user_management.sql` - Adds user management features
5. `sample_toys_data.sql` - (Optional) Add sample data

### Updating Existing Database
Run only the new migrations:
1. `20231030_add_user_management.sql` - Latest updates

### Using Supabase Dashboard
1. Go to your Supabase project
2. Click "SQL Editor" in sidebar
3. Click "New Query"
4. Copy and paste SQL file contents
5. Click "Run" or press Ctrl+Enter

## ⚠️ Important Notes

### Before Running Migrations
- Always backup your database first
- Test migrations on a development/staging environment
- Review the SQL to understand what changes will be made

### About the Latest Migration
The `20231030_add_user_management.sql` file adds:
- User status field (pending, deposit_paid, active, blocked)
- Device token for auto-login
- Admin flag (is_admin)
- Last login tracking
- Deposit history table
- Automatic trigger to update user status

### Idempotent Migrations
Most migrations use:
- `IF NOT EXISTS` for CREATE statements
- `OR REPLACE` for functions
- `DROP IF EXISTS` for triggers

This means they can be run multiple times safely.

## 🔍 Migration Order

If starting fresh, follow this sequence:

```sql
-- 1. Core database structure
database_setup_corrected.sql

-- 2. Storage configuration
storage_setup.sql

-- 3. User management (latest)
20231030_add_user_management.sql

-- 4. Create admin
create_admin_user.sql

-- 5. Sample data (optional)
sample_toys_data.sql
```

## 📝 Migration History

| Date | File | Description |
|------|------|-------------|
| Oct 30, 2025 | 20231030_add_user_management.sql | User status, device tokens, deposit history |
| Oct 30, 2025 | 20231030_add_deposit_status.sql | Deposit status tracking |
| Earlier | Various | Initial setup and fixes |

## 🐛 Troubleshooting

### Error: "relation already exists"
- Migration already run
- Use `IF NOT EXISTS` or `OR REPLACE` in SQL

### Error: "trigger already exists"
- Run: `DROP TRIGGER IF EXISTS trigger_name ON table_name;`
- Then create the trigger

### Error: "column already exists"
- Column was added previously
- Use `ADD COLUMN IF NOT EXISTS`

## 📚 Related Documentation

See `../docs/` folder for:
- `DATABASE_DEPLOYMENT_GUIDE.md` - Detailed deployment steps
- `DATABASE_QUICK_REFERENCE.md` - Database schema reference
- `FLOW_REFERENCE.md` - How the features work
- `IMPLEMENTATION_SUMMARY.md` - What was implemented

## ✅ Verification

After running migrations, verify:
```sql
-- Check users table has new columns
SELECT column_name, data_type 
FROM information_schema.columns 
WHERE table_name = 'users';

-- Check deposit_history table exists
SELECT * FROM deposit_history LIMIT 1;

-- Check trigger exists
SELECT trigger_name 
FROM information_schema.triggers 
WHERE event_object_table = 'deposit_history';
```

## 🔐 Security Notes

- Never commit sensitive data
- Admin passwords should be changed after initial setup
- Use environment variables for connection strings
- Regularly backup your database
