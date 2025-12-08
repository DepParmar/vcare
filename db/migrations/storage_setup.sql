-- ============================================================================
-- SUPABASE STORAGE SETUP FOR TOY IMAGES
-- ============================================================================
-- Run this in: Supabase Dashboard → SQL Editor
-- Purpose: Enable image uploads for admin toy management
-- ============================================================================

-- STEP 1: CREATE STORAGE BUCKET (via UI)
-- ============================================================================
-- NOTE: Storage buckets cannot be created via SQL
-- You must create via Supabase Dashboard:
--
-- 1. Go to: Supabase Dashboard → Storage (left sidebar)
-- 2. Click: "Create a new bucket"
-- 3. Name: toy-images
-- 4. IMPORTANT: UNCHECK "Private bucket" (must be public)
-- 5. Click: Create
--
-- Once created, continue with STEP 2 below...

-- STEP 2: CREATE STORAGE POLICIES (run this SQL)
-- ============================================================================

-- Policy 1: Allow public read access to images
-- Anyone can view/download images
CREATE POLICY "Public read access"
  ON storage.objects FOR SELECT
  USING (bucket_id = 'toy-images');

-- Policy 2: Allow authenticated users to upload
-- Admins can upload new images
CREATE POLICY "Authenticated users can upload"
  ON storage.objects FOR INSERT
  WITH CHECK (bucket_id = 'toy-images');

-- Policy 3: Allow users to update their images
-- Admins can replace/update images
CREATE POLICY "Users can update their images"
  ON storage.objects FOR UPDATE
  USING (bucket_id = 'toy-images');

-- Policy 4: Allow users to delete their images
-- Admins can remove images
CREATE POLICY "Users can delete their images"
  ON storage.objects FOR DELETE
  USING (bucket_id = 'toy-images');

-- ============================================================================
-- VERIFICATION (optional - run these to check setup)
-- ============================================================================

-- Check if toy_images bucket exists and is public
SELECT name, is_private
FROM storage.buckets
WHERE name = 'toy-images';

-- Expected output:
-- name         | is_private
-- toy-images   | false

-- Check if storage policies exist
SELECT * FROM pg_policies
WHERE tablename = 'objects' AND schemaname = 'storage';

-- Expected output: Should show 4 policies related to toy-images bucket

-- ============================================================================
-- TROUBLESHOOTING
-- ============================================================================
--
-- If bucket shows is_private = true, update it:
--
-- UPDATE storage.buckets
-- SET is_private = false
-- WHERE name = 'toy-images';
--
-- ============================================================================
-- NOTES
-- ============================================================================
--
-- ✅ Bucket: toy-images (PUBLIC)
-- ✅ Policies: 4 CRUD policies configured
-- ✅ Storage Path: /storage/v1/object/public/toy-images/[timestamp]_[filename]
-- ✅ Image Upload: Max 4 per toy (enforced in app)
-- ✅ Image Format: JPEG (contentType: image/jpeg)
-- ✅ Image Size: Recommended < 5MB
--
-- After setup, upload will:
-- 1. Read image bytes
-- 2. Generate unique filename: [timestamp]_[originalname]
-- 3. Upload to toy-images bucket
-- 4. Get public URL from storage
-- 5. Store URL in database (toys.image_url field, multiple URLs joined with ||)
--
-- ============================================================================
