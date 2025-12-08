## ✅ Complete Setup & Testing Checklist

### 🔴 BEFORE YOU START - Database Setup (Critical!)

- [ ] Run SQL scripts in Supabase SQL Editor (in order):
  1. `docs/create_users_table.sql` - Recreates users table
  2. `docs/fix_rental_orders_table.sql` - Fixes rental_orders with foreign keys
  3. `docs/add_rental_columns.sql` - Adds any missing columns (optional, fix_rental_orders_table.sql covers this)

- [ ] Verify PIN is set in database:
  ```sql
  SELECT * FROM app_settings WHERE id = 1;
  ```
  - If PIN is NULL: `UPDATE app_settings SET admin_pin = 1234 WHERE id = 1;`
  - If PIN has spaces: Update without spaces

- [ ] Hot restart app (full restart, not hot reload)

---

### 🔵 PHASE 1: Admin PIN Login Testing

#### Setup
- [ ] PIN is set in database (check above)
- [ ] App is running and restarted

#### Test Case 1: Correct PIN Login
```
Steps:
1. Click "Admin" or navigate to admin login
2. Open Flutter logs: flutter logs (in terminal)
3. Enter PIN (check database for value, likely "1234")
4. Click "Access Dashboard"
```

Expected Results:
- [ ] Console shows: `🔐 === LOGIN ATTEMPT ===`
- [ ] Console shows: `- enteredPin == correctPin: true`
- [ ] Console shows: `✅ PIN MATCH! Login successful`
- [ ] App navigates to admin dashboard
- [ ] No errors in console

#### Test Case 2: Incorrect PIN Login
```
Steps:
1. In admin login screen
2. Enter wrong PIN (e.g., "5555" if actual is "1234")
3. Click "Access Dashboard"
```

Expected Results:
- [ ] Console shows: `- enteredPin == correctPin: false`
- [ ] Console shows: `❌ PIN MISMATCH! Incorrect PIN`
- [ ] Error message shown: "Incorrect PIN. Please try again."
- [ ] PIN field cleared
- [ ] Stays on login screen

#### Test Case 3: Debug Output Verification
```
Steps:
1. Look at console when login attempt is made
2. Find section: 🔐 === LOGIN ATTEMPT ===
```

Expected Console Output:
```
🔐 === LOGIN ATTEMPT ===
🔑 Entered PIN: "1234" (length: 4)
🔑 Entered PIN type: String
🔍 Fetching admin PIN from database...
📊 Raw response: {admin_pin: 1234}
📊 Response type: _Map
📊 DB PIN value: 1234
📊 DB PIN type: int
✅ Converted PIN to string: "1234"
🔑 Correct PIN: "1234" (length: 4)
🔑 Correct PIN type: String
🔑 PIN comparison:
   - enteredPin.length = 4
   - correctPin.length = 4
   - enteredPin == correctPin: true
   - enteredPin.hashCode: [some number]
   - correctPin.hashCode: [same number]
   - enteredPin bytes: [49, 50, 51, 52]
   - correctPin bytes: [49, 50, 51, 52]
✅ PIN MATCH! Login successful
🔐 === END LOGIN ATTEMPT ===
```

#### Troubleshooting Admin PIN

If login fails:
- [ ] Check console for length mismatch (e.g., length 4 vs 6)
- [ ] Check bytes for hidden characters (e.g., `[32]` = space)
- [ ] If bytes don't match → Database PIN has wrong format
- [ ] Solution: `UPDATE app_settings SET admin_pin = 1234 WHERE id = 1;`
- [ ] Make sure no spaces in database value

---

### 🟢 PHASE 2: Rental Dialog Testing

#### Setup
- [ ] User logged in (phone + OTP)
- [ ] Wishlist has at least 1 toy
- [ ] App restarted

#### Test Case 1: Dialog Opens with All Fields
```
Steps:
1. Go to Wishlist screen
2. Click "Rent Now" button on a toy
```

Expected Results:
- [ ] Dialog titled: "Schedule Rental - [Toy Name]"
- [ ] Field 1 visible: "Child Name" text field
- [ ] Field 2 visible: "Phone Number" text field
- [ ] Field 3 visible: "Pickup Date & Time" (date button + time dropdown)
- [ ] Field 4 visible: "Return Date & Time" (date button + time dropdown)
- [ ] "Confirm Rental" button present and grayed out

#### Test Case 2: Validation - Child Name
```
Steps:
1. Leave Child Name empty
2. Try to fill other fields and confirm
3. Click on Child Name field to trigger validation
```

Expected Results:
- [ ] Error message: "Please enter child's name"
- [ ] Confirm button stays disabled
- [ ] Cannot submit form

#### Test Case 3: Validation - Phone Number
```
Steps:
1. Enter child name: "John"
2. Enter phone: "123" (only 3 digits)
3. Try to confirm
```

Expected Results:
- [ ] Error message: "Please enter a valid phone number"
- [ ] Confirm button stays disabled
- [ ] Cannot submit form
- [ ] Enter phone: "9876543210" (10+ digits) - error clears

#### Test Case 4: Pickup Date Selection
```
Steps:
1. Fill Child Name: "Emma"
2. Fill Phone: "9876543210"
3. Click pickup date button
```

Expected Results:
- [ ] Date picker opens
- [ ] Shows dates from tomorrow onwards
- [ ] Can select any date up to 90 days ahead
- [ ] Selected date shows in button (e.g., "Oct 30")

#### Test Case 5: Pickup Time Selection
```
Steps:
1. Pickup date selected (Oct 30)
2. Click pickup time dropdown
```

Expected Results:
- [ ] Dropdown shows 2 options:
  - "9:00 AM - 1:00 PM"
  - "3:00 PM - 5:00 PM"
- [ ] Can select either option
- [ ] Selected time shows in dropdown

#### Test Case 6: Return Date - 7 Day Maximum
```
Steps:
1. Pickup date selected: Oct 30
2. Click return date button
```

Expected Results:
- [ ] Date picker opens
- [ ] Minimum date: Oct 31 (must be after pickup)
- [ ] Maximum date: Nov 06 (exactly 7 days after Oct 30)
- [ ] Cannot select Nov 07 (date is grayed out or not shown)
- [ ] Button shows "Date (Max 7 days)" hint

#### Test Case 7: Return Date - Various Durations
```
Steps:
1. Pickup: Oct 30
2. Try different return dates:
   - Oct 31 (1 day) → Rental Duration: 2 days
   - Nov 01 (2 days) → Rental Duration: 3 days
   - Nov 06 (7 days) → Rental Duration: 8 days
```

Expected Results:
- [ ] Can select any date from Oct 31 to Nov 06
- [ ] Rental duration calculated correctly
- [ ] "Rental Duration: X days" appears in blue info box
- [ ] Each date selection updates duration

#### Test Case 8: Return Time Selection
```
Steps:
1. Return date selected (Nov 02)
2. Click return time dropdown
```

Expected Results:
- [ ] Dropdown shows same 2 options as pickup:
  - "9:00 AM - 1:00 PM"
  - "3:00 PM - 5:00 PM"
- [ ] Can select either time
- [ ] Selected time shows in dropdown

#### Test Case 9: Full Form Validation
```
Steps:
1. Fill: Child Name = "Arjun"
2. Fill: Phone = "9876543210"
3. Select: Pickup = Oct 30
4. Select: Pickup Time = "9:00 AM - 1:00 PM"
5. Select: Return = Nov 02
6. Select: Return Time = "3:00 PM - 5:00 PM"
```

Expected Results:
- [ ] All 6 fields filled
- [ ] No validation errors
- [ ] "Confirm Rental" button is ENABLED (not grayed out)
- [ ] Blue info box shows: "Rental Duration: 4 days"

#### Test Case 10: Complete Rental Creation
```
Steps:
(Continuing from Test Case 9 with all fields filled)
1. Click "Confirm Rental" button
```

Expected Results:
- [ ] Dialog closes
- [ ] Success message shown: "[Toy Name] rental request submitted!"
- [ ] Message has green/success background
- [ ] Toy removed from wishlist
- [ ] No errors in console

#### Test Case 11: View Rental in My Orders
```
Steps:
1. After confirming rental (Test Case 10)
2. Close or navigate away from wishlist
3. Click "My Orders" (history icon in top right)
```

Expected Results:
- [ ] New rental appears in list
- [ ] Shows toy name/image
- [ ] Shows pickup date: Oct 30
- [ ] Shows return date: Nov 02
- [ ] Shows status: "pending" (orange badge)
- [ ] Shows rental amount

#### Test Case 12: Multiple Rentals (3-Toy Limit)
```
Steps:
1. Confirm rental of Toy #1
2. Confirm rental of Toy #2
3. Confirm rental of Toy #3
4. Try to confirm rental of Toy #4
```

Expected Results:
- [ ] First 3 rentals succeed
- [ ] 4th attempt shows error: "You can only rent up to 3 toys at a time"
- [ ] Toy #4 not added to rentals
- [ ] Still showing 3 rentals in My Orders

#### Test Case 13: Cancel Dialog
```
Steps:
1. Open rental dialog
2. Fill some fields (not all)
3. Click "Cancel" button
```

Expected Results:
- [ ] Dialog closes without creating rental
- [ ] Back on wishlist screen
- [ ] Toy still in wishlist
- [ ] No order created

#### Test Case 14: Rental Duration Calculation
```
Test multiple date ranges:
```

| Pickup | Return | Duration | Result |
|--------|--------|----------|--------|
| Oct 30 | Oct 30 | Invalid  | ❌ Return must be after pickup |
| Oct 30 | Oct 31 | 2 days   | ✅ Shows "Rental Duration: 2 days" |
| Oct 30 | Nov 01 | 3 days   | ✅ Shows "Rental Duration: 3 days" |
| Oct 30 | Nov 06 | 8 days   | ✅ Shows "Rental Duration: 8 days" (max) |
| Oct 30 | Nov 07 | Invalid  | ❌ Can't select (exceeds 7-day max) |

---

### 🟡 PHASE 3: Integration Testing

#### Test Case 1: Complete User Journey
```
Steps:
1. Login with phone + OTP
2. Go to Shop → Add toy to wishlist
3. Go to Wishlist → Click "Rent Now"
4. Fill all fields in rental dialog
5. Confirm rental
6. View in "My Orders"
7. Switch to admin (PIN login)
8. View rental orders (admin dashboard)
9. Confirm order (if feature available)
10. Switch back to user
11. Check status in "My Orders" (should update to "confirmed")
```

Expected Results:
- [ ] All steps complete without errors
- [ ] Data flows correctly between screens
- [ ] Database updates reflected in UI
- [ ] Both user and admin can see rental

#### Test Case 2: Edge Cases
```
Scenarios to test:
```

- [ ] **Same-day considerations:** Can't select same date for return
- [ ] **Month boundaries:** Oct 30 → Nov 06 (crosses month)
- [ ] **Phone formats:** Different phone number formats accepted
- [ ] **Special characters:** Child name with special characters
- [ ] **Long names:** Very long child names (test truncation)
- [ ] **Rapid clicks:** Click buttons multiple times quickly

#### Test Case 3: Error Scenarios
```
Error cases:
```

- [ ] **Network error:** Disconnect during dialog
- [ ] **Database error:** rental_orders table missing columns
- [ ] **Missing user:** User ID doesn't exist
- [ ] **Missing toy:** Toy ID doesn't exist

Expected Result:
- [ ] User-friendly error message
- [ ] Clear indication what went wrong
- [ ] Option to retry

---

### 📊 PHASE 4: Database Verification

#### Verify Users Table
```sql
SELECT * FROM users LIMIT 1;
```
Should have columns:
- [ ] id (UUID)
- [ ] email
- [ ] full_name
- [ ] phone
- [ ] created_at
- [ ] updated_at
- [ ] ❌ NO role column
- [ ] ❌ NO accepted_disclaimer column

#### Verify App Settings Table
```sql
SELECT * FROM app_settings WHERE id = 1;
```
Should show:
- [ ] id = 1
- [ ] admin_pin = 1234 (or your chosen PIN, no spaces)

#### Verify Rental Orders Table
```sql
SELECT * FROM rental_orders LIMIT 1;
```
Should have columns:
- [ ] id (UUID)
- [ ] user_id (UUID, FK to users)
- [ ] toy_id (UUID, FK to toys)
- [ ] child_name (TEXT)
- [ ] phone (TEXT)
- [ ] rental_start_date (TIMESTAMP)
- [ ] rental_end_date (TIMESTAMP)
- [ ] pickup_time_slot (TEXT)
- [ ] child_age (INTEGER)
- [ ] total_amount (INTEGER)
- [ ] status (TEXT, default 'pending')
- [ ] created_at (TIMESTAMP)
- [ ] updated_at (TIMESTAMP)

#### Verify Toys Table
```sql
SELECT COUNT(*) FROM toys;
```
Should have:
- [ ] At least 1 toy
- [ ] id (UUID)
- [ ] name (TEXT)
- [ ] price (INTEGER)
- [ ] image_url (TEXT)

---

### 🎯 FINAL CHECKLIST - Ready for Production?

- [ ] Admin PIN login works with correct PIN
- [ ] Correct PIN debug output in console
- [ ] Incorrect PIN shows error and debug output
- [ ] Rental dialog shows all 6 fields
- [ ] Rental dialog validates all fields
- [ ] 7-day maximum enforced (can't select beyond)
- [ ] Time slots show in dropdowns
- [ ] Rental duration calculated and shown
- [ ] Rental can be confirmed
- [ ] Rental appears in My Orders
- [ ] 3-toy limit enforced
- [ ] Admin can see rental orders
- [ ] Database structure verified
- [ ] No compile errors
- [ ] No runtime errors in console
- [ ] Responsive on different screen sizes

---

### 📋 Test Results Log

Record your test results here:

| Test Case | Status | Notes |
|-----------|--------|-------|
| Admin PIN Correct | ⬜ | |
| Admin PIN Incorrect | ⬜ | |
| Debug Output Present | ⬜ | |
| Dialog Opens | ⬜ | |
| Child Name Validation | ⬜ | |
| Phone Validation | ⬜ | |
| Pickup Date Selection | ⬜ | |
| Pickup Time Selection | ⬜ | |
| Return Date 7-Day Limit | ⬜ | |
| Return Time Selection | ⬜ | |
| Full Form Validation | ⬜ | |
| Rental Creation | ⬜ | |
| My Orders Display | ⬜ | |
| 3-Toy Limit | ⬜ | |
| Cancel Dialog | ⬜ | |
| Database Verification | ⬜ | |

---

**Version:** Final Checklist
**Date:** October 29, 2025
**Status:** ✅ Ready for Testing
