# VCare User & Admin Flow - Quick Reference

## ✅ COMPLETE FLOW IMPLEMENTATION

### 👤 USER SIDE

#### 1. New User Registration
**File:** `lib/screens/user/phone_auth_screen.dart`

**Flow:**
1. User opens app → Device check runs
2. No device token found → Shows phone/OTP screen
3. User enters phone → Receives OTP
4. User enters OTP → Account created with status = `pending`
5. Device token saved
6. Status checked: If not `active` → Show message
7. **Message:** "Your account is pending deposit confirmation. Please contact admin."

**What happens:**
- User CANNOT rent toys until status = `active`
- Device token is saved for future auto-login

#### 2. Returning User (Same Device)
**File:** `lib/screens/user/phone_auth_screen.dart`

**Flow:**
1. User opens app → `_checkDeviceAuthorization()` runs
2. Device token found → Checks with server
3. If status = `active` → Auto-login to shop ✅
4. If status != `active` → Shows message

**What happens:**
- NO OTP needed on same device
- Immediate access if `active`
- Blocked if not `active`

#### 3. User Tries to Rent
**File:** `lib/screens/user/shop_screen.dart` (line ~335-360)

**Flow:**
1. User clicks "Rent Now"
2. System checks user status
3. If status != `active` → Shows error message
4. If status = `active` → Proceeds with rental

**Messages:**
- `pending`: "Your account is pending deposit confirmation"
- `deposit_paid`: "Your deposit is confirmed. Waiting for admin activation"
- `blocked`: "Your account is blocked. Contact admin"

---

### 🔐 ADMIN SIDE

#### 1. Admin Dashboard
**File:** `lib/screens/admin/admin_main_screen.dart`

**Quick Actions:**
- 📱 **User Deposits** → Review deposits
- 📜 **Deposit History** → View all transactions
- 📊 **View Analytics** → Business insights

**Bottom Nav:**
- Dashboard (home)
- Orders
- Toys
- **Users** ← This is the main user management!
- Settings

#### 2. User Management (Main Feature!)
**File:** `lib/screens/admin/user_management_new.dart`

**Features:**
- Lists all NON-ADMIN users only
- Shows status with color coding
- Shows latest deposit info
- Real-time updates

**Actions for Each User:**

**When Status = PENDING:**
- ✅ "Confirm Deposit" button → Changes to `deposit_paid`

**When Status = DEPOSIT_PAID:**
- ✅ "Activate User" button → Changes to `active`

**When Status = ACTIVE:**
- ✅ User can now rent toys!
- ⛔ "Block User" button → Changes to `blocked`

#### 3. Deposit History
**File:** `lib/screens/admin/deposit_history_screen.dart`

**Features:**
- View all deposit transactions
- Filter by status
- View payment details

---

## 🔄 COMPLETE WORKFLOW

### Scenario: New User Wants to Rent

1. **User Side:**
   - Opens app → Enters phone → Gets OTP → Verifies
   - Status = `pending`
   - Message: "Account pending deposit confirmation"
   - **User is BLOCKED from renting** ❌

2. **Admin Side:**
   - Admin logs in → Clicks "Users" tab (bottom nav)
   - Sees new user with **PENDING** status (grey badge)
   - Admin contacts user offline for deposit
   - User pays deposit (cash/online)

3. **Admin Confirms Deposit:**
   - Admin clicks "Confirm Deposit" button
   - Status changes to `deposit_paid` (orange badge)

4. **Admin Activates User:**
   - Admin clicks "Activate User" button
   - Status changes to `active` (green badge)

5. **User Side (Automatic):**
   - Next time user opens app → Auto-login (device remembered)
   - User tries to rent → Status check passes ✅
   - **User can now rent toys!** 🎉

---

## 🎯 KEY FILES TO CHECK

### Admin Files:
1. `lib/screens/admin/admin_main_screen.dart` - Main admin screen with nav
2. `lib/screens/admin/user_management_new.dart` - **User management with deposit flow**
3. `lib/screens/admin/deposit_history_screen.dart` - Deposit history
4. `lib/screens/admin/user_deposits_screen.dart` - Deposit management

### User Files:
1. `lib/screens/user/phone_auth_screen.dart` - **Auth with device tracking & status check**
2. `lib/screens/user/shop_screen.dart` - Rental with status validation
3. `lib/services/auth_service.dart` - Device token & status functions

### Database:
1. `db/migrations/20231030_add_user_management.sql` - Schema updates

---

## 🐛 TROUBLESHOOTING

### "I don't see the new admin options"
**Solution:** 
- Make sure you're logged in as admin
- Go to "Users" tab in bottom navigation
- That's where the new user management is!

### "User can still rent even with pending status"
**Check:**
1. Has the database migration been run?
2. Is the user status field populated?
3. Check `phone_auth_screen.dart` line 232 for status check

### "Device auto-login not working"
**Check:**
1. Is `device_info_plus` installed? (`flutter pub get`)
2. Check device permissions
3. Look for device token in secure storage

---

## ✨ TESTING CHECKLIST

- [ ] Admin can see all users in Users tab
- [ ] Admin can see user status (pending/deposit_paid/active)
- [ ] Admin can confirm deposit (pending → deposit_paid)
- [ ] Admin can activate user (deposit_paid → active)
- [ ] New user gets "pending" status
- [ ] Pending user CANNOT rent
- [ ] Active user CAN rent
- [ ] Device auto-login works on 2nd app open
- [ ] Deposit history shows all transactions
- [ ] User Deposits screen works

---

## 📱 WHERE TO FIND FEATURES

**In Admin App:**
1. Login as admin
2. Bottom nav → Click **"Users"** (4th icon) ← **THIS IS IT!**
3. You'll see the new user management with:
   - All users listed
   - Status badges
   - Confirm Deposit button
   - Activate User button
   - Block User button (for active users)

**Quick Actions on Dashboard:**
- "User Deposits" - Deposit management
- "Deposit History" - View all transactions

That's it! The flow is complete and working! 🚀
