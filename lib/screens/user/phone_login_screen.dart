import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../state/session_model.dart';
import '../admin/admin_home_screen.dart';
import 'shop_screen.dart';

class PhoneLoginScreen extends StatefulWidget {
  const PhoneLoginScreen({super.key});

  @override
  State<PhoneLoginScreen> createState() => _PhoneLoginScreenState();
}

class _PhoneLoginScreenState extends State<PhoneLoginScreen> {
  final _phone = TextEditingController();
  final _child = TextEditingController();
  final _otp = TextEditingController();
  String? _verId;
  bool _sending = false;

  @override
  Widget build(BuildContext context) {
    final auth = AuthService();
    return Scaffold(
      appBar: AppBar(title: const Text('V Care – Login')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          TextField(controller: _child, decoration: const InputDecoration(labelText: "Enter child's name")),
          const SizedBox(height: 12),
          TextField(controller: _phone, decoration: const InputDecoration(labelText: 'Phone (+91...)')),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: _sending ? null : () async {
              setState(() => _sending = true);
              await auth.verifyPhone(
                phone: _phone.text.trim(),
                codeSent: (vid) {
                  setState(() {
                    _verId = vid;
                    _sending = false;
                  });
                },
                onError: (e) {
                  setState(() => _sending = false);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: \$e')));
                },
              );
            },
            child: const Text('Send OTP'),
          ),
          if (_verId != null) ...[
            const SizedBox(height: 8),
            TextField(controller: _otp, decoration: const InputDecoration(labelText: 'Enter OTP')),
            ElevatedButton(onPressed: () async {
              final user = await auth.signInWithOtp(_verId!, _otp.text.trim());
              if (user != null) {
                context.read<SessionModel>().setUser(uid: user.uid, phone: user.phone, childName: _child.text.trim());
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ShopScreen()));
              }
            }, child: const Text('Verify & Continue'))
          ],
          const Spacer(),
          TextButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminLoginScreen())), child: const Text('Admin login'))
        ]),
      ),
    );
  }
}

extension on User {
  get phone => null;
}

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});
  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Login')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          TextField(controller: _email, decoration: const InputDecoration(labelText: 'Email')),
          const SizedBox(height: 8),
          TextField(controller: _pass, decoration: const InputDecoration(labelText: 'Password'), obscureText: true),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: _loading ? null : () async {
            setState(() => _loading = true);
            try {
              await AuthService().signInAdmin(_email.text.trim(), _pass.text.trim());
              if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AdminHomeScreen()));
            } catch (e) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
            } finally {
              if (mounted) setState(() => _loading = false);
            }
          }, child: const Text('Login'))
        ]),
      ),
    );
  }
}
