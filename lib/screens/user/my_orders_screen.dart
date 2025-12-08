import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../services/supabase_service.dart';
import '../../state/session_model.dart';
import '../../core/app_theme.dart';

class MyOrdersScreen extends StatefulWidget {
  const MyOrdersScreen({super.key});

  @override
  State<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen> {
  final SupabaseService _supabaseService = SupabaseService();
  double _depositAmount = 0;

  @override
  void initState() {
    super.initState();
    _loadDepositAmount();
  }

  Future<void> _loadDepositAmount() async {
    try {
      final settings = await _supabaseService.client
          .from('app_settings')
          .select('value')
          .eq('key', 'deposit_amount')
          .maybeSingle();

      if (settings != null && mounted) {
        setState(() {
          _depositAmount = double.tryParse(settings['value']?.toString() ?? '0') ?? 0;
        });
      }
    } catch (e) {
      print('Error loading deposit amount for MyOrders: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionModel>();
    final userId = session.uid;

    if (userId == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('My Orders'),
          backgroundColor: Colors.white,
          elevation: 0,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.login_outlined,
                size: 80,
                color: AppTheme.textSecondaryLight,
              ),
              const SizedBox(height: 16),
              Text(
                'Please login to view your orders',
                style: TextStyle(
                  fontSize: 16,
                  color: AppTheme.textSecondaryLight,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Orders'),
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 3,
        shadowColor: AppTheme.primaryColor.withOpacity(0.2),
        actions: [
          if (_depositAmount > 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.primaryColor.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.account_balance_wallet, size: 16, color: AppTheme.primaryColor),
                    const SizedBox(width: 6),
                    Text(
                      'Deposit ₹${_depositAmount.toStringAsFixed(0)}',
                      style: TextStyle(
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ⚠️ SECTION 1: Show incomplete rentals with alert
            FutureBuilder<List<Map<String, dynamic>>>(
              future: _fetchIncompleteRentals(userId),
              builder: (context, incompleteSnapshot) {
                if (incompleteSnapshot.hasData && incompleteSnapshot.data!.isNotEmpty) {
                  final incompleteRentals = incompleteSnapshot.data!;
                  return Container(
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      border: Border.all(color: Colors.orange, width: 2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.warning_amber_rounded,
                              color: Colors.orange,
                              size: 24,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                '${incompleteRentals.length} Pending Rental${incompleteRentals.length > 1 ? 's' : ''}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: Colors.orange,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Complete your rental by verifying with OTP to confirm booking.',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppTheme.textSecondaryLight,
                          ),
                        ),
                        const SizedBox(height: 16),
                        // List incomplete rentals
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: incompleteRentals.length,
                          itemBuilder: (context, index) {
                            final rental = incompleteRentals[index];
                            final toy = rental['toys'] as Map<String, dynamic>?;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _buildIncompleteRentalCard(rental, toy, context),
                            );
                          },
                        ),
                      ],
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
            
            // ✅ SECTION 2: Show completed rentals
            FutureBuilder<List<Map<String, dynamic>>>(
              future: _fetchUserOrders(userId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: CircularProgressIndicator(
                      color: AppTheme.primaryColor,
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 60,
                          color: AppTheme.error,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Error loading orders',
                          style: TextStyle(
                            fontSize: 16,
                            color: AppTheme.textSecondaryLight,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          snapshot.error.toString(),
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondaryLight,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                }

                final orders = snapshot.data ?? [];

                if (orders.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.shopping_bag_outlined,
                          size: 80,
                          color: AppTheme.textSecondaryLight,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No orders yet',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimaryLight,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Start renting toys to see your orders here',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppTheme.textSecondaryLight,
                          ),
                        ),
                      ],
                    ).animate()
                      .fadeIn(duration: 600.ms)
                      .scale(begin: const Offset(0.8, 0.8), duration: 600.ms),
                  );
                }

                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: orders.length,
                    itemBuilder: (context, index) {
                      final order = orders[index];
                      return _buildOrderCard(order)
                          .animate(delay: (index * 50).ms)
                          .fadeIn(duration: 400.ms)
                          .slideY(begin: 0.2, end: 0, duration: 400.ms);
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<List<Map<String, dynamic>>> _fetchUserOrders(String userId) async {
    try {
      final response = await _supabaseService.client
          .from('rental_orders')
          .select('''
            id,
            child_name,
            child_age,
            rental_start_date,
            rental_end_date,
            total_amount,
            status,
            created_at,
            toys:toy_id (
              id,
              name,
              image_url,
              price
            )
          ''')
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error fetching orders: $e');
      rethrow;
    }
  }
  
  /// Get pending/incomplete rentals that need OTP verification or completion
  Future<List<Map<String, dynamic>>> _fetchIncompleteRentals(String userId) async {
    try {
      final response = await _supabaseService.client
          .from('rental_orders')
          .select('''
            id,
            child_name,
            rental_start_date,
            rental_end_date,
            total_amount,
            status,
            created_at,
            toys:toy_id (
              id,
              name,
              image_url,
              price
            )
          ''')
          .eq('user_id', userId)
          .eq('status', 'incomplete') // Only incomplete rentals
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error fetching incomplete rentals: $e');
      return [];
    }
  }

  /// Build card for incomplete/pending rental with "Complete Order" button
  Widget _buildIncompleteRentalCard(
    Map<String, dynamic> rental,
    Map<String, dynamic>? toy,
    BuildContext context,
  ) {
    final startDate = rental['rental_start_date'] != null
        ? DateTime.parse(rental['rental_start_date'] as String)
        : null;
    final endDate = rental['rental_end_date'] != null
        ? DateTime.parse(rental['rental_end_date'] as String)
        : null;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Toy info
          if (toy != null)
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: toy['image_url'] != null && toy['image_url'].toString().isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: toy['image_url'].toString().split('||').first,
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(
                            color: AppTheme.backgroundLight,
                            child: const Center(
                              child: CircularProgressIndicator(strokeWidth: 1.5),
                            ),
                          ),
                          errorWidget: (context, url, error) => Container(
                            color: AppTheme.backgroundLight,
                            child: Icon(
                              Icons.toys_outlined,
                              color: AppTheme.textSecondaryLight,
                            ),
                          ),
                        )
                      : Container(
                          width: 50,
                          height: 50,
                          color: AppTheme.backgroundLight,
                          child: Icon(
                            Icons.toys_outlined,
                            color: AppTheme.textSecondaryLight,
                          ),
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        toy['name'] as String? ?? 'Unknown Toy',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'For: ${rental['child_name']}',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondaryLight,
                        ),
                      ),
                      const SizedBox(height: 2),
                      if (startDate != null && endDate != null)
                        Text(
                          '${DateFormat('MMM dd').format(startDate)} - ${DateFormat('MMM dd').format(endDate)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondaryLight,
                          ),
                        ),
                    ],
                  ),
                ),
                Text(
                  '₹${rental['total_amount']}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.secondaryColor,
                  ),
                ),
              ],
            ),
          
          const SizedBox(height: 12),
          
          // Complete Order button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.verified_user),
              label: const Text('Complete with OTP'),
              onPressed: () {
                // Show alert and confirm
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Complete Rental Order?'),
                    content: Text(
                      'You will receive an OTP to verify and complete this rental booking for ${toy?['name'] ?? 'this toy'}.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context); // Close alert
                          // Navigate to phone auth screen to complete verification
                          // For now, just show a message
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Redirecting to phone verification...'),
                              duration: Duration(seconds: 2),
                            ),
                          );
                          // TODO: Navigate to PhoneAuthScreen with pending rental details
                        },
                        child: const Text('Continue'),
                      ),
                    ],
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(Map<String, dynamic> order) {
    final toy = order['toys'] as Map<String, dynamic>?;
    final status = order['status'] as String? ?? 'pending';
    final createdAt = DateTime.parse(order['created_at'] as String);
    final startDate = order['rental_start_date'] != null
        ? DateTime.parse(order['rental_start_date'] as String)
        : null;
    final endDate = order['rental_end_date'] != null
        ? DateTime.parse(order['rental_end_date'] as String)
        : null;

    Color statusColor;
    IconData statusIcon;
    switch (status.toLowerCase()) {
      case 'confirmed':
        statusColor = AppTheme.success;
        statusIcon = Icons.check_circle;
        break;
      case 'pending':
        statusColor = Colors.orange;
        statusIcon = Icons.pending;
        break;
      case 'completed':
        statusColor = Colors.blue;
        statusIcon = Icons.check_circle_outline;
        break;
      case 'cancelled':
        statusColor = AppTheme.error;
        statusIcon = Icons.cancel;
        break;
      default:
        statusColor = AppTheme.textSecondaryLight;
        statusIcon = Icons.help_outline;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Order #${order['id'].toString().substring(0, 8)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIcon, size: 16, color: statusColor),
                      const SizedBox(width: 4),
                      Text(
                        status.toUpperCase(),
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            
            // Toy info
            if (toy != null)
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: toy['image_url'] != null && toy['image_url'].toString().isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: toy['image_url'].toString().split('||').first,
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              color: AppTheme.backgroundLight,
                              child: const Center(
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                            ),
                            errorWidget: (context, url, error) => Container(
                              color: AppTheme.backgroundLight,
                              child: Icon(
                                Icons.toys_outlined,
                                color: AppTheme.textSecondaryLight,
                              ),
                            ),
                          )
                        : Container(
                            width: 60,
                            height: 60,
                            color: AppTheme.backgroundLight,
                            child: Icon(
                              Icons.toys_outlined,
                              color: AppTheme.textSecondaryLight,
                            ),
                          ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          toy['name'] as String? ?? 'Unknown Toy',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'For: ${order['child_name']} (${order['child_age']} yrs)',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppTheme.textSecondaryLight,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '₹${order['total_amount']}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.secondaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 8),
            
            // Dates
            Row(
              children: [
                Icon(Icons.calendar_today, size: 16, color: AppTheme.textSecondaryLight),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ordered: ${DateFormat('MMM dd, yyyy').format(createdAt)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondaryLight,
                        ),
                      ),
                      if (startDate != null && endDate != null)
                        Text(
                          'Rental: ${DateFormat('MMM dd').format(startDate)} - ${DateFormat('MMM dd, yyyy').format(endDate)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondaryLight,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
