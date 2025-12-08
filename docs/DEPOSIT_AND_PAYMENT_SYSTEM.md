# Deposit & Payment System Implementation

## Overview
This document describes the new deposit and payment management system for V Care toy rental app. The system ensures only users with deposits can rent toys, and provides admins with complete payment management capabilities.

## Features Implemented

### 1. User-Side Changes

#### Stock Display Removal
- **File:** `lib/screens/user/shop_screen.dart`
- **Changes:**
  - Removed "Out of Stock" overlay from toy cards (lines 165-183)
  - Removed stock display from toy detail bottom sheet (lines 689-696)
  - Removed stock-based button disabling (lines 195-196, 727-728)
  - All toys can now be rented regardless of inventory status

#### Deposit Verification Before Rental
- **File:** `lib/screens/user/shop_screen.dart`
- **Method:** `_rentNow()` (after user login)
- **Logic:**
  ```dart
  // Check if user has deposit
  final userDeposit = await supa.client
      .from('users')
      .select('deposit_amount')
      .eq('id', session.uid!)
      .single();
  
  final depositAmount = (userDeposit['deposit_amount'] ?? 0) as int;
  if (depositAmount <= 0) {
    // Show error: "Please add a deposit to rent toys"
    return; // Block rental
  }
  ```
- **Result:** Users without deposit see orange message and cannot proceed with rental

#### Deposit Check After OTP Verification
- **File:** `lib/screens/user/phone_auth_screen.dart`
- **Method:** `_verifyOtp()` (lines 180-200)
- **Logic:**
  - Check user deposit immediately after OTP verification
  - Block rental creation if deposit = 0
  - Show message: "Please add a deposit to rent toys"

### 2. Database Schema Changes

#### SQL Migration
- **File:** `docs/add_deposit_tracking.sql`
- **New Columns Added to `users` Table:**
  ```sql
  ALTER TABLE users ADD COLUMN deposit_amount INTEGER DEFAULT 0;
  ALTER TABLE users ADD COLUMN payment_status TEXT DEFAULT 'pending';
  ALTER TABLE users ADD COLUMN payment_date TIMESTAMP WITH TIME ZONE;
  ALTER TABLE users ADD COLUMN verified_by_admin BOOLEAN DEFAULT false;
  ```

#### Deposit Tracking
- `deposit_amount` - Current deposit balance in rupees
- `payment_status` - Status: pending, paid, verified
- `payment_date` - When payment was made
- `verified_by_admin` - Admin approval flag

### 3. Admin-Side Features

#### New Payment Management Screen
- **File:** `lib/screens/admin/admin_payment_screen.dart`
- **Features:**
  - View all users with deposit information
  - Search users by name, email, or phone
  - Filter by payment status (pending, paid, verified)
  - Sort by deposit amount (ascending/descending)
  - Edit deposit amount for each user
  - Update payment status with single click
  - View user wishlists directly
  - Real-time UI with color-coded status badges

#### Admin Dashboard Integration
- **File:** `lib/screens/admin/admin_home_screen.dart`
- **Change:** Added "Payments" card to admin dashboard
  - Icon: `Icons.payment`
  - Color: Deep Purple
  - Navigates to `AdminPaymentScreen`

#### User List Display
Payment management screen shows:
- User name and phone number
- Current deposit amount (₹)
- Payment status (Pending/Paid/Verified)
- Four action buttons:
  1. **Edit** - Modify deposit amount
  2. **Status** - Change payment status
  3. **Wishlist** - View user's wishlisted toys
  4. Other user management functions

#### Payment Status Colors
- **Pending** (Orange) - Awaiting payment
- **Paid** (Blue) - Payment received
- **Verified** (Green) - Admin verified

#### Wishlist View
- Shows all toys in user's wishlist
- Displays: Toy name and rental price
- Modal bottom sheet interface
- Easy navigation back to payment management

### 4. Persistent Login

#### Auto-Login After OTP
- **File:** `lib/state/session_model.dart`
- **Already Implemented:** No changes needed
- **Features:**
  - Auto-restores session on app restart
  - Listens to auth state changes
  - Maintains user logged in until explicit logout
  - Works seamlessly with deposit verification

## Workflow

### User Flow - First Time Rental
1. User opens app → Sees all toys (stock removed from display)
2. Clicks "Rent Now" on a toy
3. Selects rental date and time
4. System checks: **Does user have deposit?**
   - NO → Shows message "Please add a deposit to rent toys" → BLOCKED
   - YES → Continues to OTP verification
5. Enters phone number
6. Receives OTP via SMS
7. Enters OTP code
8. System verifies deposit again
9. Creates rental order
10. User stays logged in (persistent session)

### User Flow - Returning User
1. App auto-logs user in via SessionModel
2. Can immediately rent if deposit > 0
3. Deposit check still occurs at rental time

### Admin Workflow - Manage Deposits
1. Admin logs in
2. Goes to Admin Dashboard
3. Clicks "Payments" card
4. Sees list of all users with deposits
5. Can:
   - Search users
   - Filter by payment status
   - Edit deposit amounts
   - Change payment status
   - View user wishlists

### Admin Workflow - Verify Payment
1. User makes payment externally (cash, UPI, etc.)
2. Admin updates deposit_amount
3. Admin changes status from "pending" to "paid"
4. Admin can set to "verified" after confirmation
5. User can now rent toys

## Technical Details

### Deposit Check Locations
1. **shop_screen.dart** - When user already logged in
   - Checks before showing rental count limit
   - Returns early if no deposit
   
2. **phone_auth_screen.dart** - After OTP verification
   - Checks immediately after user creates session
   - Blocks rental order creation
   - Shows user-friendly message

### Persistent Session
- SessionModel listens to `AuthChangeEvent.initialSession`
- Automatically restores user data on app startup
- No additional implementation needed
- Works with all authentication providers

### Color Scheme
All payment UI uses app theme:
- Primary: Sky Blue (#0099FF)
- Secondary: Cyan (#00D4FF)
- Status indicators: Orange, Blue, Green

## Database Queries

### Get User Deposit Status
```sql
SELECT id, full_name, phone, deposit_amount, payment_status, verified_by_admin
FROM users
WHERE id = 'user_id';
```

### Update Deposit and Status
```sql
UPDATE users
SET deposit_amount = 500,
    payment_status = 'verified',
    verified_by_admin = true,
    payment_date = NOW()
WHERE id = 'user_id';
```

### Get Users by Payment Status
```sql
SELECT * FROM users
WHERE payment_status = 'pending'
ORDER BY deposit_amount DESC;
```

## Testing Checklist

- [ ] User without deposit cannot rent (blocked with message)
- [ ] User with deposit can complete rental
- [ ] Admin can see all users in payment screen
- [ ] Admin can edit deposit amounts
- [ ] Admin can change payment status
- [ ] Status colors display correctly
- [ ] Wishlist modal opens and shows toys
- [ ] Search filters work correctly
- [ ] Sort by deposit amount works
- [ ] User stays logged in after OTP (persistent session)
- [ ] OTP verification still works
- [ ] No stock info visible in shop UI

## SQL Migration Command

Run this in Supabase SQL Editor to add deposit tracking:

```sql
-- Add deposit columns to users table
ALTER TABLE users ADD COLUMN deposit_amount INTEGER DEFAULT 0;
ALTER TABLE users ADD COLUMN payment_status TEXT DEFAULT 'pending';
ALTER TABLE users ADD COLUMN payment_date TIMESTAMP WITH TIME ZONE;
ALTER TABLE users ADD COLUMN verified_by_admin BOOLEAN DEFAULT false;

-- Verify columns were added
SELECT column_name, data_type, column_default
FROM information_schema.columns
WHERE table_name = 'users'
AND column_name IN ('deposit_amount', 'payment_status', 'payment_date', 'verified_by_admin');
```

## Error Handling

### User-Side
- If deposit check fails: Shows error with reason
- If no deposit: Shows "Please add a deposit to rent toys"
- If OTP fails after deposit check: Shows generic error

### Admin-Side
- If user load fails: Shows error message
- If deposit update fails: Shows error notification
- If status update fails: Shows error notification
- If wishlist fetch fails: Shows error message

## Future Enhancements

1. **Payment Gateway Integration**
   - Accept online payments
   - Update deposit_amount automatically
   - Email receipts

2. **Deposit Refunds**
   - Track refund requests
   - Process partial/full refunds
   - Audit trail

3. **Analytics**
   - Total deposits collected
   - Payment status distribution
   - Revenue reports

4. **Notifications**
   - SMS when payment received
   - Email confirmation
   - Low deposit warnings

5. **Dashboard Widgets**
   - Total deposits graph
   - Payment status pie chart
   - Recent transactions

## Files Modified/Created

### Created
- `lib/screens/admin/admin_payment_screen.dart` - New payment management UI
- `docs/add_deposit_tracking.sql` - Database migration
- `docs/DEPOSIT_AND_PAYMENT_SYSTEM.md` - This documentation

### Modified
- `lib/screens/user/shop_screen.dart` - Removed stock display, added deposit check
- `lib/screens/user/phone_auth_screen.dart` - Added deposit check after OTP
- `lib/screens/admin/admin_home_screen.dart` - Added payment management card

### No Changes Needed
- `lib/state/session_model.dart` - Persistence already implemented

## Deployment Steps

1. **Database:** Run SQL migration in Supabase
2. **Build:** Run `flutter pub get` and `flutter build apk`
3. **Test:** Verify all deposit checks work
4. **Deploy:** Push to Google Play Store
5. **Monitor:** Watch for deposit-related errors in logs

## Support & Troubleshooting

### User Can't Rent Despite Having Deposit
- Check `deposit_amount` field in database
- Verify `payment_status` is not blocking access
- Check OTP was received

### Admin Payment Screen Won't Load
- Verify users table has new columns
- Check Supabase connection
- Verify admin authentication

### Deposit Check Failing
- Check user table columns exist
- Verify database connection
- Check error logs

## Notes

- Stock attribute is kept in database for future use but hidden from UI
- Deposit system is mandatory for all rentals
- Payment status is informational but doesn't block access (deposit_amount does)
- All timestamps use UTC/ISO format
- Persistent login works automatically via SessionModel
