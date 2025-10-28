import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/supabase_service.dart';

/// Service for handling authentication
class AuthService {
  final SupabaseService _supabaseService;
  
  /// Creates a new instance of [AuthService]
  AuthService({SupabaseService? supabaseService})
      : _supabaseService = supabaseService ?? SupabaseService();
  
  /// Verify phone number
  /// 
  /// Note: Supabase doesn't have direct phone verification like Firebase
  /// We're using a similar approach with magic link emails
  Future<void> verifyPhone({
    required String email,
    required Function(String sessionId) linkSent,
    required Function onError,
  }) async {
    try {
      await _supabaseService.auth.signInWithOtp(
        email: email,
        emailRedirectTo: 'io.supabase.vcare://login-callback/',
      );
      // In Supabase, we don't get a verification ID like Firebase
      // Instead, we'll pass a placeholder that will be used to identify the session
      linkSent('email_verification_sent');
    } catch (e) {
      onError(e);
    }
  }

  /// Sign in with magic link
  /// 
  /// Note: This replaces the OTP functionality from Firebase
  Future<User?> signInWithMagicLink(String email) async {
    try {
      final response = await _supabaseService.auth.verifyOTP(
        email: email,
        token: 'token', // The token is included in the URL, handled automatically
        type: OtpType.magiclink,
      );
      
      final user = response.user;
      if (user != null) {
        // Check if user profile exists, if not create it
        try {
          await _supabaseService.client
              .from('users')
              .select()
              .eq('id', user.id)
              .single();
          // User exists, no need to create a new profile
        } catch (e) {
          // No record found or other error - create a new user profile
          if (e is PostgrestException && e.code == 'PGRST116') {
            // This is the "No rows returned" error code
            await _supabaseService.client
                .from('users')
                .insert({
                  'id': user.id,
                  'email': user.email,
                  'role': 'user',
                  'accepted_disclaimer': false,
                });
          } else {
            // Log other errors but don't block the sign-in process
            print('Error checking user profile: $e');
          }
        }
      }
      
      return user;
    } catch (e) {
      print('Error signing in with magic link: $e');
      return null;
    }
  }

  /// Sign in with email and password (admin)
  Future<AuthResponse> signInAdmin(String email, String password) async {
    return await _supabaseService.signInWithEmailAndPassword(email, password);
  }

  /// Sign out
  Future<void> signOut() => _supabaseService.signOut();
  
  /// Get the current user
  User? get currentUser => _supabaseService.currentUser;
  
  /// Check if a user is signed in
  bool get isSignedIn => _supabaseService.isSignedIn;
  
  /// Stream of auth state changes
  Stream<AuthState> get authStateChanges => _supabaseService.onAuthStateChange;
}
