import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  Future<void> verifyPhone({
    required String phone,
    required Function(String verificationId) codeSent,
    required Function onError,
  }) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: phone,
      verificationCompleted: (PhoneAuthCredential credential) async {
        await _auth.signInWithCredential(credential);
      },
      verificationFailed: (e) => onError(e),
      codeSent: (vid, token) => codeSent(vid),
      codeAutoRetrievalTimeout: (id) {},
    );
  }

  Future<User?> signInWithOtp(String verificationId, String smsCode) async {
    final credential = PhoneAuthProvider.credential(verificationId: verificationId, smsCode: smsCode);
    final userCred = await _auth.signInWithCredential(credential);
    final user = userCred.user;
    if (user != null) {
      final ref = _db.collection('users').doc(user.uid);
      final snap = await ref.get();
      if (!snap.exists) {
        await ref.set({'phone': user.phone, 'role': 'user', 'acceptedDisclaimer': false});
      }
    }
    return user;
  }

  Future<UserCredential> signInAdmin(String email, String password) async {
    return await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> signOut() => _auth.signOut();
}

extension on User {
  get phone => null;
}
