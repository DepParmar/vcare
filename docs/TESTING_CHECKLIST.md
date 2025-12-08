# 🧪 Complete App Testing Checklist

## ✅ Code Quality Check
- [x] Remove unused methods in rental_details_screen.dart
- [x] All compile errors fixed (only archived files have errors - OK)
- [ ] Run app without crashes

## 🗄️ Database Testing

### Migration Test
```sql
-- Run in Supabase SQL Editor:
-- File: db/migrations/20231030_new_deposit_flow.sql

-- Expected Results:
-- ✅ app_settings table created
-- ✅ deposit_amount setting inserted (value: 500)
-- ✅ Users table updated with deposit columns
-- ✅ Old deposit_history table dropped (if exists)
-- ✅ Indexes created
```

### Verify Database Schema
```sql
-- 1. Check app_settings table
SELECT * FROM app_settings;
-- Expected: 1 row with key='deposit_amount', value='500'

-- 2. Check users table columns
SELECT column_name, data_type 
FROM information_schema.columns 
WHERE table_name = 'users' 
AND column_name LIKE '%deposit%';
-- Expected: deposit_paid, deposit_amount, deposit_paid_at, deposit_refunded, deposit_refunded_at

-- 3. Check if deposit_history is gone
SELECT * FROM information_schema.tables WHERE table_name = 'deposit_history';
-- Expected: No results (table dropped)
```

## 📱 User Side Testing

### Test 1: Browse as Guest
- [ ] Open app
- [ ] See shop screen with toys
- [ ] Can browse without logging in
- [ ] Click "Rent Now" on a toy

### Test 2: First-Time User Rental Flow
- [ ] Click "Rent Now" on any toy
- [ ] See **orange disclaimer banner** at top
- [ ] Banner text: "You need to pay a one-time refundable deposit of ₹500..."
- [ ] Price section shows:
  - "Rental + Deposit" label
  - Total: ₹(rent + 500)
  - Breakdown: "(Rent: ₹X + Deposit: ₹500)"
- [ ] Fill child name
- [ ] Select child DOB
- [ ] Select date range
- [ ] Select pickup & return time slots
- [ ] Summary card shows:
  - Rental Amount: ₹X
  - Deposit (Refundable): ₹500
  - Total to Pay: ₹(X + 500)
- [ ] Click "Confirm Rental Details"
- [ ] Redirected to OTP login (new user)
- [ ] Enter phone number
- [ ] Receive & enter OTP
- [ ] See success message

### Test 3: Returning User (Deposit Already Paid)
**Prerequisites:** User has deposit_paid = true in database

- [ ] Login as returning user
- [ ] Click "Rent Now"
- [ ] **No deposit disclaimer** shown
- [ ] Price shows only rental amount
- [ ] Summary shows only "Total to Pay: ₹X" (no deposit)
- [ ] Complete rental successfully

### Test 4: User Status Checks
- [ ] Blocked user cannot rent (sees error message)
- [ ] Active user can rent multiple toys (max 3)
- [ ] Exceeding 3 rentals shows error

## 🔧 Admin Side Testing

### Test 1: Admin Login
- [ ] Tap V Care logo 5 times
- [ ] See "Opening Admin Login..." snackbar
- [ ] Admin login screen opens
- [ ] Enter PIN: 5555
- [ ] Successfully logged in
- [ ] See admin dashboard

### Test 2: Deposit Settings
- [ ] Navigate to Users tab
- [ ] See banner: "Current deposit amount for first-time users: ₹500"
- [ ] Click ⚙️ settings icon in app bar
- [ ] Deposit Settings screen opens
- [ ] See current amount: 500
- [ ] See info card explaining deposit
- [ ] See preview of user message
- [ ] Change amount to 1000
- [ ] Click "Save Changes"
- [ ] See success message
- [ ] Return to Users screen
- [ ] Banner now shows: "₹1000"

### Test 3: User Management
- [ ] Users tab shows all non-admin users
- [ ] Each user card shows:
  - Phone number
  - Full name
  - Status badge (ACTIVE/BLOCKED)
  - Deposit status badge (if applicable)

### Test 4: Mark Deposit Paid
**For new user (deposit_paid = false):**
- [ ] See green "Mark Deposit Paid" button
- [ ] Click button
- [ ] See success message
- [ ] User card now shows:
  - 🟢 "DEPOSIT PAID" badge
  - Green deposit info card
  - Deposit Amount: ₹500 (or current amount)
  - Paid on: [current date]
- [ ] Button changes to "Mark as Refunded"

### Test 5: Mark Deposit Refunded
**For user with deposit paid:**
- [ ] See "Mark as Refunded" button
- [ ] Click button
- [ ] See confirmation dialog
- [ ] Confirm
- [ ] See success message
- [ ] User card now shows:
  - 🟢 "REFUNDED" badge
  - Refunded on: [current date]
  - No refund button (already refunded)

### Test 6: Block/Activate User
- [ ] Active user: see "Block User" button (red)
- [ ] Click "Block User"
- [ ] See confirmation dialog
- [ ] Confirm
- [ ] Status changes to "BLOCKED" (red badge)
- [ ] Button changes to "Activate User" (green)
- [ ] Click "Activate User"
- [ ] See confirmation
- [ ] Status back to "ACTIVE"

### Test 7: Order Management
- [ ] Orders tab shows all rental orders
- [ ] Can view order details
- [ ] Can update order status
- [ ] Status changes reflect correctly

### Test 8: Toy Management
- [ ] Toys tab shows all toys
- [ ] Can add new toy
- [ ] Can edit toy details
- [ ] Can delete toy (with confirmation)
- [ ] Changes reflect in shop immediately

## 🔄 Integration Tests

### Test 1: Complete User Journey
```
New User → Rent Toy → See Deposit → Login → Pay → 
Admin Marks Paid → User Rents Again (No Deposit) → 
User Leaves → Admin Refunds Deposit
```

### Test 2: Deposit Amount Change Mid-Flow
```
Admin sets ₹500 → New user sees ₹500 → 
Admin changes to ₹1000 → 
Another new user sees ₹1000 → 
First user still has ₹500 (unchanged)
```

### Test 3: Multiple Users
- [ ] User A: deposit paid, renting
- [ ] User B: deposit not paid, cannot rent
- [ ] User C: blocked, cannot rent
- [ ] Admin can manage all independently

## 🐛 Bug Checks

### Edge Cases
- [ ] Empty child name: validation error
- [ ] No child DOB selected: validation error
- [ ] No dates selected: button disabled
- [ ] No time slots selected: button disabled
- [ ] Invalid deposit amount in settings: validation error
- [ ] Negative deposit amount: validation error
- [ ] Network error handling: shows error message
- [ ] Database connection lost: graceful error

### UI/UX Checks
- [ ] All text is readable
- [ ] Colors are consistent
- [ ] Buttons have proper states (enabled/disabled)
- [ ] Loading indicators show during operations
- [ ] Success/error messages are clear
- [ ] Confirmation dialogs prevent accidental actions
- [ ] Navigation flows logically
- [ ] Back button works correctly

### Performance Checks
- [ ] App loads quickly
- [ ] Screen transitions are smooth
- [ ] No lag when scrolling user list
- [ ] Image loading is optimized
- [ ] No memory leaks
- [ ] Database queries are fast

## 📊 Test Results Summary

### Critical Issues Found: ___
### Medium Issues Found: ___
### Minor Issues Found: ___

### Status:
- [ ] All tests passed
- [ ] Some tests failed (documented below)
- [ ] Need fixes before production

### Notes:
```
[Add any observations, bugs, or improvements here]
```

---

## 🚀 Deployment Checklist

Before deploying to production:
- [ ] All tests passed
- [ ] Database migration successful
- [ ] No console errors
- [ ] No compile warnings
- [ ] Documentation updated
- [ ] Code reviewed
- [ ] User acceptance testing complete

---

**Test Date:** October 30, 2025  
**Tester:** [Your Name]  
**App Version:** 2.0 - Payment-Based Deposit Flow
