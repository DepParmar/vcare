# Rental Flow Setup Guide

## Overview
This document explains the complete rental flow with child name, phone number, date/time selection, and time slots.

## Database Setup (CRITICAL - Do This First!)

### Step 1: Recreate Users Table
Run this SQL in Supabase SQL Editor:
```
docs/create_users_table.sql
```
This creates a simple users table for phone-authenticated users (admin login is separate via PIN).

### Step 2: Fix Rental Orders Table
Run this SQL in Supabase SQL Editor:
```
docs/fix_rental_orders_table.sql
```
This ensures:
- ✅ `toy_id` foreign key to `toys` table (fixes "could not find relation" error)
- ✅ `user_id` foreign key to `users` table
- ✅ All required columns: child_name, phone, rental_start_date, rental_end_date, pickup_time_slot, total_amount, child_age
- ✅ Proper indexes for performance
- ✅ RLS policies for security

## Rental Flow (User Experience)

### 1. User clicks "Rent Now" button on wishlist
- Location: Wishlist screen
- Checks if user is logged in (redirects to phone auth if not)
- Checks 3-toy rental limit (pending/confirmed orders)

### 2. Rental Dialog Opens
The dialog now collects:

#### Child Information
- **Child Name** (required)
  - Text field with validation
  - Icon: child_care
  
- **Phone Number** (required)
  - Text field with phone keyboard
  - Minimum 10 digits validation
  - Icon: phone

#### Rental Dates
- **Pickup Date** (required)
  - Date picker
  - Range: Today to 90 days ahead
  - Icon: calendar_today

- **Return Date** (required)
  - Date picker
  - Range: 1-30 days after pickup date
  - Disabled until pickup date selected
  - Icon: calendar_today

#### Time Slot (required)
Radio button selection:
- 🌅 "9:00 AM - 1:00 PM" (Morning)
- 🌆 "3:00 PM - 5:00 PM" (Evening)

### 3. Validation
All fields must be filled:
- Child name (not empty)
- Phone number (minimum 10 digits)
- Pickup date (selected)
- Return date (selected)
- Time slot (selected)

"Confirm Rental" button is:
- ✅ **Enabled** when all fields valid
- ❌ **Disabled** when any field missing

### 4. Order Creation
When user clicks "Confirm Rental":
```dart
{
  'user_id': session.uid,
  'toy_id': toy.id,
  'child_name': 'John Doe',           // From dialog
  'phone': '+1234567890',             // From dialog
  'rental_start_date': '2025-10-30',  // From date picker
  'rental_end_date': '2025-11-06',    // From date picker
  'pickup_time_slot': '9:00 AM - 1:00 PM', // From radio selection
  'total_amount': 100,                // From toy price
  'child_age': 5,                     // Default
  'status': 'pending',                // Initial status
}
```

### 5. Success Actions
- ✅ Rental order saved to database
- ✅ Toy removed from wishlist
- ✅ Success message shown
- ✅ Order appears in "My Orders" screen

## Database Schema

### rental_orders table
```sql
id                  UUID PRIMARY KEY
user_id             UUID REFERENCES users(id)
toy_id              UUID REFERENCES toys(id)
child_name          TEXT NOT NULL
phone               TEXT NOT NULL
child_age           INTEGER DEFAULT 5
rental_start_date   TIMESTAMP WITH TIME ZONE
rental_end_date     TIMESTAMP WITH TIME ZONE
pickup_time_slot    TEXT
total_amount        INTEGER DEFAULT 0
status              TEXT DEFAULT 'pending'
created_at          TIMESTAMP WITH TIME ZONE DEFAULT NOW()
updated_at          TIMESTAMP WITH TIME ZONE DEFAULT NOW()
```

### Status Values
- `pending` - Order submitted, awaiting confirmation
- `confirmed` - Order confirmed by admin
- `completed` - Rental completed
- `cancelled` - Order cancelled

## Testing Checklist

### Before Testing
- [ ] Run `docs/create_users_table.sql` in Supabase
- [ ] Run `docs/fix_rental_orders_table.sql` in Supabase
- [ ] Verify `toys` table exists with some toys
- [ ] Hot restart the app (to reload code changes)

### Test Flow
1. [ ] Open app → Go to Shop
2. [ ] Add toy to wishlist (heart icon)
3. [ ] Go to Wishlist screen
4. [ ] Click "Rent Now" on a toy
5. [ ] Dialog opens with all fields:
   - [ ] Child name field visible
   - [ ] Phone number field visible
   - [ ] Pickup date button visible
   - [ ] Return date button visible
   - [ ] Two time slot radio buttons visible
6. [ ] Fill all fields:
   - [ ] Enter child name
   - [ ] Enter phone (10+ digits)
   - [ ] Select pickup date
   - [ ] Select return date
   - [ ] Select time slot
7. [ ] Click "Confirm Rental"
8. [ ] Verify success:
   - [ ] Green success message appears
   - [ ] Toy removed from wishlist
   - [ ] No errors in console
9. [ ] Go to "My Orders" screen:
   - [ ] New order appears
   - [ ] Shows correct dates
   - [ ] Shows status badge (pending)

### Test Edge Cases
- [ ] Try to rent without login → Should redirect to phone auth
- [ ] Try to rent 4th toy → Should show "3 toy limit" error
- [ ] Leave child name empty → Should show validation error
- [ ] Enter phone with < 10 digits → Should show validation error
- [ ] Try to confirm without selecting dates → Button should be disabled
- [ ] Try to confirm without selecting time slot → Button should be disabled

## Troubleshooting

### Error: "could not find relation between toy_id and orders"
**Solution:** Run `docs/fix_rental_orders_table.sql` - this adds the foreign key constraint.

### Error: "relation rental_orders does not exist"
**Solution:** Run `docs/fix_rental_orders_table.sql` - this creates the table if it doesn't exist.

### Error: "fail to create user"
**Solution:** Run `docs/create_users_table.sql` first to create the users table.

### Dialog doesn't show child name/phone fields
**Solution:** Hot restart the app to reload the updated dialog widget.

### Return date picker is disabled
**Expected behavior:** Return date is disabled until you select a pickup date first.

### Confirm button stays disabled
**Check:** All fields must be filled:
- Child name (text entered)
- Phone number (10+ digits)
- Pickup date (selected)
- Return date (selected)
- Time slot (radio button selected)

## Code Changes Summary

### Files Modified
1. `lib/screens/user/wishlist_screen.dart`
   - Added child name and phone fields to dialog
   - Added form validation
   - Updated rental order creation with dialog data

2. `lib/screens/user/phone_auth_screen.dart`
   - Removed `role` and `accepted_disclaimer` fields
   - Updated to match new simple users table

### Files Created
1. `docs/create_users_table.sql`
   - Simple users table for phone auth

2. `docs/fix_rental_orders_table.sql`
   - Complete rental_orders table with foreign keys

## Next Steps After Setup

1. **Admin Panel Updates**
   - View rental orders with child name, phone, dates
   - Confirm/reject orders
   - Change order status

2. **Notifications**
   - Send SMS/email when order confirmed
   - Reminder before pickup date
   - Reminder before return date

3. **Payment Integration**
   - Collect payment during rental
   - Calculate pricing based on rental duration

4. **Calendar View**
   - Show available/unavailable dates per toy
   - Prevent double-booking

## Support
If you encounter issues:
1. Check console logs for detailed error messages (🔍 📝 🆔 💾 ✅ ❌)
2. Verify all SQL scripts have been run in Supabase
3. Ensure app has been hot restarted after code changes
4. Check that `toys` and `users` tables exist and have data
