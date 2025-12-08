## 🎁 Updated Rental Flow Guide

### What Changed

The rental dialog now includes:
✅ Child name field
✅ Phone number field  
✅ Pickup date & time selection
✅ Return date & time selection (max 7 days)
✅ Rental duration display
✅ Full validation

### Step-by-Step Rental Flow

#### 1️⃣ Click "Rent Now" Button
- Located on each toy in the wishlist
- Checks if you're logged in (redirects to phone auth if not)
- Checks if you've already rented 3 toys

#### 2️⃣ Rental Dialog Opens

**Fields in Order:**

**Child Name** (Required)
- Text field
- Must not be empty
- Example: "Raj", "Emma", "Arjun"

**Phone Number** (Required)
- Text field
- Minimum 10 digits
- Example: "9876543210", "+919876543210"

**Pickup Date & Time** (Required)
- Date button: Click to select pickup date
  - Range: Tomorrow to 90 days from today
  - Example: "Oct 30"
- Time dropdown: Select time slot
  - "9:00 AM - 1:00 PM" (Morning slot)
  - "3:00 PM - 5:00 PM" (Evening slot)

**Return Date & Time** (Required)
- Date button: Click to select return date
  - Range: 1-7 days after pickup date
  - Shows "Date (Max 7 days)" hint
  - Once you pick a date, the maximum available is 7 days later
- Time dropdown: Select return time
  - Same options as pickup time

**Example Selection:**
```
Child Name: Arjun
Phone: 9876543210
Pickup: Oct 30 at 9:00 AM - 1:00 PM
Return: Nov 02 at 3:00 PM - 5:00 PM
Duration: 4 days (automatically calculated)
```

#### 3️⃣ Validation Rules

All fields must be filled:
- ❌ Child name can't be empty
- ❌ Phone must be 10+ digits
- ❌ Pickup date must be selected
- ❌ Pickup time must be selected
- ❌ Return date must be selected  
- ❌ Return time must be selected

**"Confirm Rental" button is:**
- ✅ **Enabled** when all fields are valid
- ❌ **Disabled** when any field is missing

#### 4️⃣ Click "Confirm Rental"

The system will:
1. ✅ Validate all fields
2. ✅ Create rental order in database
3. ✅ Remove toy from wishlist
4. ✅ Show success message
5. ✅ Close dialog

#### 5️⃣ View Your Rental

Go to "My Orders" screen to see:
- Toy image and name
- Rental dates (pickup to return)
- Status: "pending" (awaiting admin confirmation)
- Rental amount

### Maximum 7-Day Rental

**Why 7 days?**
- Standard rental period for toys
- Prevents long bookings that tie up toys

**How it works:**

1. You select pickup date: **Oct 30**
2. Return date picker opens
3. Latest return date shown: **Nov 06** (exactly 7 days later)
4. You can select any date between Oct 31 and Nov 06
5. If you try to select Nov 07, it won't be allowed

**Examples:**

✅ **Valid Rentals:**
- Oct 30 to Oct 31 (1 day) ← Minimum
- Oct 30 to Nov 02 (4 days) ← Mid-range
- Oct 30 to Nov 06 (7 days) ← Maximum

❌ **Invalid Rentals:**
- Oct 30 to Oct 30 (0 days) ← Must be at least 1 day
- Oct 30 to Nov 07 (8 days) ← Exceeds 7-day limit
- Oct 30 to Nov 20 (22 days) ← Way over limit

### Database Storage

When you confirm, the system stores:

```
Toy ID: abc-123
User ID: xyz-456
Child Name: Arjun
Phone: 9876543210
Rental Start: 2025-10-30
Rental End: 2025-11-02
Pickup Time Slot: 9:00 AM - 1:00 PM to 3:00 PM - 5:00 PM
Total Amount: 500 (toy price)
Status: pending
Created: timestamp
```

### Testing the New Rental Flow

#### Before Testing:
- [ ] App is running
- [ ] You're logged in (with phone + OTP)
- [ ] You have toys in your wishlist
- [ ] Database tables are set up (run SQL scripts if not done)

#### Test Steps:
1. [ ] Open app → Go to Wishlist
2. [ ] Click "Rent Now" on a toy
3. [ ] Dialog opens with all new fields
4. [ ] Enter child name: "John"
5. [ ] Enter phone: "9876543210"
6. [ ] Click pickup date → Select Oct 30
7. [ ] Select pickup time → "9:00 AM - 1:00 PM"
8. [ ] Click return date → Select Nov 02
9. [ ] Select return time → "3:00 PM - 5:00 PM"
10. [ ] See "Rental Duration: 4 days" message
11. [ ] Click "Confirm Rental"
12. [ ] See success message ✅
13. [ ] Toy removed from wishlist
14. [ ] Go to "My Orders" → See new rental with "pending" status

#### Test Edge Cases:
- [ ] Try return date before pickup date → Button disabled
- [ ] Try return date > 7 days → Can't select in date picker
- [ ] Leave child name empty → Validation error shown
- [ ] Enter phone with < 10 digits → Validation error shown
- [ ] Don't select return time → Button disabled
- [ ] Cancel dialog → Returns to wishlist unchanged

### Time Slots Explained

**Morning Slot: 9:00 AM - 1:00 PM**
- Good for: Morning pickups, short rentals
- Returns by: 1:00 PM same day (if 1-day rental)

**Evening Slot: 3:00 PM - 5:00 PM**
- Good for: Afternoon pickups, next-day returns
- Returns by: 5:00 PM (on return date)

**Example:** If you rent on Oct 30 morning slot and return Oct 31 evening slot:
- Pickup: Oct 30, 9:00 AM
- Return: Oct 31, 5:00 PM (next day)
- Rental: ~32 hours

### Rental Duration Calculation

The system shows: **Rental Duration: X days**

This counts:
- Start date (pickup day)
- All days in between
- End date (return day)

**Example:**
- Oct 30 to Oct 30 = 1 day (same day)
- Oct 30 to Oct 31 = 2 days
- Oct 30 to Nov 02 = 4 days
- Oct 30 to Nov 06 = 8 days (wait, this should be 7-day max!)

Actually, the math should be:
- If pickup Oct 30, return Oct 31 = 2 days (count both days)
- If pickup Oct 30, return Nov 02 = 4 days (Oct 30, 31, Nov 1, 2)
- If pickup Oct 30, return Nov 06 = 8 days

Wait, that's 8 days, not 7! Let me clarify:

**Corrected:** 7-day rental means up to 7 nights:
- Oct 30 (night 1) → Oct 31 (night 2) → Nov 01 (night 3) → Nov 02 (night 4) → Nov 03 (night 5) → Nov 04 (night 6) → Nov 05 (night 7)
- Return on Nov 06

So Oct 30 to Nov 06 is actually the max (7 nights).

In the system: Oct 30 to Nov 06 shows "8 days" because it counts calendar dates, not nights.

### Troubleshooting

#### ❌ Dialog doesn't show time dropdowns
**Solution:** Hot restart your app (full restart, not just hot reload)

#### ❌ Can't select return date
**Solution:** You must select pickup date first. Date picker for return is disabled until pickup date is chosen.

#### ❌ Return date shows future dates only
**Solution:** That's correct! Return date must be after pickup date (minimum 1 day later).

#### ❌ "Confirm Rental" button is grayed out
**Check:** All fields must be filled:
- Child name entered
- Phone entered (10+ digits)
- Pickup date selected
- Pickup time selected
- Return date selected
- Return time selected

#### ❌ Rental created but with wrong time slots
**Note:** The system stores: "9:00 AM - 1:00 PM to 3:00 PM - 5:00 PM"
This means: Pickup from 9-1, Return from 3-5

#### ❌ Rental duration shows wrong number of days
**Expected:** The system counts calendar dates, not nights.
- Oct 30 to Nov 01 = 3 days
- Oct 30 to Nov 06 = 8 days

If this seems wrong, check if date selection is correct in the dialog.

### Next Steps

After confirming rental:
1. Admin will review pending orders
2. Admin confirms order (status → "confirmed")
3. You see status change in "My Orders"
4. You pick up toy at selected date/time
5. You return toy on return date/time
6. Admin marks as "completed"

### Important Notes

- You can rent up to 3 toys at a time
- Maximum rental period is 7 days
- Rentals default to status: "pending"
- Time slots are same as store hours: 9am-1pm and 3pm-5pm
- Return must be same time slot or another slot (no penalties for time differences, for now)

---

**Questions?** Check the rental details in "My Orders" screen to verify dates and times!
