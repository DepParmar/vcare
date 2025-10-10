import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/supabase_service.dart';
import '../../state/session_model.dart';
import '../user/email_login_screen.dart';
import '../user/shop_screen.dart';
import '../admin/admin_home_screen.dart';

class SplashRouter extends StatefulWidget {
  const SplashRouter({super.key});
  @override
  State<SplashRouter> createState() => _SplashRouterState();
}

class _SplashRouterState extends State<SplashRouter> {
  final _supabaseService = SupabaseService();
  
  @override
  void initState() {
    super.initState();
    _route();
  }

  Future<void> _route() async {
    await Future.delayed(const Duration(milliseconds: 300));
    
    final currentUser = _supabaseService.currentUser;
    
    if (currentUser == null) {
      if (mounted) {
        Navigator.pushReplacement(
          context, 
          MaterialPageRoute(builder: (_) => const EmailLoginScreen())
        );
      }
      return;
    }
    
    try {
      // Get user data from Supabase
      final userData = await _supabaseService.client
        .from('users')
        .select('role')
        .eq('id', currentUser.id)
        .maybeSingle();

      final role = userData?['role'] ?? 'user';
      
      // Set session user
      context.read<SessionModel>().setUser(
        uid: currentUser.id,
        email: currentUser.email,
      );
      
      // Navigate based on role
      if (role == 'admin') {
        if (mounted) {
          Navigator.pushReplacement(
            context, 
            MaterialPageRoute(builder: (_) => const AdminHomeScreen())
          );
        }
      } else {
        if (mounted) {
          Navigator.pushReplacement(
            context, 
            MaterialPageRoute(builder: (_) => const ShopScreen())
          );
        }
      }
    } catch (e) {
      print('Error in splash router: $e');
      // Default to user role on error
      if (mounted) {
        Navigator.pushReplacement(
          context, 
          MaterialPageRoute(builder: (_) => const ShopScreen())
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
