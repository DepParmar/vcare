import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:page_transition/page_transition.dart';
import 'core/environment.dart';
import 'core/service_locator.dart';
import 'core/app_theme.dart';
import 'screens/common/splash_router.dart';
import 'services/supabase_service.dart';
import 'state/cart_model.dart';
import 'state/session_model.dart';
import 'state/wishlist_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Load environment variables
  await Environment.load();
  
  // Initialize Supabase
  await SupabaseService.initialize();
  
  // Initialize service locator for dependency injection
  ServiceLocator().initialize();
  
  runApp(const VCareApp());
}

class VCareApp extends StatelessWidget {
  const VCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) {
          final cart = CartModel();
          cart.init(); // Initialize cart from storage
          return cart;
        }),
        ChangeNotifierProvider(create: (_) => SessionModel()),
        ChangeNotifierProvider(create: (_) => WishlistModel()),
      ],
      child: MaterialApp(
        title: 'V Care',
        theme: AppTheme.lightTheme(),
        debugShowCheckedModeBanner: false,
        home: const SplashRouter(),
        // Custom page transitions
        onGenerateRoute: (settings) {
          switch (settings.name) {
            default:
              return PageTransition(
                type: PageTransitionType.fade,
                duration: const Duration(milliseconds: 300),
                child: settings.name == '/'
                    ? const SplashRouter()
                    : const SplashRouter(),
              );
          }
        },
      ),
    );
  }
}
