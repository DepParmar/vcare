// @deprecated - This file is no longer used in the application.
// Firebase authentication has been replaced by Supabase email magic link authentication.
// See email_login_screen.dart for the current implementation.

import 'package:flutter/material.dart';
import '../admin/admin_home_screen.dart';

/// @deprecated - This screen has been replaced by EmailLoginScreen
class PhoneLoginScreen extends StatefulWidget {
  const PhoneLoginScreen({super.key});

  @override
  State<PhoneLoginScreen> createState() => _PhoneLoginScreenState();
}

class _PhoneLoginScreenState extends State<PhoneLoginScreen> {
  @override
  void initState() {
    super.initState();
    // Navigate to the new screen immediately
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.of(context).pushReplacementNamed('/email-login');
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text('This screen is deprecated. Redirecting to email login...'),
      ),
    );
  }
}

/// @deprecated - This screen has been updated in EmailLoginScreen
class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});
  
  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  @override
  void initState() {
    super.initState();
    // Navigate to the new admin login immediately
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const AdminHomeScreen())
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text('This screen is deprecated. Redirecting to new admin login...'),
      ),
    );
  }
}