# 📋 Image Upload - Setup Verification Checklist

Use this to verify everything is configured correctly for image uploads.

---

## ✅ Supabase Storage Setup

### Bucket Configuration
- [ ] Bucket name: `toy-images` exists
- [ ] Bucket is **NOT private** (is PUBLIC)
- [ ] Bucket appears in Storage list

**How to Check:**
```
Supabase Dashboard → Storage → See "toy-images" in the list
```

### Storage Policies (4 Required)
- [ ] Policy 1: "Public read access" (SELECT)
- [ ] Policy 2: "Authenticated users can upload" (INSERT)
- [ ] Policy 3: "Users can update their images" (UPDATE)
- [ ] Policy 4: "Users can delete their images" (DELETE)

**How to Check:**
```
Supabase → Storage → toy-images → Policies tab → See all 4 policies
```

---

## ✅ Flutter App Setup

### Dependencies in pubspec.yaml
- [ ] `image_picker: ^1.1.2` ← Image selection
- [ ] `flutter_image_compress: ^2.3.0` ← Compression (optional)
- [ ] `supabase_flutter: ^2.3.3` ← Supabase client
- [ ] `uuid: ^3.0.7` ← Unique file names
- [ ] `path: ^1.8.3` ← File path handling

**How to Check:**
```
Open pubspec.yaml, search for above packages
All should be listed
```

### App Rebuild
- [ ] Run `flutter clean`
- [ ] Run `flutter pub get`
- [ ] Run `flutter run` (or rebuild in IDE)

**Status:** Should see no compilation errors

---

## ✅ Code Implementation

### Repository (`supabase_toy_repository.dart`)
- [ ] `_uploadImage()` method exists and has logging
- [ ] `_uploadBytes()` method exists with enhanced errors
- [ ] Both methods show console logs (🖼️, ✅, ❌, 🔗)
- [ ] Validation for empty files exists
- [ ] File size checking exists

**How to Check:**
```
Open lib/repositories/supabase_toy_repository.dart
Search for: print('🖼️ Starting image upload
Should find multiple print() calls with emoji
```

### Add Toy Screen (`add_toy_screen.dart`)
- [ ] Max 4 images enforced
- [ ] Remove button (red X) works
- [ ] Grid layout (2 columns) displays images
- [ ] Image numbering badges (1-4) shown
- [ ] "Add Images" button only shows when < 4 images

**How to Check:**
```
Admin → Toy Management → Add Toy
Try adding 5 images, should stop at 4
```

---

## ✅ Environment Configuration

### Supabase Connection
- [ ] `.env` file exists with SUPABASE_URL
- [ ] `.env` file has SUPABASE_ANON_KEY
- [ ] `.env` file not in `.gitignore` (for local dev)

**How to Check:**
```
Root directory → See .env file
Contains: SUPABASE_URL and SUPABASE_ANON_KEY
```

### Service Locator
- [ ] ServiceLocator initialized in main.dart
- [ ] SupabaseService injected with correct project

**How to Check:**
```
lib/main.dart → Search for: ServiceLocator().initialize
Should call with SupabaseService
```

---

## ✅ Runtime Verification

### Open Admin Panel
- [ ] Click logo 5 times to see admin login
- [ ] Enter admin PIN
- [ ] Login successful

### Navigate to Add Toy
- [ ] Admin Dashboard → Toy Management tab
- [ ] Click "Add Toy" button
- [ ] Add Toy screen opens with empty form

### Test Image Upload
1. [ ] Click "Add Images" button
2. [ ] Gallery opens
3. [ ] Select an image
4. [ ] Image preview appears in grid
5. [ ] Number badge shows "1"
6. [ ] Red X button visible (for removal)

### Check Console Logs
When uploading, look for these in console:

```
🖼️ Starting image upload: [filename] (XXX bytes)
📊 Original image size: X.XX MB
💾 Generated filename: [timestamp]_[name]
✅ Upload successful: [filename]
🔗 Generated URL: https://...
```

If you see ❌ error instead:
```
❌ Upload failed: [specific error]
❌ Error: Failed to upload image bytes: [details]
```

### Complete Upload
1. [ ] Fill in toy details (name, description, price, stock)
2. [ ] Have at least 1 image
3. [ ] Click "Save"
4. [ ] Success message appears
5. [ ] Redirected to toy management
6. [ ] New toy appears in list with image

---

## ✅ Troubleshooting Verification

### Network
- [ ] Internet connection active
- [ ] Can access https://app.supabase.com/ (dashboard loads)
- [ ] Can access https://status.supabase.io/ (check for outages)

### Image File
- [ ] Image is < 10MB
- [ ] Image format is JPEG or PNG
- [ ] Image file is not corrupted
- [ ] Image path is accessible

### Permissions
- [ ] Admin user exists in database
- [ ] Admin can login with PIN
- [ ] Admin has access to toy_management_screen
- [ ] Supabase bucket allows INSERT/UPDATE/DELETE

---

## ✅ Database Verification

### Toys Table
- [ ] Table exists: `toys`
- [ ] Column exists: `image_url` (TEXT type)
- [ ] Sample toy can be inserted

**SQL Check:**
```sql
SELECT * FROM toys LIMIT 1;
-- Should show image_url column with data like:
-- https://...||https://...||https://...
```

### Storage Objects
- [ ] Objects appear in bucket
- [ ] Files are accessible via public URL

**Supabase Check:**
```
Storage → toy-images → Files tab
Should see uploaded image files with timestamps
```

---

## 📊 Quick Status Check

**Green ✅ = Ready**
- Bucket exists and is public: ✅
- 4 Policies created: ✅
- Code has logging: ✅
- Images upload successfully: ✅

**Yellow ⚠️ = Needs Setup**
- Bucket exists but is private: ⚠️ → Make public
- Missing 1-2 policies: ⚠️ → Create them
- Code missing logs: ⚠️ → Update code
- Images fail to upload: ⚠️ → Check error logs

**Red ❌ = Blocked**
- Bucket doesn't exist: ❌ → Create it
- No policies at all: ❌ → Add SQL policies
- Network down: ❌ → Check internet
- Supabase outage: ❌ → Wait for recovery

---

## 🎯 Success Criteria

✅ **You'll Know It's Working When:**

1. No error dialog when uploading
2. Console shows 🖼️, ✅, 🔗 messages
3. Image appears in grid immediately
4. "Save" button works without error
5. New toy appears in management list
6. Image URL stored in database
7. Can edit toy and see images again

---

## 📞 Quick Fixes Reference

| Issue | Fix |
|-------|-----|
| "Bucket not found" | Create toy-images bucket in Storage UI |
| "Permission denied" | Make bucket PUBLIC (uncheck private) |
| "Failed to upload" | Run storage policies SQL |
| "Empty file error" | Pick different image, not corrupted |
| "Large file" | Use image < 5MB |
| "Network error" | Check internet connection |
| "Supabase down" | Check status.supabase.io |
| "No logs showing" | App not rebuilt, run flutter clean |

---

## 📝 Documentation Reference

**For More Details, See:**
- `QUICK_FIX_IMAGE_UPLOAD.md` - 5-step quick fix
- `IMAGE_UPLOAD_TROUBLESHOOTING.md` - Full troubleshooting guide (19 sections)
- `IMAGE_UPLOAD_FIX_SUMMARY.md` - Technical summary of changes
- `storage_setup.sql` - Storage SQL configuration

---

**Last Updated:** October 29, 2025  
**Version:** 1.0  
**Status:** ✅ Complete Verification Checklist

**Next Steps:**
1. Go through checklist above
2. For each ❌, apply the fix listed
3. For each ⚠️, complete the setup
4. Once all ✅, try uploading image
5. Check console logs for success
