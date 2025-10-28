import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CartModel extends ChangeNotifier {
  final List<String> _toyIds = [];
  static const String _cartKey = 'shopping_cart';
  bool _isInitialized = false;
  
  List<String> get toyIds => List.unmodifiable(_toyIds);

  // Initialize cart from storage
  Future<void> init() async {
    if (_isInitialized) {
      debugPrint('Cart: Already initialized with ${_toyIds.length} items');
      return;
    }
    
    try {
      debugPrint('Cart: Initializing from storage...');
      final prefs = await SharedPreferences.getInstance();
      final List<String>? savedCart = prefs.getStringList(_cartKey);
      if (savedCart != null && savedCart.isNotEmpty) {
        _toyIds.clear();
        _toyIds.addAll(savedCart);
        debugPrint('Cart: Loaded ${_toyIds.length} items from storage');
        debugPrint('Cart: Loaded IDs: $savedCart');
      } else {
        debugPrint('Cart: No saved cart found in storage');
      }
      _isInitialized = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Cart: Error loading from storage: $e');
    }
  }

  // Save cart to storage
  Future<void> _saveToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_cartKey, _toyIds);
      debugPrint('Cart: Saved ${_toyIds.length} items to storage');
      
      // Verify save
      final verify = prefs.getStringList(_cartKey);
      debugPrint('Cart: Verified ${verify?.length ?? 0} items in storage');
    } catch (e) {
      debugPrint('Cart: Error saving to storage: $e');
    }
  }

  void add(String toyId) {
    if (_toyIds.length >= 5) {
      debugPrint('Cart: Maximum 5 items reached');
      return;
    }
    if (!_toyIds.contains(toyId)) {
      _toyIds.add(toyId);
      debugPrint('Cart: Added toy ID: $toyId. Total items: ${_toyIds.length}');
      debugPrint('Cart: Current cart IDs: $_toyIds');
      _saveToStorage();
      notifyListeners();
    } else {
      debugPrint('Cart: Toy ID $toyId already in cart');
    }
  }

  void remove(String toyId) {
    if (_toyIds.remove(toyId)) {
      debugPrint('Cart: Removed toy ID: $toyId. Remaining: ${_toyIds.length}');
      _saveToStorage();
      notifyListeners();
    }
  }

  void clear() {
    _toyIds.clear();
    debugPrint('Cart: Cleared all items');
    _saveToStorage();
    notifyListeners();
  }
  
  bool contains(String toyId) {
    return _toyIds.contains(toyId);
  }
}