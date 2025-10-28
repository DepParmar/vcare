import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import '../services/supabase_service.dart';

class WishlistModel extends ChangeNotifier {
  final List<String> _toyIds = [];
  final SupabaseService _supabaseService = SupabaseService();
  bool _isLoading = false;
  String? _userId;
  
  List<String> get toyIds => List.unmodifiable(_toyIds);
  bool get isLoading => _isLoading;
  
  // Initialize with user ID
  void init(String userId) {
    if (_userId != userId) {
      _userId = userId;
      _loadWishlist();
    }
  }
  
  // Load wishlist from database
  Future<void> _loadWishlist() async {
    if (_userId == null) return;
    
    _isLoading = true;
    // Don't notify during load - will notify when complete
    
    try {
      // Query all wishlist items for this user
      final response = await _supabaseService.client
          .from('wishlists')
          .select('toy_id')
          .eq('user_id', _userId!);
      
      _toyIds.clear();
      for (var item in response) {
        final toyId = item['toy_id'];
        if (toyId != null) {
          _toyIds.add(toyId.toString());
        }
      }
    } catch (e) {
      debugPrint('Error loading wishlist: $e');
    } finally {
      _isLoading = false;
      // Notify only once at the end, after build is complete
      SchedulerBinding.instance.addPostFrameCallback((_) {
        notifyListeners();
      });
    }
  }
  
  // Save wishlist to database (add single item)
  Future<void> _addToDatabase(String toyId) async {
    if (_userId == null) return;
    
    try {
      await _supabaseService.client
          .from('wishlists')
          .insert({
            'user_id': _userId!,
            'toy_id': toyId,
          });
    } catch (e) {
      debugPrint('Error adding to wishlist: $e');
    }
  }
  
  // Remove from database
  Future<void> _removeFromDatabase(String toyId) async {
    if (_userId == null) return;
    
    try {
      await _supabaseService.client
          .from('wishlists')
          .delete()
          .eq('user_id', _userId!)
          .eq('toy_id', toyId);
    } catch (e) {
      debugPrint('Error removing from wishlist: $e');
    }
  }
  
  // Add toy to wishlist
  void add(String toyId) {
    if (!_toyIds.contains(toyId)) {
      _toyIds.add(toyId);
      notifyListeners();
      _addToDatabase(toyId);
    }
  }
  
  // Remove toy from wishlist
  void remove(String toyId) {
    if (_toyIds.contains(toyId)) {
      _toyIds.remove(toyId);
      notifyListeners();
      _removeFromDatabase(toyId);
    }
  }
  
  // Toggle toy in wishlist
  void toggle(String toyId) {
    if (_toyIds.contains(toyId)) {
      remove(toyId);
    } else {
      add(toyId);
    }
  }
  
  // Check if toy is in wishlist
  bool contains(String toyId) {
    return _toyIds.contains(toyId);
  }
  
  // Clear wishlist
  Future<void> clear() async {
    if (_userId == null) return;
    
    try {
      await _supabaseService.client
          .from('wishlists')
          .delete()
          .eq('user_id', _userId!);
      
      _toyIds.clear();
      notifyListeners();
    } catch (e) {
      debugPrint('Error clearing wishlist: $e');
    }
  }
  
  // Get count of toys in wishlist
  int get count => _toyIds.length;
}