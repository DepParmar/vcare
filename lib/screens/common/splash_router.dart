import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/app_theme.dart';
import '../../services/supabase_service.dart';
import '../../state/session_model.dart';
import '../user/shop_screen.dart';
import '../admin/admin_home_screen.dart';

class SplashRouter extends StatefulWidget {
  const SplashRouter({super.key});
  @override
  State<SplashRouter> createState() => _SplashRouterState();
}

class _SplashRouterState extends State<SplashRouter> with SingleTickerProviderStateMixin {
  final _supabaseService = SupabaseService();
  late AnimationController _animationController;
  
  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    );
    
    _animationController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _route();
      }
    });
    
    _animationController.forward();
  }
  
  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _route() async {
    // Check for persisted user session - users stay logged in
    // No authentication required initially - users prompted to login at checkout
    
    final currentUser = _supabaseService.currentUser;
    
    if (currentUser != null) {
      debugPrint('Splash: Restoring session for ${currentUser.email}');
      
      try {
        // Get user data from Supabase if logged in
        final userData = await _supabaseService.client
          .from('users')
          .select('role')
          .eq('id', currentUser.id)
          .maybeSingle();

        final role = userData?['role'] ?? 'user';
        
        // Set session user (childName stored in orders, not users)
        if (mounted) {
          context.read<SessionModel>().setUser(
            uid: currentUser.id,
            email: currentUser.email,
          );
        }
        
        // Navigate based on role if user is logged in
        if (role == 'admin') {
          debugPrint('Splash: Admin user detected, navigating to admin home');
          if (mounted) {
            Navigator.pushReplacement(
              context, 
              MaterialPageRoute(builder: (_) => const AdminHomeScreen())
            );
            return;
          }
        }
        
        debugPrint('Splash: Regular user detected, navigating to shop');
      } catch (e) {
        print('Error in splash router: $e');
        // Continue to default shop screen navigation
      }
    } else {
      debugPrint('Splash: No persisted session found, showing shop as guest');
    }
    
    // Default navigation - go to shop screen (no login required)
    if (mounted) {
      Navigator.pushReplacement(
        context, 
        MaterialPageRoute(builder: (_) => const ShopScreen())
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppTheme.primaryColor.withOpacity(0.8),
                  AppTheme.secondaryColor.withOpacity(0.6),
                ],
              ),
            ),
            child: SafeArea(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
              // App Logo with animation
              Image.asset(
                'assets/logo.png',
                width: 180,
                height: 180,
              )
              .animate(controller: _animationController)
              .scale(
                begin: const Offset(0.6, 0.6),
                end: const Offset(1.0, 1.0),
                curve: Curves.easeOutBack,
                duration: 1200.ms,
              )
              .then()
              .shimmer(
                duration: 1800.ms,
                color: Colors.white.withOpacity(0.8),
              ),
              
              const SizedBox(height: 30),
              
              // App Name
              Text(
                'V Care',
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              )
              .animate(controller: _animationController)
              .fadeIn(delay: 300.ms, duration: 800.ms)
              .slide(begin: const Offset(0, 20), end: const Offset(0, 0), curve: Curves.easeOutQuad),
              
              const SizedBox(height: 10),
              
              // Tagline
              Text(
                'Toy Rental Service',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white.withOpacity(0.9),
                ),
              )
              .animate(controller: _animationController)
              .fadeIn(delay: 600.ms, duration: 800.ms)
              .slide(begin: const Offset(0, 20), end: const Offset(0, 0), curve: Curves.easeOutQuad),
              
              const SizedBox(height: 60),
              
              // Loading animation
              SizedBox(
                width: 80,
                height: 80,
                child: Lottie.network(
                  'https://assets5.lottiefiles.com/packages/lf20_usmfx6bp.json',
                ),
              ).animate(controller: _animationController)
                .fadeIn(delay: 900.ms, duration: 600.ms),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
