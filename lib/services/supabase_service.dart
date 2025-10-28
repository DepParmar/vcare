import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/environment.dart';
import '../models/order.dart';
import '../models/toy.dart';
import '../models/user_model.dart';

/// Service for interacting with Supabase
class SupabaseService {
  /// The Supabase client instance
  final SupabaseClient _client;

  /// Private constructor to enforce singleton
  SupabaseService._() : _client = Supabase.instance.client;

  /// The singleton instance
  static final SupabaseService _instance = SupabaseService._();

  /// Factory constructor to return the singleton instance
  factory SupabaseService() => _instance;

  /// Initialize the Supabase client with persistent authentication
  static Future<void> initialize() async {
    await Supabase.initialize(
      url: Environment.supabaseUrl,
      anonKey: Environment.supabaseAnonKey,
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce, // More secure PKCE flow
        autoRefreshToken: true, // Automatically refresh expired tokens
      ),
      storageOptions: const StorageClientOptions(
        retryAttempts: 3, // Retry failed storage requests
      ),
    );
  }

  /// Get the Supabase client
  SupabaseClient get client => _client;

  /// Get the auth instance
  GoTrueClient get auth => _client.auth;

  /// Get the storage instance
  SupabaseStorageClient get storage => _client.storage;

  /// Sign in with email and password
  Future<AuthResponse> signInWithEmailAndPassword(String email, String password) async {
    return await auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  /// Sign up with email and password
  Future<AuthResponse> signUpWithEmailAndPassword(String email, String password) async {
    return await auth.signUp(
      email: email,
      password: password,
    );
  }

  /// Sign out the current user
  Future<void> signOut() async {
    await auth.signOut();
  }

  /// Get the current user
  User? get currentUser => auth.currentUser;

  /// Check if a user is signed in
  bool get isSignedIn => auth.currentUser != null;

  /// Stream of auth state changes
  Stream<AuthState> get onAuthStateChange => auth.onAuthStateChange;

  /// Upload a file to Supabase storage
  Future<String> uploadFile(String bucket, String path, List<int> fileBytes, {String? contentType}) async {
    // Convert List<int> to Uint8List
    final Uint8List bytes = Uint8List.fromList(fileBytes);
    
    await storage.from(bucket).uploadBinary(
      path,
      bytes,
      fileOptions: FileOptions(contentType: contentType),
    );
    
    return storage.from(bucket).getPublicUrl(path);
  }

  /// Stream of orders for admin view
  Stream<List<RentalOrder>> watchOrders() {
    return _client
      .from('rental_orders')
      .stream(primaryKey: ['id'])
      .map((rows) => rows
        .map((data) => RentalOrder.fromMap(data['id'], data))
        .toList());
  }
  
  /// Stream of toys for shop view
  Stream<List<Toy>> watchToys() {
    return _client
      .from('toys')
      .stream(primaryKey: ['id'])
      .handleError((error) {
        print('Error fetching toys: $error');
        return <Map<String, dynamic>>[];
      })
      .map((rows) => rows
        .map((data) => Toy.fromMap(data['id'].toString(), data))
        .toList())
      .handleError((error) {
        print('Error mapping toys: $error');
        return <Toy>[];
      });
  }
  
  /// Create sample toys if database is empty
  Future<void> createSampleToys() async {
    try {
      // Check if toys already exist
      final existingToys = await _client.from('toys').select('id').limit(1);
      if (existingToys.isNotEmpty) return;
      
      // Sample toys data
      final sampleToys = [
        {
          'name': 'LEGO City Police Station',
          'description': 'Build and play with this amazing police station set. Includes police cars, helicopters, and mini-figures.',
          'price': 199,
          'stock': 5,
          'category': 'Building Blocks',
          'ageMin': 5,
          'ageMax': 12,
          'imageUrl': 'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=400',
        },
        {
          'name': 'Remote Control Car',
          'description': 'Fast racing car with remote control. Perfect for outdoor play and racing competitions.',
          'price': 149,
          'stock': 8,
          'category': 'RC Vehicles',
          'ageMin': 6,
          'ageMax': 14,
          'imageUrl': 'https://images.unsplash.com/photo-1464207687429-7505649dae38?w=400',
        },
        {
          'name': 'Dollhouse Mansion',
          'description': 'Beautiful three-story dollhouse with furniture and accessories. Hours of imaginative play.',
          'price': 249,
          'stock': 3,
          'category': 'Dolls & Accessories',
          'ageMin': 3,
          'ageMax': 10,
          'imageUrl': 'https://images.unsplash.com/photo-1558618047-3c8c76ca7d13?w=400',
        },
        {
          'name': 'Art & Craft Set',
          'description': 'Complete art set with crayons, markers, paint, and paper. Perfect for creative kids.',
          'price': 89,
          'stock': 10,
          'category': 'Arts & Crafts',
          'ageMin': 4,
          'ageMax': 12,
          'imageUrl': 'https://images.unsplash.com/photo-1513475382585-d06e58bcb0e0?w=400',
        },
        {
          'name': 'Puzzle Adventure',
          'description': '1000-piece jigsaw puzzle featuring beautiful landscapes. Great for family time.',
          'price': 59,
          'stock': 15,
          'category': 'Puzzles & Games',
          'ageMin': 8,
          'ageMax': 16,
          'imageUrl': 'https://images.unsplash.com/photo-1606092195730-5d7b9af1efc5?w=400',
        },
        {
          'name': 'Robot Builder Kit',
          'description': 'Build your own robot with this educational STEM kit. Includes motors, sensors, and programming guide.',
          'price': 299,
          'stock': 4,
          'category': 'STEM & Learning',
          'ageMin': 10,
          'ageMax': 16,
          'imageUrl': 'https://images.unsplash.com/photo-1485827404703-89b55fcc595e?w=400',
        },
      ];
      
      // Insert sample toys
      await _client.from('toys').insert(sampleToys);
    } catch (e) {
      if (e.toString().contains('403')) {
        print('403 error - RLS may be enabled on toys table. Skipping sample data creation.');
      } else {
        print('Error creating sample toys: $e');
      }
    }
  }

  /// Update order status
  Future<void> setOrderStatus(String orderId, String newStatus) async {
    await _client
      .from('rental_orders')
      .update({'status': newStatus})
      .eq('id', orderId);
  }
  
  /// Get all users
  Future<List<UserModel>> getAllUsers() async {
    final response = await _client
      .from('users')
      .select()
      .order('created_at');
    
    return response.map<UserModel>((data) => UserModel.fromJson(data)).toList();
  }
  
  /// Update user role
  Future<void> updateUserRole(String userId, String role) async {
    await _client
      .from('users')
      .update({'role': role})
      .eq('id', userId);
  }
  
  /// Update user information
  Future<void> updateUser(UserModel user) async {
    await _client
      .from('users')
      .update({
        'full_name': user.fullName,
        'phone': user.phone,
        'role': user.role
      })
      .eq('id', user.id);
  }
  
  /// Delete a user
  Future<void> deleteUser(String userId) async {
    await _client
      .from('users')
      .delete()
      .eq('id', userId);
  }
  
  /// Update toy information
  Future<void> updateToy(String toyId, Map<String, dynamic> updates) async {
    await _client
      .from('toys')
      .update(updates)
      .eq('id', toyId);
  }
  
  /// Delete toy
  Future<void> deleteToy(String toyId) async {
    await _client
      .from('toys')
      .delete()
      .eq('id', toyId);
  }
  
  /// Get order details by id
  Future<Map<String, dynamic>> getOrderById(String orderId) async {
    final response = await _client
      .from('rental_orders')
      .select()
      .eq('id', orderId)
      .single();
    
    return response;
  }
  
  /// Get toys by ids
  Future<List<Map<String, dynamic>>> getToysByIds(List<String> toyIds) async {
    final response = await _client
      .from('toys')
      .select()
      .filter('id', 'in', toyIds);
    
    return response;
  }
  
  /// Get orders with filtering
  Future<List<Map<String, dynamic>>> getOrders({
    String? status,
    String? userId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    var query = _client.from('rental_orders').select();
    
    if (status != null) {
      query = query.eq('status', status);
    }
    
    if (userId != null) {
      query = query.eq('userId', userId);
    }
    
    if (startDate != null) {
      query = query.gte('createdAt', startDate.toIso8601String());
    }
    
    if (endDate != null) {
      query = query.lte('createdAt', endDate.toIso8601String());
    }
    
    final response = await query.order('createdAt', ascending: false);
    return response;
  }
  
  /// Get user details by id
  Future<UserModel> getUserById(String userId) async {
    final response = await _client
      .from('users')
      .select()
      .eq('id', userId)
      .single();
    
    return UserModel.fromJson(response);
  }
  
  /// Search users by name, email, or role
  Future<List<UserModel>> searchUsers(String searchTerm) async {
    final response = await _client
      .from('users')
      .select()
      .or('full_name.ilike.%$searchTerm%,email.ilike.%$searchTerm%')
      .order('created_at');
    
    return response.map<UserModel>((data) => UserModel.fromJson(data)).toList();
  }
  
  /// Get users by role
  Future<List<UserModel>> getUsersByRole(String role) async {
    final response = await _client
      .from('users')
      .select()
      .eq('role', role)
      .order('created_at');
    
    return response.map<UserModel>((data) => UserModel.fromJson(data)).toList();
  }
}