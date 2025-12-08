# Payment System - Quick Implementation Guide

## 🎯 What's New

✅ **Deposit-Based Rental** - Only users with deposits can rent
✅ **Admin Payment Management** - View and manage all user deposits
✅ **User Wishlists in Admin** - See what each user wants
✅ **Persistent Login** - Users stay logged in after OTP (automatic)
✅ **Stock Removed** - Cleaner UI, no inventory display

## 🔧 Required: Database Migration

**IMPORTANT:** Run this SQL in Supabase SQL Editor FIRST:

```sql
ALTER TABLE users ADD COLUMN deposit_amount INTEGER DEFAULT 0;
ALTER TABLE users ADD COLUMN payment_status TEXT DEFAULT 'pending';
ALTER TABLE users ADD COLUMN payment_date TIMESTAMP WITH TIME ZONE;
ALTER TABLE users ADD COLUMN verified_by_admin BOOLEAN DEFAULT false;
```

**Verify it worked:**
```sql
SELECT column_name FROM information_schema.columns 
WHERE table_name = 'users' AND column_name LIKE 'deposit%';
```

## 📱 User Experience

### Before (Old Flow)
1. See toy with stock info
2. Click Rent Now
3. Select date/time
4. Enter phone
5. Verify OTP
6. Rental created ✓

### After (New Flow)
1. See toy (NO stock info)
2. Click Rent Now
3. Select date/time
4. Check: User has deposit?
   - ❌ NO → "Please add a deposit" → BLOCKED
   - ✅ YES → Continue
5. Enter phone
6. Verify OTP
7. Check deposit again
8. Rental created ✓
9. **Stay logged in** (automatic)

## 👨‍💼 Admin Dashboard

**New Card:** "Payments" (Deep Purple icon)

### Admin Can:
- 📋 View all users & deposits
- 🔍 Search by name/email/phone
- 🏷️ Filter by status (Pending/Paid/Verified)
- ✏️ Edit deposit amounts
- 🔄 Change payment status
- ❤️ View user wishlists

### Status Colors
- 🟠 **Pending** - Waiting for payment
- 🔵 **Paid** - Payment received
- 🟢 **Verified** - Admin confirmed

## 🗂️ File Changes

### New Files
```
lib/screens/admin/admin_payment_screen.dart  ← NEW payment management UI
docs/DEPOSIT_AND_PAYMENT_SYSTEM.md           ← Complete documentation
docs/add_deposit_tracking.sql                ← Database migration
```

### Modified Files
```
lib/screens/user/shop_screen.dart
  - Removed stock display (all 3 locations)
  - Added deposit check before rental
  
lib/screens/user/phone_auth_screen.dart
  - Added deposit check after OTP verification
  
lib/screens/admin/admin_home_screen.dart
  - Added "Payments" dashboard card
```

### No Changes
```
lib/state/session_model.dart ← Already has persistence!
```

## ⚙️ Key Code Snippets

### Deposit Check (User Side)
```dart
// After user logs in, before creating rental
final userDeposit = await supa.client
    .from('users')
    .select('deposit_amount')
    .eq('id', session.uid!)
    .single();

final depositAmount = (userDeposit['deposit_amount'] ?? 0) as int;
if (depositAmount <= 0) {
  // Show error
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Please add a deposit to rent toys'))
  );
  return; // Block rental
}
```

### Update Deposit (Admin Side)
```dart
// Admin updates deposit
await _supabaseService.client
    .from('users')
    .update({'deposit_amount': newAmount})
    .eq('id', userId);
```

## 🧪 Testing

**Test Case 1: New User (No Deposit)**
1. Login as new user
2. Try to rent toy
3. ✅ Should see: "Please add a deposit to rent toys"
4. ✅ Rental blocked

**Test Case 2: User With Deposit**
1. Admin adds deposit via payment screen
2. User tries to rent
3. ✅ Should proceed to date/time selection
4. ✅ Should verify OTP
5. ✅ Should create rental

**Test Case 3: Persistent Login**
1. User logs in with OTP
2. Close app completely
3. Reopen app
4. ✅ Should be still logged in
5. ✅ Can immediately rent

**Test Case 4: Admin Payment Screen**
1. Go to Admin Dashboard
2. Click "Payments" card
3. ✅ See list of all users
4. ✅ Can search/filter
5. ✅ Can edit deposit
6. ✅ Can change status
7. ✅ Wishlist opens

## 📊 Database Schema

### Users Table (New Columns)
```
deposit_amount       | INTEGER | Default: 0
payment_status       | TEXT    | pending/paid/verified
payment_date         | TIMESTAMP | When paid
verified_by_admin    | BOOLEAN | Admin approval
```

## 🚀 Deployment Checklist

- [ ] Run SQL migration in Supabase
- [ ] Run `flutter pub get`
- [ ] Run `flutter build apk` (no errors)
- [ ] Test 5 users: no deposit, with deposit, etc.
- [ ] Test admin payment screen
- [ ] Test persistent login (close/reopen)
- [ ] Push to Google Play

## ❓ FAQ

**Q: What if user has $0 deposit but old rental?**
A: Cannot rent new toys. Must add deposit first.

**Q: Can admin remove deposit?**
A: Yes, set to 0. User will be blocked from renting.

**Q: Does stock attribute still exist?**
A: Yes, in database but hidden from UI. Can be reused later.

**Q: How does persistent login work?**
A: SessionModel auto-restores on app restart via auth state listener.

**Q: Can user change payment_status themselves?**
A: No, only admin can via payment management screen.

**Q: What if payment fails in Supabase?**
A: Admin sees error message, deposit not updated.

## 📞 Support

### Common Errors & Fixes

**Error: "type 'deposit_amount' does not exist"**
→ SQL migration not run. Execute SQL in Supabase first.

**Error: "User can't see payment screen"**
→ Check admin authentication. Verify admin_payment_screen imported.

**Error: "Deposit check not blocking"**
→ Verify `deposit_amount` column exists and is > 0 in database.

**Error: "Persistent login not working"**
→ SessionModel already handles this. Check app logs.

## 📝 Version Info

- Implementation Date: 2024
- Deposit System: v1.0
- Status: Ready for Testing
- Database: Supabase PostgreSQL
- Platform: Flutter (iOS/Android)

---

**Need more details?** See `DEPOSIT_AND_PAYMENT_SYSTEM.md` for complete documentation.
