import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../services/supabase_service.dart';

/// Service for handling authentication
class AuthService {
  final SupabaseService _supabaseService;
  final _storage = const FlutterSecureStorage();
  final _deviceInfo = DeviceInfoPlugin();
  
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

  /// Get device ID for device tracking
  Future<String?> getDeviceId() async {
    try {
      if (Platform.isAndroid) {
        final androidInfo = await _deviceInfo.androidInfo;
        return androidInfo.id;
      } else if (Platform.isIOS) {
        final iosInfo = await _deviceInfo.iosInfo;
        return iosInfo.identifierForVendor;
      }
    } catch (e) {
      print('Error getting device ID: $e');
    }
    return null;
  }

  /// Save device token for current user
  Future<void> saveDeviceToken(String userId) async {
    try {
      final deviceId = await getDeviceId();
      if (deviceId != null) {
        await _supabaseService.client
            .from('users')
            .update({
              'device_token': deviceId,
              'last_login': DateTime.now().toIso8601String(),
            })
            .eq('id', userId);
        
        // Save locally
        await _storage.write(key: 'device_token', value: deviceId);
        await _storage.write(key: 'user_id', value: userId);
      }
    } catch (e) {
      print('Error saving device token: $e');
    }
  }

  /// Check if current device is authorized (no OTP needed)
  Future<Map<String, dynamic>?> checkDeviceAuthorization() async {
    try {
      final deviceId = await getDeviceId();
      final savedUserId = await _storage.read(key: 'user_id');
      final savedToken = await _storage.read(key: 'device_token');

      if (deviceId != null && savedUserId != null && savedToken == deviceId) {
        // Verify with server
        final response = await _supabaseService.client
            .from('users')
            .select()
            .eq('id', savedUserId)
            .eq('device_token', deviceId)
            .single();

        // Update last login
        await _supabaseService.client
            .from('users')
            .update({'last_login': DateTime.now().toIso8601String()})
            .eq('id', savedUserId);
        
        return response;
      }
    } catch (e) {
      print('Error checking device authorization: $e');
    }
    return null;
  }

  /// Check user status before allowing access
  Future<String> getUserStatus(String userId) async {
    try {
      final response = await _supabaseService.client
          .from('users')
          .select('status')
          .eq('id', userId)
          .single();
      
      return response['status'] ?? 'pending';
    } catch (e) {
      print('Error getting user status: $e');
      return 'pending';
    }
  }

  /// Sign out
  Future<void> signOut() async {
    await _storage.delete(key: 'device_token');
    await _storage.delete(key: 'user_id');
    await _supabaseService.signOut();
  }
  
  /// Get the current user
  User? get currentUser => _supabaseService.currentUser;
  
  /// Check if a user is signed in
  bool get isSignedIn => _supabaseService.isSignedIn;
  
  /// Stream of auth state changes
  Stream<AuthState> get authStateChanges => _supabaseService.onAuthStateChange;
}
