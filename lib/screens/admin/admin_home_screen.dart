import 'package:flutter/material.dart';
import '../../services/supabase_service.dart';
import '../../core/app_theme.dart';
import 'add_toy_screen.dart';
import 'settings_screen.dart';
import 'toy_management_screen.dart';
import 'user_management_screen.dart';
import 'order_management_screen.dart';
import 'admin_analytics_screen.dart';
import 'admin_payment_screen.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('V Care – Admin Dashboard'),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome, Admin',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Manage your toy rental business from here',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 24),
            
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // Calculate columns for admin dashboard
                  int crossAxisCount = 2; // Default
                  if (constraints.maxWidth > 1200) {
                    crossAxisCount = 4; // Large screens
                  } else if (constraints.maxWidth > 800) {
                    crossAxisCount = 3; // Tablets
                  }
                  
                  return GridView.count(
                    crossAxisCount: crossAxisCount,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    children: [
                  _buildDashboardCard(
                    context,
                    icon: Icons.shopping_bag,
                    title: 'Orders',
                    subtitle: 'Manage rental orders',
                    color: Colors.blue,
                    onTap: () => Navigator.push(
                      context, 
                      MaterialPageRoute(builder: (_) => const OrderManagementScreen())
                    ),
                  ),
                  _buildDashboardCard(
                    context,
                    icon: Icons.toys,
                    title: 'Toys',
                    subtitle: 'Inventory management',
                    color: Colors.orange,
                    onTap: () => Navigator.push(
                      context, 
                      MaterialPageRoute(builder: (_) => const ToyManagementScreen())
                    ),
                  ),
                  _buildDashboardCard(
                    context,
                    icon: Icons.people,
                    title: 'Users',
                    subtitle: 'Manage user accounts',
                    color: Colors.green,
                    onTap: () => Navigator.push(
                      context, 
                      MaterialPageRoute(builder: (_) => const UserManagementScreen())
                    ),
                  ),
                  _buildDashboardCard(
                    context,
                    icon: Icons.payment,
                    title: 'Payments',
                    subtitle: 'Manage deposits & wishlists',
                    color: Colors.deepPurple,
                    onTap: () => Navigator.push(
                      context, 
                      MaterialPageRoute(builder: (_) => const AdminPaymentScreen())
                    ),
                  ),
                  _buildDashboardCard(
                    context,
                    icon: Icons.bar_chart,
                    title: 'Analytics',
                    subtitle: 'Business insights',
                    color: Colors.purple,
                    onTap: () => Navigator.push(
                      context, 
                      MaterialPageRoute(builder: (_) => const AdminAnalyticsScreen())
                    ),
                  ),
                  _buildDashboardCard(
                    context,
                    icon: Icons.add_circle,
                    title: 'Add Toy',
                    subtitle: 'Add new inventory',
                    color: Colors.red,
                    onTap: () => Navigator.push(
                      context, 
                      MaterialPageRoute(builder: (_) => const AddToyScreen())
                    ),
                  ),
                  _buildDashboardCard(
                    context,
                    icon: Icons.settings,
                    title: 'Settings',
                    subtitle: 'App configuration',
                    color: Colors.teal,
                    onTap: () => Navigator.push(
                      context, 
                      MaterialPageRoute(builder: (_) => const SettingsScreen())
                    ),
                  ),
                ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
      drawer: _buildAdminDrawer(context),
    );
  }
  
  Widget _buildDashboardCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 48, color: color),
              const SizedBox(height: 12),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildAdminDrawer(BuildContext context) {
    final auth = SupabaseService();
    
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: AppTheme.primaryColor,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CircleAvatar(
                  backgroundColor: Colors.white,
                  radius: 32,
                  child: Icon(Icons.admin_panel_settings, size: 40, color: AppTheme.primaryColor),
                ),
                const SizedBox(height: 10),
                Text(
                  'V Care Admin',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  auth.currentUser?.email ?? 'admin@vcare.com',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard),
            title: const Text('Dashboard'),
            onTap: () {
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.shopping_bag),
            title: const Text('Order Management'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context, 
                MaterialPageRoute(builder: (_) => const OrderManagementScreen())
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.toys),
            title: const Text('Toy Management'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context, 
                MaterialPageRoute(builder: (_) => const ToyManagementScreen())
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.people),
            title: const Text('User Management'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context, 
                MaterialPageRoute(builder: (_) => const UserManagementScreen())
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.bar_chart),
            title: const Text('Analytics'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context, 
                MaterialPageRoute(builder: (_) => const AdminAnalyticsScreen())
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Settings'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context, 
                MaterialPageRoute(builder: (_) => const SettingsScreen())
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign Out'),
            onTap: () async {
              await auth.signOut();
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false);
              }
            },
          ),
        ],
      ),
    );
  }
}
