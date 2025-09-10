import 'package:flutter/foundation.dart';

class CartModel extends ChangeNotifier {
  final List<String> _toyIds = [];
  List<String> get toyIds => List.unmodifiable(_toyIds);

  void add(String toyId) {
    if (_toyIds.length >= 5) return;
    _toyIds.add(toyId);
    notifyListeners();
  }

  void remove(String toyId) {
    _toyIds.remove(toyId);
    notifyListeners();
  }

  void clear() {
    _toyIds.clear();
    notifyListeners();
  }
}
