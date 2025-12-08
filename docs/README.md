# V Care – Flutter Application

A Flutter application for toy rental following clean architecture principles, using Supabase for backend services.

## Features
- User authentication with magic links
- Toy catalog with images, descriptions and pricing
- User account management
- Admin panel for toy management

## Architecture
The application follows clean architecture principles:
- **Domain Layer**: Contains business logic, entities and use cases
- **Data Layer**: Implements repositories and data sources
- **Presentation Layer**: Contains UI components and state management
- **Core**: Contains shared utilities, service locator and environment configuration

## Quick Start
1. Install Flutter SDK
2. Create a Supabase project at [supabase.com](https://supabase.com)
3. Set up the database and storage (see MIGRATION_GUIDE.md for details)
4. Configure the `.env` file with your Supabase credentials:
   ```
   SUPABASE_URL=https://your-project-url.supabase.co
   SUPABASE_ANON_KEY=your-anon-key
   SUPABASE_SERVICE_ROLE_KEY=your-service-role-key-for-admin-functions
   SUPABASE_DEEP_LINK_SCHEME=io.supabase.vcare
   ```
5. Run the application:
   ```
   flutter pub get
   flutter run
   ```

## Authentication
The app uses Supabase magic link authentication:
- Users enter their email address
- They receive a magic link via email
- Clicking the link logs them into the app

## Database Setup
Create a `toys` table in your Supabase project with appropriate fields and Row Level Security policies. See MIGRATION_GUIDE.md for details.

## Storage
Images for toys are stored in Supabase Storage. Configure the storage bucket with proper access policies as described in the migration guide.

## Environment Configuration
The app uses `flutter_dotenv` to manage environment variables. Make sure to set up the `.env` file with your Supabase project details.
