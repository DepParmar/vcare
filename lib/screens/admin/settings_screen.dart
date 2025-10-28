import 'package:flutter/material.dart';
import '../../services/auth_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('NGO Profile', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height:8),
        const Text('Name: V Care Foundation'),
        const Text('Clinic Address: 12, Hope Street, Your City'),
        const Text('Contact: +91 90000 00000'),
        const Divider(height:32),
        const Text('App'),
        const SizedBox(height:8),
        const Text('Payments: Offline at clinic pickup'),
        const Text('Data retention: 6 months for rentals'),
        const Spacer(),
        Center(child: ElevatedButton.icon(
          onPressed: () async { 
            await AuthService().signOut(); 
            if (context.mounted && Navigator.canPop(context)) {
              Navigator.pop(context);
            }
          }, 
          icon: const Icon(Icons.logout), 
          label: const Text('Logout')
        ))
      ])),
    );
  }
}