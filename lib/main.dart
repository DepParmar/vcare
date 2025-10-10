import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/environment.dart';
import 'core/service_locator.dart';
import 'screens/common/splash_router.dart';
import 'services/supabase_service.dart';
import 'state/cart_model.dart';
import 'state/session_model.dart';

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
        ChangeNotifierProvider(create: (_) => CartModel()),
        ChangeNotifierProvider(create: (_) => SessionModel()),
      ],
      child: MaterialApp(
        title: 'V Care',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          colorSchemeSeed: const Color(0xFF0D47A1),
          useMaterial3: true,
        ),
        debugShowCheckedModeBanner: false,
        home: const SplashRouter(),
      ),
    );
  }
}
