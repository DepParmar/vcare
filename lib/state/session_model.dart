import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/supabase_service.dart';

class SessionModel extends ChangeNotifier {
  String? uid;
  String? email;
  String? phone;
  String? childName; // Note: This is stored in orders, not users table
  bool acceptedDisclaimer = false;
  
  // Supabase service for auth state changes
  final SupabaseService _supabaseService = SupabaseService();
  
  // Constructor to listen for auth state changes
  SessionModel() {
    _supabaseService.onAuthStateChange.listen(_handleAuthStateChange);
    
    // Initialize with current user if available (persisted session)
    final currentUser = _supabaseService.currentUser;
    if (currentUser != null) {
      debugPrint('Session: Restoring persisted session for user: ${currentUser.email}');
      _loadUserData(currentUser);
    }
  }
  
  // Handle auth state changes
  void _handleAuthStateChange(AuthState state) {
    debugPrint('Session: Auth state changed: ${state.event}');
    
    if (state.event == AuthChangeEvent.signedIn) {
      debugPrint('Session: User signed in');
      _loadUserData(state.session?.user);
    } else if (state.event == AuthChangeEvent.signedOut) {
      debugPrint('Session: User signed out');
      clear();
    } else if (state.event == AuthChangeEvent.tokenRefreshed) {
      debugPrint('Session: Token refreshed - keeping user logged in');
      // User stays logged in, just token refreshed
    } else if (state.event == AuthChangeEvent.initialSession) {
      debugPrint('Session: Initial session restored');
      _loadUserData(state.session?.user);
    }
  }
  
  // Load user data from Supabase
  Future<void> _loadUserData(User? user) async {
    if (user == null) return;
    
    uid = user.id;
    email = user.email;
    
    try {
      final userData = await _supabaseService.client
          .from('users')
          .select('accepted_disclaimer')
          .eq('id', user.id)
          .maybeSingle();
      
      if (userData != null) {
        acceptedDisclaimer = userData['accepted_disclaimer'] ?? false;
      }
      
      notifyListeners();
    } catch (e) {
      print('Error loading user data: $e');
    }
  }

  void setUser({required String uid, String? email, String? phone, String? childName}) {
    this.uid = uid;
    this.email = email;
    this.phone = phone;
    this.childName = childName;
    notifyListeners();
  }

  Future<void> acceptDisclaimer() async {
    if (uid == null) return;
    
    try {
      await _supabaseService.client
          .from('users')
          .update({'accepted_disclaimer': true})
          .eq('id', uid!); // Using non-null assertion since we checked above
      
      acceptedDisclaimer = true;
      notifyListeners();
    } catch (e) {
      print('Error updating disclaimer status: $e');
    }
  }

  void clear() {
    uid = null;
    email = null;
    phone = null;
    childName = null; // Keep in session for convenience
    acceptedDisclaimer = false;
    notifyListeners();
  }
}
