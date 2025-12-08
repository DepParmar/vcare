## 🎯 New Rental Flow with OTP Verification as Final Step

### Overview
The rental flow has been completely reorganized so that OTP verification happens **LAST** as the final step to confirm the rental booking. If a user backs out mid-process, the rental is saved as incomplete and can be resumed from "My Orders".

---

## 📊 New Flow Architecture

### **Step-by-Step Process:**

```
1. User clicks "Rent Now" on a toy (Shop or Wishlist)
   ↓
2. Stock check
   - If out of stock → Show message, exit
   - If in stock → Continue
   ↓
3. ⏰ SHOW RENTAL DATE/TIME PICKER DIALOG
   - Child name input
   - Phone number input
   - Pickup date & time slot selection (9am-1pm or 3pm-5pm)
   - Return date & time selection (max 7 days from pickup)
   - Validation and confirm
   ↓
4. 📱 CHECK IF USER IS LOGGED IN
   - If YES → Skip to step 6
   - If NO → Go to step 5
   ↓
5. ✅ PHONE AUTHENTICATION SCREEN (OTP Verification)
   a) Send OTP to phone number from dialog
   b) User enters 6-digit code
   c) **✨ FINAL STEP: Create rental order in database AFTER OTP verified**
   d) Set user session
   e) Return success → Go to step 8
   ↓
6. 👤 (If already logged in) Skip OTP, continue with already stored rental details
   ↓
7. 🎲 CHECK 3-TOY LIMIT
   - User can only rent 3 toys at a time
   - If at limit → Show message, exit
   - If under limit → Continue
   ↓
8. ✅ RENTAL CREATED SUCCESSFULLY
   - Show success dialog with toy name
   - Rental status = 'pending' (awaiting payment at pickup)
   - User redirected to My Orders or Shop
```

---

## 🔄 User Backs Out During Rental (NEW!)

### **If user navigates back from Phone Auth Screen:**

```
User backs out (presses back, closes dialog, etc.)
   ↓
Rental details are already collected from step 3
   ↓
**However, OTP not verified yet**
   ↓
⚠️ In My Orders screen:
   - "PENDING RENTALS" section appears at top with orange alert
   - Shows: Toy name, child name, rental dates, amount
   - Button: "Complete with OTP"
   ↓
User can click "Complete with OTP" anytime to:
   - Resume phone verification
   - Complete the rental booking
```

---

## 📂 Code Changes

### **1. shop_screen.dart (_rentNow function)**
- **Before:** Dialog → Login → Create rental → Success
- **After:** Dialog → Login+OTP → Rental created inside OTP success → Success
- Now passes `rentalDetails`, `toyId`, and `toyPrice` to PhoneAuthScreen

```dart
// Pass rental data to phone auth
final res = await Navigator.push<Map<String, dynamic>?>(
  context,
  MaterialPageRoute(
    builder: (_) => PhoneAuthScreen(
      returnToCaller: true,
      rentalDetails: rentalDetails,  // NEW!
      toyId: toy.id,                 // NEW!
      toyPrice: toy.price,           // NEW!
    ),
  ),
);

// Check result
if (res == null || res['success'] != true) {
  // Rental not created, but details saved
  // Show: "Rental details saved. Complete from My Orders."
  return;
}
```

### **2. phone_auth_screen.dart**
**New Parameters:**
```dart
class PhoneAuthScreen extends StatefulWidget {
  final bool returnToCaller;
  final Map<String, dynamic>? rentalDetails;  // NEW!
  final String? toyId;                        // NEW!
  final double? toyPrice;                     // NEW!
  ...
}
```

**Updated _verifyOtp():**
- Creates rental order **AFTER** OTP verification
- Checks 3-toy limit before creation
- Returns `{'success': true, 'userId': userId, 'rentalCreated': rentalCreated}`

```dart
if (isValid) {
  // 1. Create/verify user
  final userId = await _createOrGetUser(phoneEmail);
  
  // 2. Set session
  sessionModel.setUser(...);
  
  // 3. ✨ CREATE RENTAL ORDER (NEW!)
  if (widget.rentalDetails != null && widget.toyId != null) {
    await _supabaseService.client.from('rental_orders').insert({
      'user_id': userId,
      'toy_id': widget.toyId,
      'child_name': widget.rentalDetails!['child_name'],
      'phone': widget.rentalDetails!['phone'],
      'rental_start_date': widget.rentalDetails!['start_date'],
      'rental_end_date': widget.rentalDetails!['end_date'],
      'pickup_time_slot': '...',
      'total_amount': widget.toyPrice,
      'status': 'pending',
    });
  }
  
  // 4. Return success
  Navigator.pop(context, {'success': true, ...});
}
```

### **3. my_orders_screen.dart**
**New Features:**
- Added `_fetchIncompleteRentals()` method
- Added `_buildIncompleteRentalCard()` UI
- Build method now shows 2 sections:
  1. ⚠️ **INCOMPLETE RENTALS** (with alert) at top
  2. ✅ **COMPLETED RENTALS** below

**Incomplete Rental Card Shows:**
- Orange alert border
- Warning icon with count
- Toy details (name, image, child name, dates, price)
- "Complete with OTP" button
- Clicking button shows confirmation dialog

```dart
// New section in build()
FutureBuilder<List<Map<String, dynamic>>>(
  future: _fetchIncompleteRentals(userId),
  builder: (context, incompleteSnapshot) {
    if (incompleteSnapshot.hasData && incompleteSnapshot.data!.isNotEmpty) {
      // Show orange alert with incomplete rentals
      // Each rental has "Complete with OTP" button
    }
  }
)
```

---

## 🗄️ Database Changes Required

### **Update rental_orders status enum:**

If using PostgreSQL ENUM:
```sql
ALTER TYPE rental_status ADD VALUE 'incomplete' BEFORE 'pending';
```

If using VARCHAR/TEXT:
```sql
-- No changes needed, app handles 'incomplete' as string
```

### **Rental Status Values:**
- `'incomplete'` - Rental dialog shown, awaiting OTP verification
- `'pending'` - OTP verified, awaiting payment at pickup
- `'confirmed'` - Payment received, toy ready for pickup
- `'completed'` - Toy returned
- `'cancelled'` - Rental cancelled

---

## 🧪 Testing Checklist

### **Test 1: Complete Rental Flow**
- [ ] Click "Rent Now" on toy
- [ ] Fill in rental dialog (name, phone, dates)
- [ ] Verify dialog shows only valid dates (7-day max)
- [ ] Proceed to phone auth
- [ ] Enter phone number and child name
- [ ] Receive and enter OTP
- [ ] Verify rental created in My Orders with 'pending' status
- [ ] Check rental has all correct details (dates, times, child name)

### **Test 2: Back Out Mid-Process**
- [ ] Click "Rent Now" on toy
- [ ] Fill rental dialog
- [ ] On phone auth screen, press back button (don't verify OTP)
- [ ] Return to shop
- [ ] Go to "My Orders"
- [ ] ⚠️ Orange alert should show "1 Pending Rental"
- [ ] Incomplete rental should show with toy details
- [ ] "Complete with OTP" button should be visible

### **Test 3: Resume Incomplete Rental**
- [ ] From My Orders, see incomplete rental
- [ ] Click "Complete with OTP"
- [ ] Should show confirmation dialog
- [ ] Proceed → Should show phone auth screen
- [ ] Complete OTP verification
- [ ] Rental should now move to confirmed status
- [ ] Should no longer appear in "Pending Rentals" section

### **Test 4: 3-Toy Limit**
- [ ] Create 3 rentals successfully
- [ ] Try to create a 4th → Should show error "You can only rent up to 3 toys at a time"
- [ ] Cancel one rental
- [ ] Try to create new rental → Should succeed

### **Test 5: 7-Day Limit**
- [ ] Click "Rent Now"
- [ ] Select pickup date as today
- [ ] Return date picker should NOT show dates beyond 7 days
- [ ] Today + 7 days should be the maximum selectable

### **Test 6: OTP Validation**
- [ ] Enter wrong OTP → Should show error
- [ ] Try empty OTP → Should show error
- [ ] Enter correct OTP → Should succeed and create rental

### **Test 7: Already Logged In User**
- [ ] Login first (complete a rental with OTP)
- [ ] Click "Rent Now" on a new toy
- [ ] Select rental dates
- [ ] Should skip phone auth (already logged in)
- [ ] Rental should create immediately (no OTP needed)

---

## 🎯 Key Improvements

1. ✅ **Better UX** - Users select dates/times BEFORE committing to OTP flow
2. ✅ **Recovery** - No lost data if user backs out; can resume anytime
3. ✅ **Audit Trail** - 'incomplete' status tracks where users drop off
4. ✅ **Validation** - OTP verified before rental commits to database
5. ✅ **Clarity** - "My Orders" clearly shows what needs attention

---

## ⚠️ Important Notes

1. **Database Migration:** Must run the SQL to add 'incomplete' status if using ENUM
2. **Session Persistence:** User session only set AFTER successful OTP verification
3. **Alert Display:** Orange alert only shows if incomplete rentals exist
4. **Time Zone:** Ensure dates are in user's local time zone
5. **Stock Checking:** Performed at start of flow, not re-checked before rental creation

---

## 📱 Phone Auth Screen Return Values

**Old:** `Navigator.pop(context, true)` - Boolean only

**New:** `Navigator.pop(context, {success: true/false, ...})` - Map with details
- `success`: Boolean indicating OTP verification success
- `userId`: UUID of verified user
- `rentalCreated`: Boolean indicating if rental order was created

---

## 🔗 Related Files

- `lib/screens/user/shop_screen.dart` - Updated _rentNow function
- `lib/screens/user/phone_auth_screen.dart` - Added rental creation after OTP
- `lib/screens/user/my_orders_screen.dart` - Added incomplete rentals section
- `lib/screens/user/wishlist_screen.dart` - Uses same RentalDateTimeDialog
- `docs/add_incomplete_status_to_rental_orders.sql` - Database migration
