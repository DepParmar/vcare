import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CartModel extends ChangeNotifier {
  final List<String> _toyIds = [];
  static const String _cartKey = 'shopping_cart';
  bool _isInitialized = false;
  
  List<String> get toyIds => List.unmodifiable(_toyIds);

  // Initialize cart from storage
  Future<void> init() async {
    if (_isInitialized) return;
    
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<String>? savedCart = prefs.getStringList(_cartKey);
      if (savedCart != null) {
        _toyIds.clear();
        _toyIds.addAll(savedCart);
        debugPrint('Cart: Loaded ${_toyIds.length} items from storage');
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
      _saveToStorage();
      notifyListeners();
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