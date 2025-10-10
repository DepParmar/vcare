import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../admin/admin_home_screen.dart';

class EmailLoginScreen extends StatefulWidget {
  const EmailLoginScreen({super.key});

  @override
  State<EmailLoginScreen> createState() => _EmailLoginScreenState();
}

class _EmailLoginScreenState extends State<EmailLoginScreen> {
  final _email = TextEditingController();
  final _childName = TextEditingController();
  bool _sending = false;
  bool _magicLinkSent = false;

  @override
  Widget build(BuildContext context) {
    final auth = AuthService();
    
    return Scaffold(
      appBar: AppBar(title: const Text('V Care – Login')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          TextField(controller: _childName, decoration: const InputDecoration(labelText: "Enter child's name")),
          const SizedBox(height: 12),
          TextField(
            controller: _email, 
            decoration: const InputDecoration(labelText: 'Email address'),
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 12),
          if (!_magicLinkSent)
            ElevatedButton(
              onPressed: _sending 
                ? null 
                : () async {
                  setState(() => _sending = true);
                  try {
                    await auth.verifyPhone(
                      email: _email.text.trim(),
                      linkSent: (sessionId) {
                        // We'll set the user data after successful login
                        // The child name will be saved when the deep link is processed
                        
                        setState(() {
                          _magicLinkSent = true;
                          _sending = false;
                        });
                      },
                      onError: (e) {
                        setState(() => _sending = false);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error: $e'))
                        );
                      },
                    );
                    setState(() {
                      _magicLinkSent = true;
                      _sending = false;
                    });
                  } catch (e) {
                    setState(() => _sending = false);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error: $e'))
                    );
                  }
                },
              child: const Text('Send Magic Link'),
            )
          else
            Column(
              children: [
                const Icon(Icons.check_circle, color: Colors.green, size: 48),
                const SizedBox(height: 16),
                const Text(
                  'Magic link sent!',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'We\'ve sent a magic link to ${_email.text.trim()}',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Check your email and click the link to sign in',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _magicLinkSent = false;
                    });
                  },
                  child: const Text('Send Again'),
                ),
              ],
            ),
          const Spacer(),
          TextButton(
            onPressed: () => Navigator.push(
              context, 
              MaterialPageRoute(builder: (_) => const AdminLoginScreen())
            ), 
            child: const Text('Admin login')
          )
        ]),
      ),
    );
  }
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