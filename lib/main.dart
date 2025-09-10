import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/common/splash_router.dart';
import 'state/cart_model.dart';
import 'state/session_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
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
