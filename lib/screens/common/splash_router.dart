import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/session_model.dart';
import '../user/phone_login_screen.dart';
import '../user/shop_screen.dart';
import '../admin/admin_home_screen.dart';

class SplashRouter extends StatefulWidget {
  const SplashRouter({super.key});
  @override
  State<SplashRouter> createState() => _SplashRouterState();
}

class _SplashRouterState extends State<SplashRouter> {
  @override
  void initState() {
    super.initState();
    _route();
  }

  Future<void> _route() async {
    await Future.delayed(const Duration(milliseconds: 300));
    final u = FirebaseAuth.instance.currentUser;
    if (u == null) {
      if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const PhoneLoginScreen()));
      return;
    }
    final doc = await FirebaseFirestore.instance.collection('users').doc(u.uid).get();
    final role = (doc.data() ?? {})['role'] ?? 'user';
    context.read<SessionModel>().setUser(uid: u.uid, phone: u.phone);
    if (role == 'admin') {
      if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AdminHomeScreen()));
    } else {
      if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ShopScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}

extension on User {
  get phone => null;
}
