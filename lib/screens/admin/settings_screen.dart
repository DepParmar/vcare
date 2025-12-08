import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../debug/cart_debug_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        automaticallyImplyLeading: false, // Remove back button (accessed via bottom nav)
      ),
      body: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('VCare Profile', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height:8),
        const Text('Name: V Care '),
        const Text('Clinic Address: 12, Hope Street, Your City'),
        const Text('Contact: +91 90000 00000'),
        const Divider(height:32),
        const Text('Terms and Conditions'),
        const SizedBox(height:8),
        const Text('Payments: Offline at clinic pickup'),
        const Text('Data retention: 15 days for rentals'),
        const Divider(height:32),
        
        // Debug Section
        Card(
          color: Colors.orange.shade50,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.bug_report, color: Colors.orange.shade700),
                    const SizedBox(width: 8),
                    Text(
                      'Debug Tools',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.orange.shade700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const CartDebugScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.shopping_cart),
                    label: const Text('Cart Debug Info'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        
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