# VCare - Toy Rental Application# V Care – Flutter Application



NGO Toy Rental System built with Flutter and Supabase.A Flutter application for toy rental following clean architecture principles, using Supabase for backend services.



## 📁 Project Structure## Features

- User authentication with magic links

```- Toy catalog with images, descriptions and pricing

vcare/- User account management

├── lib/                    # Application source code- Admin panel for toy management

│   ├── screens/           # UI screens

│   │   ├── admin/        # Admin screens## Architecture

│   │   └── user/         # User screensThe application follows clean architecture principles:

│   ├── services/         # Business logic & API services- **Domain Layer**: Contains business logic, entities and use cases

│   ├── models/           # Data models- **Data Layer**: Implements repositories and data sources

│   ├── state/            # State management- **Presentation Layer**: Contains UI components and state management

│   └── core/             # Core utilities & theme- **Core**: Contains shared utilities, service locator and environment configuration

│

├── assets/               # Images, logos, etc.## Quick Start

├── android/              # Android native code1. Install Flutter SDK

├── ios/                  # iOS native code2. Create a Supabase project at [supabase.com](https://supabase.com)

│3. Set up the database and storage (see MIGRATION_GUIDE.md for details)

├── docs/                 # 📚 All documentation (MD files)4. Configure the `.env` file with your Supabase credentials:

│   ├── INDEX.md         # Documentation index   ```

│   ├── FLOW_REFERENCE.md         # ⭐ User & Admin flow   SUPABASE_URL=https://your-project-url.supabase.co

│   ├── IMPLEMENTATION_SUMMARY.md # ⭐ Latest changes   SUPABASE_ANON_KEY=your-anon-key

│   └── ...              # All other documentation   SUPABASE_SERVICE_ROLE_KEY=your-service-role-key-for-admin-functions

│   SUPABASE_DEEP_LINK_SCHEME=io.supabase.vcare

├── db/                   # 🗄️ Database files   ```

│   └── migrations/       # SQL migration files5. Run the application:

│       ├── README.md    # Migration guide   ```

│       ├── 20231030_add_user_management.sql # ⭐ Latest   flutter pub get

│       └── ...          # All SQL files   flutter run

│   ```

├── pubspec.yaml         # Flutter dependencies

└── .env                 # Environment variables (not in git)## Authentication

```The app uses Supabase magic link authentication:

- Users enter their email address

## 🚀 Quick Start- They receive a magic link via email

- Clicking the link logs them into the app

1. **Setup Environment**

   ```bash## Database Setup

   flutter pub getCreate a `toys` table in your Supabase project with appropriate fields and Row Level Security policies. See MIGRATION_GUIDE.md for details.

   ```

## Storage

2. **Configure Supabase**Images for toys are stored in Supabase Storage. Configure the storage bucket with proper access policies as described in the migration guide.

   - Copy `.env.example` to `.env`

   - Add your Supabase credentials## Environment Configuration

The app uses `flutter_dotenv` to manage environment variables. Make sure to set up the `.env` file with your Supabase project details.

3. **Run Database Migrations**
   - See `db/migrations/README.md`
   - Run SQL files in Supabase dashboard

4. **Run the App**
   ```bash
   flutter run
   ```

## 📚 Documentation

All documentation is in the `docs/` folder:

- **Start Here:** `docs/README_START_HERE.md`
- **User & Admin Flow:** `docs/FLOW_REFERENCE.md` ⭐
- **Implementation Details:** `docs/IMPLEMENTATION_SUMMARY.md` ⭐
- **Full Index:** `docs/INDEX.md`

## 🗄️ Database

All SQL files are in the `db/migrations/` folder:

- **Migration Guide:** `db/migrations/README.md`
- **Latest Migration:** `db/migrations/20231030_add_user_management.sql` ⭐

## 🔑 Key Features

### User Side
- Phone number authentication with OTP
- Device token for auto-login (no OTP on same device)
- Browse toys by category
- Rent toys (with status check)
- View rental history

### Admin Side
- User management (approve deposits, activate accounts)
- Deposit history tracking
- Toy inventory management
- Order management
- Analytics dashboard

## 🔄 User Flow

1. **New User:**
   - Phone → OTP → Account created (status: `pending`)
   - Cannot rent until activated by admin
   - Admin confirms deposit → Status: `deposit_paid`
   - Admin activates user → Status: `active`
   - User can now rent toys ✅

2. **Returning User:**
   - Auto-login (no OTP needed on same device)
   - Direct access if status is `active`

See `docs/FLOW_REFERENCE.md` for complete flow details.

## 🛠️ Tech Stack

- **Frontend:** Flutter
- **Backend:** Supabase (PostgreSQL + Auth + Storage)
- **OTP:** Twilio SMS
- **State Management:** Provider
- **Storage:** Flutter Secure Storage (device tokens)

## 📋 Latest Updates (October 30, 2025)

### User Management System
- User status tracking (pending → deposit_paid → active → blocked)
- Device token for seamless login
- Deposit confirmation workflow
- Admin screens for user management

### Files Added/Modified
- `lib/screens/admin/user_management_new.dart` - New user management
- `lib/services/auth_service.dart` - Device tracking
- `lib/screens/user/phone_auth_screen.dart` - Auto-login
- `db/migrations/20231030_add_user_management.sql` - Schema updates

## 🧪 Testing

See `docs/COMPLETE_TESTING_CHECKLIST.md` for full testing guide.

## 📱 Running on Device

```bash
# Android
flutter run

# iOS
flutter run

# Web (development only)
flutter run -d chrome
```

## 🤝 Contributing

1. Read the documentation in `docs/` folder
2. Check `docs/FLOW_REFERENCE.md` for understanding the flow
3. Follow the existing code structure
4. Test thoroughly before committing

## 📞 Support

For issues or questions, check:
1. `docs/INDEX.md` - Documentation index
2. `docs/FLOW_REFERENCE.md` - Flow reference
3. `db/migrations/README.md` - Database issues

## 📄 License

[Your License Here]

---

**Important Files:**
- 📖 Documentation: `docs/INDEX.md`
- 🔄 Flow Guide: `docs/FLOW_REFERENCE.md`
- 🗄️ Database: `db/migrations/README.md`
- ⚙️ Config: `.env` (copy from `.env.example`)
