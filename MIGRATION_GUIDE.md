# Firebase to Supabase Migration Guide

This document outlines the changes made to migrate the VCare app from Firebase to Supabase.

## Architecture Changes

The app has been restructured to follow clean architecture principles:

1. **Repositories**: Data access layer with abstractions for database operations
2. **Use Cases**: Business logic layer that coordinates data from repositories
3. **UI**: Presentation layer that consumes use cases
4. **Dependency Injection**: Using a ServiceLocator to provide dependencies

## Supabase Integration

### 1. Authentication

- Migrated from Firebase phone authentication to Supabase magic link authentication
- Added deep linking support for auth callbacks

### 2. Database

- Migrated from Firestore to Supabase PostgreSQL database
- Collection queries converted to SQL table queries

### 3. Storage

- Migrated from Firebase Storage to Supabase Storage
- Updated image upload and retrieval logic

## Environment Configuration

- Added `.env` file for Supabase configuration
- Environment variables:
  - `SUPABASE_URL`: Your Supabase project URL
  - `SUPABASE_ANON_KEY`: Anonymous API key for client-side operations
  - `SUPABASE_SERVICE_ROLE_KEY`: Service role key for admin functions
  - `SUPABASE_DEEP_LINK_SCHEME`: Deep link scheme for auth callbacks

## Supabase Setup Requirements

1. **Authentication Setup**:
   - Enable Email provider in Supabase Authentication settings
   - Configure Email templates for magic links
   - Add `io.supabase.vcare://login-callback` as an authorized redirect URL

2. **Database Setup**:
   - Create a `toys` table with the following schema:
     ```sql
     CREATE TABLE toys (
       id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
       name TEXT NOT NULL,
       description TEXT,
       toy_type TEXT,
       image_url TEXT,
       price NUMERIC,
       created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
       updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
       user_id UUID REFERENCES auth.users(id)
     );
     ```
   - Set up Row Level Security (RLS) policies:
     ```sql
     -- Enable RLS
     ALTER TABLE toys ENABLE ROW LEVEL SECURITY;
     
     -- Create policy for users to see only their own toys
     CREATE POLICY "Users can view their own toys" 
       ON toys FOR SELECT 
       USING (auth.uid() = user_id);
     
     -- Create policy for users to insert their own toys
     CREATE POLICY "Users can insert their own toys" 
       ON toys FOR INSERT 
       WITH CHECK (auth.uid() = user_id);
     
     -- Create policy for users to update their own toys
     CREATE POLICY "Users can update their own toys" 
       ON toys FOR UPDATE 
       USING (auth.uid() = user_id);
     
     -- Create policy for users to delete their own toys
     CREATE POLICY "Users can delete their own toys" 
       ON toys FOR DELETE 
       USING (auth.uid() = user_id);
     ```

3. **Storage Setup**:
   - Create a `toy-images` bucket in Supabase Storage
   - Configure public access policies for the bucket:
     ```sql
     -- Allow public read access to toy images
     CREATE POLICY "Public Access" 
       ON storage.objects FOR SELECT 
       USING (bucket_id = 'toy-images');
     
     -- Allow authenticated users to upload images
     CREATE POLICY "User Upload Access" 
       ON storage.objects FOR INSERT 
       WITH CHECK (bucket_id = 'toy-images' AND auth.uid() = owner);
     
     -- Allow users to update their own images
     CREATE POLICY "User Update Access" 
       ON storage.objects FOR UPDATE 
       USING (bucket_id = 'toy-images' AND auth.uid() = owner);
     
     -- Allow users to delete their own images
     CREATE POLICY "User Delete Access" 
       ON storage.objects FOR DELETE 
       USING (bucket_id = 'toy-images' AND auth.uid() = owner);
     ```

## Next Steps

1. Update the `.env` file with your actual Supabase project credentials
2. Create the required database tables and storage buckets in your Supabase dashboard
3. Set up authentication providers and redirect URLs in Supabase
4. Test the application to ensure all functionality works correctly with Supabase

## Known Issues

- Magic link authentication requires the app to be properly set up for deep linking
- Ensure your Supabase PostgreSQL database has the correct schema and RLS policies