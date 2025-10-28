# V Care - Backend Architecture & API Documentation

## 🏗️ **Backend Architecture Overview**

V Care uses **Supabase** as its Backend-as-a-Service (BaaS) platform, providing a complete backend infrastructure with minimal server management.

---

## 🗄️ **Database Architecture**

### **Supabase PostgreSQL Database**
- **Platform**: Supabase (PostgreSQL-based)
- **Location**: `https://czecmhyevnehbqvfqsyb.supabase.co`
- **Authentication**: Row Level Security (RLS) enabled
- **Real-time**: WebSocket connections for live data updates

---

## 📊 **Database Schema**

### **1. Users Table**
```sql
CREATE TABLE users (
    id UUID PRIMARY KEY REFERENCES auth.users(id),
    email TEXT NOT NULL,
    role TEXT NOT NULL DEFAULT 'user',
    accepted_disclaimer BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
```

### **2. Toys Table**
```sql
CREATE TABLE toys (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name TEXT NOT NULL,
    description TEXT NOT NULL,
    price INTEGER NOT NULL,
    imageUrl TEXT,
    stock INTEGER NOT NULL DEFAULT 0,
    category TEXT DEFAULT 'General',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
```

### **3. Rental Orders Table**
```sql
CREATE TABLE rental_orders (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    userId UUID NOT NULL REFERENCES users(id),
    childName TEXT NOT NULL,
    phone TEXT NOT NULL,
    toyIds TEXT[] NOT NULL,
    status TEXT NOT NULL DEFAULT 'pending',
    createdAt TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    pickupDate TIMESTAMP WITH TIME ZONE,
    notifyWhenAvailable BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
```

---

## 🔐 **Authentication & Security**

### **Supabase Auth System**
- **Email/Password Authentication**: For admin users
- **Magic Link Authentication**: For regular users (OTP via email)
- **JWT Tokens**: Automatic token management
- **Row Level Security**: Database-level access control

### **User Roles**
- **`user`**: Regular customers (default)
- **`admin`**: Administrative access to all features

### **Security Policies**
```sql
-- Users can only access their own data
CREATE POLICY "Users can view their own data"
  ON users FOR SELECT USING (auth.uid() = id);

-- Anyone can view toys (public catalog)
CREATE POLICY "Anyone can view toys"
  ON toys FOR SELECT USING (true);

-- Only admins can manage toys
CREATE POLICY "Only admins can insert toys"
  ON toys FOR INSERT WITH CHECK (
    EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role = 'admin')
  );

-- Users can only view their own orders
CREATE POLICY "Users can view their own orders"
  ON rental_orders FOR SELECT USING (auth.uid() = userId);
```

---

## 🚀 **API Services & Endpoints**

### **SupabaseService Class**
**Location**: `lib/services/supabase_service.dart`

#### **Authentication APIs**
```dart
// Sign in with email/password (Admin)
Future<AuthResponse> signInWithEmailAndPassword(String email, String password)

// Sign up with email/password
Future<AuthResponse> signUpWithEmailAndPassword(String email, String password)

// Sign out current user
Future<void> signOut()

// Get current user
User? get currentUser

// Auth state changes stream
Stream<AuthState> get onAuthStateChange
```

#### **Toys Management APIs**
```dart
// Real-time stream of toys
Stream<List<Toy>> watchToys()

// Update toy information
Future<void> updateToy(String toyId, Map<String, dynamic> updates)

// Delete toy
Future<void> deleteToy(String toyId)

// Create sample toys (fallback data)
Future<void> createSampleToys()
```

#### **Order Management APIs**
```dart
// Real-time stream of orders
Stream<List<RentalOrder>> watchOrders()

// Update order status
Future<void> setOrderStatus(String orderId, String newStatus)

// Get order by ID
Future<Map<String, dynamic>> getOrderById(String orderId)

// Get orders with filtering
Future<List<Map<String, dynamic>>> getOrders({
    String? status,
    String? userId,
    DateTime? startDate,
    DateTime? endDate,
})
```

#### **User Management APIs**
```dart
// Get all users
Future<List<UserModel>> getAllUsers()

// Update user role
Future<void> updateUserRole(String userId, String role)

// Update user information
Future<void> updateUser(UserModel user)

// Delete user
Future<void> deleteUser(String userId)

// Search users
Future<List<UserModel>> searchUsers(String searchTerm)

// Get users by role
Future<List<UserModel>> getUsersByRole(String role)
```

#### **File Storage APIs**
```dart
// Upload file to Supabase storage
Future<String> uploadFile(String bucket, String path, List<int> fileBytes, {String? contentType})

// Storage buckets: 'toy-images', 'user-avatars'
```

---

## 🔌 **AuthService Class**
**Location**: `lib/services/auth_service.dart`

### **Authentication Methods**
```dart
// Phone/Email verification (Magic Link)
Future<void> verifyPhone({
    required String email,
    required Function(String sessionId) linkSent,
    required Function onError,
})

// Sign in with Magic Link
Future<User?> signInWithMagicLink(String email)

// Admin login with email/password
Future<AuthResponse> signInAdmin(String email, String password)

// Sign out
Future<void> signOut()

// Current user getter
User? get currentUser

// Auth state stream
Stream<AuthState> get authStateChanges
```

---

## 🌐 **Environment Configuration**

### **.env File**
```env
SUPABASE_URL="https://czecmhyevnehbqvfqsyb.supabase.co"
SUPABASE_ANON_KEY="eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
SUPABASE_SERVICE_ROLE_KEY="your-service-role-key-for-admin-functions"
SUPABASE_DEEP_LINK_SCHEME="io.supabase.vcare"
```

### **Environment Class**
```dart
class Environment {
    static String get supabaseUrl
    static String get supabaseAnonKey
    static String get supabaseServiceRoleKey
}
```

---

## 📡 **Real-time Features**

### **Live Data Streams**
- **Toys Catalog**: Real-time updates when inventory changes
- **Order Status**: Live order status updates for admin dashboard
- **User Management**: Real-time user activity monitoring

### **Implementation**
```dart
// Example: Real-time toys stream
Stream<List<Toy>> watchToys() {
    return _client
      .from('toys')
      .stream(primaryKey: ['id'])
      .map((rows) => rows.map((data) => Toy.fromMap(data['id'], data)).toList());
}
```

---

## 🛠️ **Data Models**

### **Toy Model**
```dart
class Toy {
    String id;
    String name;
    String description;
    int price;
    String? imageUrl;
    int stock;
    String category;
    int? ageMin;
    int? ageMax;
}
```

### **User Model**
```dart
class UserModel {
    String id;
    String email;
    String role;
    String? fullName;
    String? phone;
    bool acceptedDisclaimer;
}
```

### **Rental Order Model**
```dart
class RentalOrder {
    String id;
    String userId;
    String childName;
    String phone;
    List<String> toyIds;
    String status;
    DateTime? pickupDate;
    bool notifyWhenAvailable;
}
```

---

## 🔧 **API Usage Patterns**

### **User Authentication Flow**
```dart
// 1. User enters email (phone auth screen)
await AuthService().verifyPhone(
    email: email,
    linkSent: (sessionId) => showMagicLinkSent(),
    onError: (error) => showError(error),
);

// 2. User clicks magic link in email
final user = await AuthService().signInWithMagicLink(email);

// 3. User profile created automatically if doesn't exist
```

### **Admin Authentication Flow**
```dart
// Admin login with email/password
final response = await AuthService().signInAdmin(email, password);

// Verify admin role
final userData = await supabaseService.client
  .from('users')
  .select('role')
  .eq('id', user.id)
  .maybeSingle();

if (userData?['role'] == 'admin') {
    // Grant admin access
}
```

### **Data Fetching Pattern**
```dart
// Real-time data with error handling
Stream<List<Toy>> watchToys() {
    return _client
      .from('toys')
      .stream(primaryKey: ['id'])
      .handleError((error) {
        // Handle 403 errors (RLS restrictions)
        if (error.toString().contains('403')) {
            return _loadSampleData(); // Fallback data
        }
        throw error;
      });
}
```

---

## 🚨 **Error Handling**

### **Common Error Patterns**
- **403 Forbidden**: RLS policy violations → Use sample data
- **Network Errors**: Offline handling with cached data  
- **Auth Errors**: Token expiration → Auto-refresh or re-login
- **Validation Errors**: Client-side validation + server confirmation

### **Fallback Strategies**
- **Sample Data**: When database access fails
- **Offline Mode**: Cached data for essential features
- **Graceful Degradation**: Core features work without full backend

---

## 📋 **Admin Setup Process**

### **1. Database Setup**
Run the SQL scripts in `docs/` directory:
- `database_setup.sql` - Create tables and policies
- `create_admin_user.sql` - Create admin user
- `sample_toys_data.sql` - Sample inventory data

### **2. Admin User Creation**
```sql
INSERT INTO users (id, email, role, accepted_disclaimer)
VALUES (
  'admin-uuid-from-auth-users', 
  'admin@example.com',
  'admin',
  true
);
```

---

## 🔍 **Monitoring & Analytics**

### **Built-in Supabase Features**
- **Database Logs**: Query performance monitoring
- **Auth Logs**: Login/logout tracking
- **API Usage**: Request volume and response times
- **Real-time Connections**: WebSocket connection monitoring

---

## 🌟 **Key Benefits**

✅ **Serverless**: No server management required  
✅ **Real-time**: WebSocket connections for live updates  
✅ **Secure**: Row Level Security with JWT authentication  
✅ **Scalable**: Auto-scaling PostgreSQL database  
✅ **Cost-Effective**: Pay-per-use pricing model  
✅ **Developer Friendly**: SQL-based with REST/GraphQL APIs  

---

## 🔗 **External Dependencies**

- **Supabase**: Backend-as-a-Service platform
- **PostgreSQL**: Database engine (managed by Supabase)
- **JWT**: Authentication token system
- **WebSockets**: Real-time data synchronization

This architecture provides a robust, scalable backend for the V Care toy rental application with minimal infrastructure management overhead.