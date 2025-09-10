import 'package:flutter/foundation.dart';

class SessionModel extends ChangeNotifier {
  String? uid;
  String? phone;
  String? childName;
  bool acceptedDisclaimer = false;

  void setUser({required String uid, String? phone, String? childName}) {
    this.uid = uid;
    this.phone = phone;
    this.childName = childName;
    notifyListeners();
  }

  void acceptDisclaimer() {
    acceptedDisclaimer = true;
    notifyListeners();
  }

  void clear() {
    uid = null;
    phone = null;
    childName = null;
    acceptedDisclaimer = false;
    notifyListeners();
  }
}
