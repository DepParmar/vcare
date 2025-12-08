# V Care - Twilio SMS & Admin PIN Setup Guide

**Date:** October 28, 2025  
**Version:** 1.0.0

---

## 🎉 What's New

### ✅ Admin PIN Protection
- Admin panel now requires a PIN to access
- PIN can be customized via `.env` file
- Default PIN: `1234`

### ✅ Twilio SMS OTP Integration
- Real SMS OTP instead of email-based OTP
- Professional user experience
- Support for Indian phone numbers (+91)

---

## 🚀 Quick Start

### 1. Update `.env` File

Your `.env` file now includes these new variables:

```env
# Twilio Configuration
TWILIO_ACCOUNT_SID="YOUR_TWILIO_ACCOUNT_SID"
TWILIO_AUTH_TOKEN="YOUR_TWILIO_AUTH_TOKEN"
TWILIO_PHONE_NUMBER="+1234567890"

# Admin Configuration
ADMIN_PIN="1234"
```

### 2. Get Twilio Credentials

#### Step 1: Create Twilio Account
1. Go to https://www.twilio.com/
2. Click "Sign Up" or "Try Twilio Free"
3. Complete registration (you get $15 free credit)
4. Verify your email and phone number

#### Step 2: Get Your Credentials
1. Login to Twilio Console: https://www.twilio.com/console
2. From the Dashboard, copy:
   - **Account SID** → Paste in `TWILIO_ACCOUNT_SID`
   - **Auth Token** → Paste in `TWILIO_AUTH_TOKEN`

#### Step 3: Get a Phone Number
1. In Twilio Console, go to **Phone Numbers** → **Manage** → **Buy a number**
2. Select country (India or your target country)
3. Check "SMS" capability
4. Purchase the number (free with trial credit)
5. Copy the phone number (format: `+12345678901`) → Paste in `TWILIO_PHONE_NUMBER`

#### Step 4: Update `.env` File
```env
TWILIO_ACCOUNT_SID="ACxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
TWILIO_AUTH_TOKEN="your_auth_token_here"
TWILIO_PHONE_NUMBER="+12015551234"
ADMIN_PIN="1234"
```

---

## 🔧 Configuration

### Admin PIN Configuration

**Change the Admin PIN:**
1. Open `.env` file
2. Update `ADMIN_PIN` value
3. Save the file
4. Restart the app

**Recommended PIN:**
- Use 4-6 digits
- Don't use obvious patterns (1234, 0000, 1111)
- For production: Use strong PIN like `8429` or `7351`

```env
ADMIN_PIN="8429"  # Change this to your secure PIN
```

---

## 📱 How It Works

### User Phone Authentication Flow

1. **User enters child name + phone number**
   - Phone number validated (10 digits)
   - Child name required

2. **Click "Send Verification Code"**
   - Twilio sends SMS to user's phone
   - OTP: 6-digit random code
   - Valid for 10 minutes
   - 60-second resend timer starts

3. **User enters OTP from SMS**
   - OTP verified with Twilio service
   - If valid: User authenticated
   - User record created in database
   - Redirected to shop screen

4. **Resend OTP**
   - After 60 seconds, "Resend Code" button appears
   - Sends new OTP to same phone number
   - Timer restarts

### Admin Access Flow

1. **Click "Admin Portal" on splash screen**
2. **Enter Admin PIN**
   - PIN field (4-6 digits)
   - Shows/hides PIN (eye icon)
   - Reads PIN from `.env` file

3. **Verify PIN**
   - If correct: Access admin dashboard
   - If incorrect: Error message, try again
   - No attempt limit (can try multiple times)

---

## 🧪 Testing

### Test Without Twilio (Development Mode)

If Twilio credentials are not configured, the app runs in **Test Mode**:

**Behavior:**
- OTP is generated but not sent via SMS
- OTP is printed to console/debug output
- Check Flutter console for: `📱 Test Mode - OTP for 9876543210: 123456`
- Enter the OTP from console to verify

**To Enable Test Mode:**
```env
# Leave these empty or with placeholder values
TWILIO_ACCOUNT_SID=""
TWILIO_AUTH_TOKEN=""
TWILIO_PHONE_NUMBER=""
```

### Test With Twilio (Production Mode)

**Requirements:**
- Valid Twilio Account SID
- Valid Twilio Auth Token
- Verified Twilio Phone Number

**Testing Steps:**
1. Enter your real phone number
2. Click "Send Verification Code"
3. Check your SMS inbox
4. Enter the 6-digit OTP
5. Verify successful authentication

**Twilio Trial Account Limitations:**
- Can only send SMS to verified phone numbers
- To verify a phone number: Twilio Console → Phone Numbers → Verified Caller IDs
- Add your phone number for testing
- For production: Upgrade Twilio account

---

## 💰 Twilio Pricing

### Free Trial
- **$15 free credit** on signup
- Can send ~500 SMS messages
- Perfect for development/testing

### SMS Pricing (After Trial)
- **India:** ~₹0.35 per SMS ($0.0042 USD)
- **USA:** $0.0079 per SMS
- **Other countries:** Varies by region

### Cost Estimate for Your App
- 1000 users/month = ~₹350 ($4.20 USD)
- 10,000 users/month = ~₹3,500 ($42 USD)

**Learn more:** https://www.twilio.com/sms/pricing

---

## 🔒 Security Best Practices

### Admin PIN
✅ **DO:**
- Store PIN in `.env` file (not in code)
- Use strong, random 4-6 digit PIN
- Change default PIN before production
- Keep `.env` file private (add to `.gitignore`)

❌ **DON'T:**
- Hardcode PIN in source code
- Use obvious PINs (1234, 0000)
- Share PIN publicly
- Commit `.env` file to Git

### Twilio Credentials
✅ **DO:**
- Store credentials in `.env` file
- Keep Auth Token secret
- Rotate credentials periodically
- Use different credentials for dev/prod

❌ **DON'T:**
- Hardcode credentials in source code
- Share credentials publicly
- Commit credentials to Git
- Use same credentials across projects

---

## 🛠️ Troubleshooting

### Issue: "OTP not received"

**Possible Causes:**
1. **Twilio Trial Account Limitation**
   - **Solution:** Add phone number to "Verified Caller IDs" in Twilio Console
   - Or upgrade to paid account

2. **Wrong Phone Number Format**
   - **Solution:** Ensure 10-digit number without +91
   - App automatically adds +91 prefix

3. **Invalid Twilio Credentials**
   - **Solution:** Double-check Account SID and Auth Token
   - Verify they're copied correctly from Twilio Console

4. **Twilio Phone Number Not SMS-Capable**
   - **Solution:** Check phone number has "SMS" capability in Twilio Console

### Issue: "Admin PIN not working"

**Possible Causes:**
1. **.env file not loaded**
   - **Solution:** Ensure `.env` file is in project root
   - Add `.env` to `pubspec.yaml` assets
   - Restart app after changing `.env`

2. **Wrong PIN format**
   - **Solution:** Use digits only (no spaces, letters)
   - 4-6 digits recommended

3. **App not reading updated PIN**
   - **Solution:** Hot restart (not hot reload)
   - Run `flutter clean && flutter pub get && flutter run`

### Issue: "Test Mode OTP not showing"

**Possible Causes:**
1. **Console not visible**
   - **Solution:** Check Flutter debug console
   - Look for: `📱 Test Mode - OTP for...`

2. **Running in release mode**
   - **Solution:** Run in debug mode: `flutter run`
   - Print statements only work in debug mode

---

## 📋 Deployment Checklist

### Before Going Live:

- [ ] **Update Admin PIN**
  ```env
  ADMIN_PIN="YOUR_SECURE_PIN_HERE"
  ```

- [ ] **Configure Twilio** (Production Credentials)
  ```env
  TWILIO_ACCOUNT_SID="ACxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
  TWILIO_AUTH_TOKEN="your_production_auth_token"
  TWILIO_PHONE_NUMBER="+1234567890"
  ```

- [ ] **Upgrade Twilio Account** (Remove trial limitations)
  - Go to Twilio Console → Billing
  - Add payment method
  - Upgrade account
  - Now can send SMS to any phone number

- [ ] **Test SMS Delivery**
  - Test with 3-5 different phone numbers
  - Verify SMS received within 30 seconds
  - Check OTP verification works

- [ ] **Test Admin Access**
  - Verify PIN protection works
  - Test incorrect PIN handling
  - Ensure PIN is not visible in logs

- [ ] **Security Review**
  - Confirm `.env` not committed to Git
  - Verify credentials are secure
  - Check no hardcoded secrets in code

- [ ] **Create `.env.example`** (Template without secrets)
  ```env
  SUPABASE_URL="YOUR_SUPABASE_URL"
  SUPABASE_ANON_KEY="YOUR_SUPABASE_ANON_KEY"
  TWILIO_ACCOUNT_SID="YOUR_TWILIO_ACCOUNT_SID"
  TWILIO_AUTH_TOKEN="YOUR_TWILIO_AUTH_TOKEN"
  TWILIO_PHONE_NUMBER="+1234567890"
  ADMIN_PIN="1234"
  ```

---

## 📦 Files Modified

### New Files:
- `lib/services/twilio_service.dart` - Twilio SMS integration

### Modified Files:
- `lib/screens/admin/admin_login_screen.dart` - Added PIN authentication
- `lib/screens/user/phone_auth_screen.dart` - Integrated Twilio SMS OTP
- `.env` - Added Twilio and Admin PIN configuration
- `pubspec.yaml` - Added `http` package dependency

---

## 🔗 Useful Links

- **Twilio Console:** https://www.twilio.com/console
- **Twilio SMS Pricing:** https://www.twilio.com/sms/pricing
- **Twilio Phone Numbers:** https://www.twilio.com/console/phone-numbers
- **Twilio Docs:** https://www.twilio.com/docs/sms
- **Twilio Support:** https://support.twilio.com

---

## 📞 Support

### Twilio Issues
- **Documentation:** https://www.twilio.com/docs
- **Support:** https://support.twilio.com
- **Community:** https://www.twilio.com/community

### App Issues
- Review `TESTING_CHECKLIST_AND_BUGS.md`
- Check Flutter console for errors
- Verify `.env` configuration

---

## 🎓 Alternative SMS Services

If Twilio doesn't work for your region, consider:

1. **AWS SNS (Amazon)**
   - Good for AWS users
   - Pricing: ~$0.00645/SMS

2. **Firebase Cloud Messaging**
   - Free SMS verification
   - Integrated with Firebase Auth

3. **MSG91 (India-focused)**
   - Good for Indian SMS
   - Competitive pricing

4. **Vonage (formerly Nexmo)**
   - Similar to Twilio
   - Global coverage

---

**End of Guide**

🎉 Your app now has professional SMS OTP and secure admin access!
