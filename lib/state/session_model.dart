import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/supabase_service.dart';

class SessionModel extends ChangeNotifier {
  String? uid;
  String? email;
  String? childName;
  bool acceptedDisclaimer = false;
  
  // Supabase service for auth state changes
  final SupabaseService _supabaseService = SupabaseService();
  
  // Constructor to listen for auth state changes
  SessionModel() {
    _supabaseService.onAuthStateChange.listen(_handleAuthStateChange);
    
    // Initialize with current user if available
    final currentUser = _supabaseService.currentUser;
    if (currentUser != null) {
      _loadUserData(currentUser);
    }
  }
  
  // Handle auth state changes
  void _handleAuthStateChange(AuthState state) {
    if (state.event == AuthChangeEvent.signedIn) {
      _loadUserData(state.session?.user);
    } else if (state.event == AuthChangeEvent.signedOut) {
      clear();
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
          .select('child_name, accepted_disclaimer')
          .eq('id', user.id)
          .maybeSingle();
      
      if (userData != null) {
        childName = userData['child_name'];
        acceptedDisclaimer = userData['accepted_disclaimer'] ?? false;
      }
      
      notifyListeners();
    } catch (e) {
      print('Error loading user data: $e');
    }
  }

  void setUser({required String uid, String? email, String? childName}) {
    this.uid = uid;
    this.email = email;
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
    childName = null;
    acceptedDisclaimer = false;
    notifyListeners();
  }
}
