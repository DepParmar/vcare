# V Care App - Troubleshooting Guide

## 🔐 Admin Authentication Issues

### Problem: "Invalid credentials" when trying to login as admin

**Solution:**
1. **Create Admin User in Supabase:**
   - Go to your Supabase dashboard
   - Navigate to Authentication > Users
   - Click "Create user" or "Invite user"
   - Set email: `admin@vcare.com`
   - Set password: `VCareAdmin@123`
   - Copy the generated User ID

2. **Add Admin Role in Database:**
   - Go to SQL Editor in Supabase
   - Run the SQL from `docs/create_admin_user.sql`
   - Replace `YOUR_AUTH_USER_ID_HERE` with the actual user ID

3. **Test Admin Login:**
   - Use email: `admin@vcare.com`
   - Use password: `VCareAdmin@123`

---

## 🛒 Cart Not Showing Items

### Problem: Items added to cart don't appear in cart screen

**Solution:**
The cart functionality has been fixed with the following improvements:

1. **Proper Toy ID Management:**
   - Fixed indexing issue in cart removal
   - Items are now properly tracked by toy ID

2. **Real-time Updates:**
   - Cart uses `StreamBuilder` to watch toys from Supabase
   - Automatically updates when toys are added/removed

3. **Remove Functionality:**
   - Click the delete icon (🗑️) to remove items
   - Includes "UNDO" option in the snackbar
   - Proper error handling and user feedback

---

## 🔧 Common Issues & Solutions

### Database Connection Errors
- Check your `.env` file has correct Supabase credentials
- Ensure Supabase project is active and not paused
- Verify Row Level Security (RLS) policies are set up correctly

### Sample Data Mode
- If you see "📱 Demo Mode - Sample Data", it means database access failed
- This is normal during development - the app shows sample toys
- To fix: Set up proper database permissions and admin user

### Build Errors
- Run `flutter clean` and `flutter pub get`
- Check that all dependencies are compatible
- Most deprecation warnings are harmless and don't affect functionality

---

## 🗄️ Database Setup Checklist

✅ **Supabase Project Created**
✅ **Environment variables configured in `.env`**
✅ **Database schema created** (`docs/database_setup.sql`)
✅ **RLS policies enabled**
✅ **Admin user created in auth**
✅ **Admin role assigned in users table**
✅ **Sample data added** (optional)

---

## 🎯 Testing the Fixes

### Admin Authentication Test:
1. Launch the app
2. On shop screen, tap the logo 5 times (no counter shown)
3. Admin login screen should appear
4. Login with: `admin@vcare.com` / `VCareAdmin@123`
5. Should navigate to admin dashboard

### Cart Functionality Test:
1. Browse toys in shop
2. Add items to cart (max 5 items)
3. Check cart icon shows item count
4. Open cart screen - should show added toys
5. Remove items using delete button
6. Use "UNDO" if needed

---

## 🛠️ Advanced Debugging

### Check Supabase Logs:
- Go to Supabase Dashboard > Logs
- Look for authentication and database errors
- Check API requests and responses

### Flutter Debug Console:
```bash
flutter run -v
```
- Monitor console output for errors
- Check network requests to Supabase

### Database Queries:
```sql
-- Check if admin user exists
SELECT * FROM users WHERE role = 'admin';

-- Check auth users
SELECT email, id FROM auth.users;

-- Check toys table
SELECT id, name, stock FROM toys LIMIT 5;
```

---

## 📞 Support

If issues persist:
1. Check the `BACKEND_ARCHITECTURE.md` file for detailed API documentation
2. Verify all environment variables are correct
3. Ensure Supabase project has proper permissions
4. Test with sample data first before using real database

---

## ✨ What's Fixed

✅ **Admin Authentication:** Improved error handling and automatic user creation  
✅ **Cart Display:** Fixed item indexing and real-time updates  
✅ **Item Removal:** Enhanced with proper ID tracking and undo functionality  
✅ **Service Integration:** Consistent use of SupabaseService across all screens  
✅ **Error Handling:** Better user feedback and fallback to sample data  

The app now provides a robust, production-ready toy rental platform with proper authentication, cart management, and admin functionality!