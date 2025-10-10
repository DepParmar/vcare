import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/environment.dart';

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

  /// Initialize the Supabase client
  static Future<void> initialize() async {
    await Supabase.initialize(
      url: Environment.supabaseUrl,
      anonKey: Environment.supabaseAnonKey,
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
    final result = await storage.from(bucket).uploadBinary(
      path,
      fileBytes,
      fileOptions: FileOptions(contentType: contentType),
    );
    
    return storage.from(bucket).getPublicUrl(path);
  }
}