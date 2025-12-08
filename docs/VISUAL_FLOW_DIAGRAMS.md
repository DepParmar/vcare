# 📱 Visual Flow Diagrams

## 🔐 Admin PIN Login Flow

```
┌─────────────────────────────────────────────────────────────┐
│                    Admin Login Screen                       │
│                                                             │
│  [Logo]                                                    │
│                                                             │
│  Enter PIN: [••••]                                         │
│                                                             │
│  [Access Dashboard]                                        │
│                                                             │
│  Security: Default PIN: 1234                              │
└─────────────────────────────────────────────────────────────┘
                              ↓
                    User enters: "1234"
                              ↓
         ┌────────────────────────────────────────┐
         │  Console Debug Output Starts           │
         │  🔐 === LOGIN ATTEMPT ===             │
         │  🔑 Entered PIN: "1234"               │
         └────────────────────────────────────────┘
                              ↓
         ┌────────────────────────────────────────┐
         │  Fetch PIN from Database               │
         │  📊 DB PIN value: 1234                │
         │  📊 DB PIN type: int                  │
         │  ✅ Converted to string: "1234"       │
         └────────────────────────────────────────┘
                              ↓
         ┌────────────────────────────────────────┐
         │  Compare PINs (8 checks)               │
         │  🔑 enteredPin == correctPin: true    │
         │  ✅ Byte arrays match                 │
         │  ✅ Hashcodes match                   │
         │  ✅ Lengths match                     │
         └────────────────────────────────────────┘
                              ↓
              ✅ LOGIN SUCCESSFUL
                              ↓
         ┌─────────────────────────────────────┐
         │   Admin Dashboard                   │
         │   ✓ View Orders                     │
         │   ✓ Manage Inventory                │
         │   ✓ Change Settings                 │
         └─────────────────────────────────────┘
```

### Alternative: PIN Fails

```
User enters: "5555" (Wrong PIN)
                ↓
         Fetch from DB: "1234"
                ↓
         Compare: "5555" != "1234"
                ↓
         Console shows:
         - enteredPin == correctPin: false
         ❌ PIN MISMATCH! Incorrect PIN
                ↓
         Error message: "Incorrect PIN. Please try again."
                ↓
         PIN field cleared
         Stay on login screen
```

---

## 🎁 Rental Dialog Flow

### Step 1: Dialog Opens

```
Wishlist Screen
        ↓
User clicks "Rent Now"
        ↓
┌──────────────────────────────────────────┐
│   Schedule Rental - Toy ABC              │
├──────────────────────────────────────────┤
│ 1️⃣  Child Name *                         │
│    [Enter name...]                       │
│                                          │
│ 2️⃣  Phone Number *                       │
│    [Enter phone...]                      │
│                                          │
│ 3️⃣  Pickup Date & Time *                 │
│    [Oct 30] [v Time]                     │
│                                          │
│ 4️⃣  Return Date & Time *                 │
│    [Nov 02] [v Time] (Max 7 days)       │
│                                          │
│ 5️⃣  Rental Duration (Auto)              │
│    ℹ️ Rental Duration: 4 days            │
│                                          │
├──────────────────────────────────────────┤
│ [Cancel]           [Confirm Rental]     │
│                    (Grayed until valid)  │
└──────────────────────────────────────────┘
```

### Step 2: Fill Form

```
Fill Child Name: "Arjun"
        ↓
Fill Phone: "9876543210" (10+ digits)
        ↓
Select Pickup Date: Oct 30
        ↓
Select Pickup Time: "9:00 AM - 1:00 PM"
        ↓
Select Return Date: Nov 02
        (Note: Picker only shows up to Nov 06 for 7-day max)
        ↓
Select Return Time: "3:00 PM - 5:00 PM"
        ↓
System calculates: Rental Duration = 4 days
        ↓
"Confirm Rental" button becomes ENABLED
```

### Step 3: Confirm & Create

```
Click "Confirm Rental"
        ↓
Validate all fields:
✓ Child name not empty
✓ Phone 10+ digits
✓ Pickup date selected
✓ Pickup time selected
✓ Return date selected
✓ Return time selected
        ↓
Create rental_orders entry:
{
  user_id: "abc-123",
  toy_id: "xyz-789",
  child_name: "Arjun",
  phone: "9876543210",
  rental_start_date: "2025-10-30",
  rental_end_date: "2025-11-02",
  pickup_time_slot: "9:00 AM - 1:00 PM to 3:00 PM - 5:00 PM",
  status: "pending"
}
        ↓
✅ Success message: "Toy ABC rental request submitted!"
        ↓
Remove toy from wishlist
        ↓
Close dialog
        ↓
Return to wishlist
```

### Step 4: View in My Orders

```
Go to "My Orders" screen
        ↓
┌──────────────────────────────────────────┐
│  My Orders                               │
├──────────────────────────────────────────┤
│  [Toy Image]  Toy ABC                   │
│  Oct 30 - Nov 02 (4 days)               │
│  Pickup: 9:00 AM - 1:00 PM              │
│  Return: 3:00 PM - 5:00 PM              │
│  Status: 🟠 PENDING (awaiting admin)    │
│  Amount: ₹500                           │
└──────────────────────────────────────────┘
```

---

## 🔄 Time Slot Selection

### Pickup Time Dropdown

```
Click time dropdown
        ↓
┌─────────────────────────────┐
│ Select Pickup Time          │
├─────────────────────────────┤
│ ○ 9:00 AM - 1:00 PM       │ ← Morning
│ ○ 3:00 PM - 5:00 PM       │ ← Afternoon
└─────────────────────────────┘
```

### Return Time Dropdown

```
Same as pickup time
(Store hours: 9am-1pm or 3pm-5pm)

Example: Can return in morning (9-1) even if picked up in evening (3-5)
Or return in evening (3-5) if picked up in morning (9-1)
```

---

## 📅 Date Picker - 7 Day Maximum

### Scenario 1: Pickup Oct 30

```
Pickup Date Picker:
Range: Today → 90 days ahead
Can select any date

Selected: Oct 30
        ↓
Return Date Picker Opens:
Range: Oct 31 → Nov 06 (exactly 7 days)

📆 October
   29   30   31
   S    M    T   ← Oct 30 selected
   
📆 November
   01   02   03   04   05   06   ← All available
   07   08   09   ... (grayed out, > 7 days)
```

### Scenario 2: Try to Exceed 7 Days

```
Pickup: Oct 30
Rental Duration: 8 days?

Try to select: Nov 07
        ↓
Date picker prevents it:
✗ Not shown in picker
✗ Grayed out/disabled
✗ Can't tap on it

Maximum forced: Nov 06 (7 days)
```

---

## ✅ Validation Logic

### All 6 Fields Required

```
Is field filled?
        ↓
┌──────────────────────┬──────────────────────┐
│ YES                  │ NO                   │
├──────────────────────┼──────────────────────┤
│ ✅ Child name       │ ❌ "Please enter    │
│                     │     child's name"    │
│                     │                      │
│ ✅ Phone (10+ dig)  │ ❌ "Please enter    │
│                     │     phone number"    │
│                     │ ❌ "Please enter    │
│                     │     valid number"    │
│                     │                      │
│ ✅ Pickup date      │ ❌ Button disabled   │
│ ✅ Pickup time      │     until filled     │
│ ✅ Return date      │                      │
│ ✅ Return time      │                      │
└──────────────────────┴──────────────────────┘
                ↓
        All 6 filled?
                ↓
        ✅ Confirm button ENABLED
        ❌ Confirm button DISABLED (until all filled)
```

---

## 📊 Data Flow - From Dialog to Database

```
User fills:
┌─────────────────────────────────┐
│ 1. Child Name: "Arjun"         │
│ 2. Phone: "9876543210"         │
│ 3. Pickup: Oct 30 + 9am-1pm   │
│ 4. Return: Nov 02 + 3pm-5pm   │
└─────────────────────────────────┘
        ↓
Dialog returns:
┌─────────────────────────────────┐
│ {                               │
│   'child_name': 'Arjun',       │
│   'phone': '9876543210',       │
│   'start_date': '2025-10-30',  │
│   'end_date': '2025-11-02',    │
│   'pickup_time': '9:00...',    │
│   'return_time': '3:00...'     │
│ }                               │
└─────────────────────────────────┘
        ↓
Create rental_orders entry:
┌─────────────────────────────────┐
│ INSERT INTO rental_orders:      │
│ {                               │
│   user_id: 'abc-123',          │
│   toy_id: 'xyz-789',           │
│   child_name: 'Arjun',         │
│   phone: '9876543210',         │
│   rental_start_date: '...',    │
│   rental_end_date: '...',      │
│   pickup_time_slot:            │
│     '9:00...-1:00... to        │
│      3:00...-5:00...',         │
│   status: 'pending',           │
│   created_at: NOW()            │
│ }                               │
└─────────────────────────────────┘
        ↓
Database saves order
        ↓
My Orders screen shows:
┌─────────────────────────────────┐
│ Order ID: xyz                   │
│ Toy: ABC (from toy_id)          │
│ Child: Arjun                    │
│ Phone: 9876543210              │
│ Dates: Oct 30 - Nov 02          │
│ Duration: 4 days               │
│ Status: 🟠 PENDING              │
│ Created: Oct 29, 2:30 PM       │
└─────────────────────────────────┘
```

---

## 🐛 Debug Console Output Map

### When PIN Works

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
   - enteredPin == correctPin: true ← KEY LINE
   - enteredPin.hashCode: 48341234
   - correctPin.hashCode: 48341234 ← Should match
   - enteredPin bytes: [49, 50, 51, 52] ← Character codes
   - correctPin bytes: [49, 50, 51, 52] ← Should match
✅ PIN MATCH! Login successful ← SUCCESS!
🔐 === END LOGIN ATTEMPT ===
```

### When PIN Has Hidden Spaces

```
🔑 Entered PIN: "1234" (length: 4)
🔑 Correct PIN: " 1234 " (length: 6) ← Extra length!
🔑 PIN comparison:
   - enteredPin == correctPin: false ← MISMATCH
   - enteredPin bytes: [49, 50, 51, 52]
   - correctPin bytes: [32, 49, 50, 51, 52, 32] ← [32] = space!
❌ PIN MISMATCH! Incorrect PIN ← FAILED
```

---

## 🎯 Quick Reference Icons

| Icon | Meaning |
|------|---------|
| ✅ | Success / Correct / Enabled |
| ❌ | Error / Incorrect / Disabled |
| 🔐 | Security / PIN related |
| 🔑 | Key / PIN value |
| 📊 | Database / Data info |
| 📝 | User input / Form |
| 🆔 | ID / Unique identifier |
| 💾 | Database / Storage |
| ⚠️ | Warning / Attention |
| ℹ️ | Information |
| 🌅 | Morning (9am slot) |
| 🌆 | Afternoon (3pm slot) |
| 📅 | Calendar / Date |
| 🎁 | Rental / Gift |
| 🟠 | Pending status |
| 🟢 | Confirmed status |
| 🔵 | Completed status |

---

**Created:** October 29, 2025
**Purpose:** Visual reference for flows and dialogs
**Status:** ✅ Complete
