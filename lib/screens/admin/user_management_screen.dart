import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/app_theme.dart';
import '../../services/supabase_service.dart';
import 'deposit_settings_screen.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  final _supabase = SupabaseService();
  List<Map<String, dynamic>> _users = [];
  bool _isLoading = true;
  double _currentDepositAmount = 0;

  @override
  void initState() {
    super.initState();
    _loadDepositAmount();
    _loadUsers();
    _subscribeToUserUpdates();
  }

  Future<void> _loadDepositAmount() async {
    try {
      final settings = await _supabase.client
          .from('app_settings')
          .select('value')
          .eq('key', 'deposit_amount')
          .maybeSingle();

      if (settings != null && mounted) {
        setState(() {
          _currentDepositAmount = double.tryParse(settings['value'] ?? '0') ?? 0;
        });
      }
    } catch (e) {
      print('Error loading deposit amount: $e');
    }
  }

  Future<void> _loadUsers() async {
    try {
      setState(() => _isLoading = true);
      final response = await _supabase.client
          .from('users')
          .select('*')
          .eq('is_admin', false)
          .order('created_at', ascending: false);

      setState(() {
        _users = List<Map<String, dynamic>>.from(response);
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading users: $e')),
        );
      }
      setState(() => _isLoading = false);
    }
  }

  void _subscribeToUserUpdates() {
    _supabase.client
        .from('users')
        .stream(primaryKey: ['id'])
        .eq('is_admin', false)
        .listen((List<Map<String, dynamic>> data) {
          if (mounted) {
            _loadUsers();
          }
        });
  }

  Future<void> _markDepositPaid(String userId, double amount) async {
    try {
      await _supabase.client
          .from('users')
          .update({
            'deposit_paid': true,
            'deposit_amount': amount, // PostgreSQL DECIMAL will accept numeric values
            'deposit_paid_at': DateTime.now().toIso8601String(),
          })
          .eq('id', userId);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Deposit marked as paid'),
            backgroundColor: Colors.green,
          ),
        );
      }
      _loadUsers();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating deposit: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _markDepositRefunded(String userId) async {
    try {
      await _supabase.client
          .from('users')
          .update({
            'deposit_refunded': true,
            'deposit_refunded_at': DateTime.now().toIso8601String(),
          })
          .eq('id', userId);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Deposit marked as refunded'),
            backgroundColor: Colors.green,
          ),
        );
      }
      _loadUsers();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error refunding deposit: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _updateUserStatus(String userId, String status) async {
    try {
      await _supabase.client
          .from('users')
          .update({'status': status})
          .eq('id', userId);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('User ${status == 'active' ? 'activated' : 'blocked'}'),
            backgroundColor: status == 'active' ? Colors.green : Colors.red,
          ),
        );
      }
      _loadUsers();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating user status: $e')),
        );
      }
    }
  }

  Future<void> _deleteUser(String userId, String userPhone) async {
    try {
      // Check if user has any active orders
      final activeOrders = await _supabase.client
          .from('rental_orders')
          .select('id')
          .eq('user_id', userId)
          .inFilter('status', ['pending', 'confirmed']);

      if (activeOrders.isNotEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Cannot delete user with active orders. Please complete or cancel their orders first.'),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 4),
            ),
          );
        }
        return;
      }

      // Delete the user
      await _supabase.client
          .from('users')
          .delete()
          .eq('id', userId);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('User $userPhone deleted successfully'),
            backgroundColor: Colors.red,
          ),
        );
      }
      _loadUsers();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting user: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Color _getStatusColor(String? status) {
    switch (status) {
      case 'active':
        return Colors.green;
      case 'blocked':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'User Management',
          style: TextStyle(
            color: const Color.fromARGB(255, 255, 255, 255),
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
        automaticallyImplyLeading: false, // Remove back button (accessed via bottom nav)
        actions: [
          IconButton(
            icon: Icon(Icons.settings, color: AppTheme.primaryColor),
            tooltip: 'Deposit Settings',
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const DepositSettingsScreen(),
                ),
              );
              _loadDepositAmount(); // Reload after settings change
            },
          ),
          IconButton(
            icon: Icon(Icons.refresh, color: AppTheme.primaryColor),
            onPressed: _loadUsers,
          ),
        ],
      ),
      body: Column(
        children: [
          // Deposit Amount Info Banner
          if (_currentDepositAmount > 0)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.1),
                border: Border(
                  bottom: BorderSide(
                    color: AppTheme.primaryColor.withOpacity(0.3),
                  ),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: AppTheme.primaryColor,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Current deposit amount for first-time users: ₹${_currentDepositAmount.toStringAsFixed(0)}',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          
          // User List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _users.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.people_outline,
                              size: 64,
                              color: AppTheme.textSecondaryLight,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No users found',
                              style: TextStyle(
                                fontSize: 18,
                                color: AppTheme.textSecondaryLight,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _users.length,
                        itemBuilder: (context, index) {
                          final user = _users[index];
                          final status = user['status'] ?? 'active';
                          final depositPaid = user['deposit_paid'] ?? false;
                          final depositAmountRaw = user['deposit_amount'];
                          final depositAmount = depositAmountRaw != null 
                              ? double.tryParse(depositAmountRaw.toString()) ?? 0.0 
                              : 0.0;
                          final depositRefunded = user['deposit_refunded'] ?? false;
                          final depositPaidAt = user['deposit_paid_at'];
                          final depositRefundedAt = user['deposit_refunded_at'];

                          return Card(
                            elevation: 4,
                            margin: const EdgeInsets.only(bottom: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // User Info Header
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        backgroundColor: _getStatusColor(status),
                                        radius: 24,
                                        child: Text(
                                          (user['phone'] ?? 'U').toString().substring(0, 2),
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              user['phone'] ?? 'No phone',
                                              style: const TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              user['full_name'] ?? 'User',
                                              style: TextStyle(
                                                color: AppTheme.textSecondaryLight,
                                                fontSize: 14,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Row(
                                              children: [
                                                Container(
                                                  padding: const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 4,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: _getStatusColor(status).withOpacity(0.1),
                                                    borderRadius: BorderRadius.circular(12),
                                                  ),
                                                  child: Text(
                                                    status.toUpperCase(),
                                                    style: TextStyle(
                                                      color: _getStatusColor(status),
                                                      fontWeight: FontWeight.w600,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ),
                                                if (depositPaid) ...[
                                                  const SizedBox(width: 8),
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 4,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: Colors.green.withOpacity(0.1),
                                                      borderRadius: BorderRadius.circular(12),
                                                    ),
                                                    child: Row(
                                                      mainAxisSize: MainAxisSize.min,
                                                      children: [
                                                        Icon(
                                                          depositRefunded 
                                                              ? Icons.check_circle 
                                                              : Icons.attach_money,
                                                          size: 14,
                                                          color: Colors.green,
                                                        ),
                                                        const SizedBox(width: 4),
                                                        Text(
                                                          depositRefunded ? 'REFUNDED' : 'DEPOSIT PAID',
                                                          style: const TextStyle(
                                                            color: Colors.green,
                                                            fontWeight: FontWeight.w600,
                                                            fontSize: 12,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  
                                  // Deposit Information
                                  if (depositPaid) ...[
                                    const Divider(height: 24),
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.green.shade50,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: Colors.green.shade200,
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                'Deposit Amount:',
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  color: Colors.green.shade900,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                              Text(
                                                '₹${depositAmount.toStringAsFixed(0)}',
                                                style: TextStyle(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.green.shade700,
                                                ),
                                              ),
                                            ],
                                          ),
                                          if (depositPaidAt != null) ...[
                                            const SizedBox(height: 8),
                                            Text(
                                              'Paid on: ${DateFormat('MMM dd, yyyy').format(DateTime.parse(depositPaidAt))}',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.green.shade700,
                                              ),
                                            ),
                                          ],
                                          if (depositRefunded && depositRefundedAt != null) ...[
                                            const SizedBox(height: 8),
                                            Text(
                                              'Refunded on: ${DateFormat('MMM dd, yyyy').format(DateTime.parse(depositRefundedAt))}',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.green.shade700,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ],
                                  
                                  const SizedBox(height: 16),
                                  
                                  // Action Buttons
                                  if (!depositPaid) ...[
                                    ElevatedButton.icon(
                                      onPressed: () => _markDepositPaid(user['id'], _currentDepositAmount),
                                      icon: const Icon(Icons.check_circle),
                                      label: const Text('Mark Deposit Paid'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.green,
                                        foregroundColor: Colors.white,
                                        minimumSize: const Size(double.infinity, 48),
                                      ),
                                    ),
                                  ] else if (!depositRefunded) ...[
                                    OutlinedButton.icon(
                                      onPressed: () async {
                                        final confirm = await showDialog<bool>(
                                          context: context,
                                          builder: (context) => AlertDialog(
                                            title: const Text('Refund Deposit'),
                                            content: Text(
                                              'Are you sure you want to mark ₹${depositAmount.toStringAsFixed(0)} as refunded to this user?',
                                            ),
                                            actions: [
                                              TextButton(
                                                onPressed: () => Navigator.pop(context, false),
                                                child: const Text('Cancel'),
                                              ),
                                              ElevatedButton(
                                                onPressed: () => Navigator.pop(context, true),
                                                child: const Text('Refund'),
                                              ),
                                            ],
                                          ),
                                        );
                                        if (confirm == true) {
                                          _markDepositRefunded(user['id']);
                                        }
                                      },
                                      icon: const Icon(Icons.money_off),
                                      label: const Text('Mark as Refunded'),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: Colors.green,
                                        side: BorderSide(color: Colors.green, width: 2),
                                        minimumSize: const Size(double.infinity, 48),
                                      ),
                                    ),
                                  ],
                                  
                                  const SizedBox(height: 8),
                                  
                                  // Block/Unblock User
                                  OutlinedButton.icon(
                                    onPressed: () async {
                                      final newStatus = status == 'active' ? 'blocked' : 'active';
                                      final confirm = await showDialog<bool>(
                                        context: context,
                                        builder: (context) => AlertDialog(
                                          title: Text(status == 'active' ? 'Block User' : 'Activate User'),
                                          content: Text(
                                            status == 'active'
                                                ? 'Are you sure you want to block this user?'
                                                : 'Are you sure you want to activate this user?',
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () => Navigator.pop(context, false),
                                              child: const Text('Cancel'),
                                            ),
                                            ElevatedButton(
                                              onPressed: () => Navigator.pop(context, true),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: status == 'active' ? Colors.red : Colors.green,
                                              ),
                                              child: Text(status == 'active' ? 'Block' : 'Activate'),
                                            ),
                                          ],
                                        ),
                                      );
                                      if (confirm == true) {
                                        _updateUserStatus(user['id'], newStatus);
                                      }
                                    },
                                    icon: Icon(status == 'active' ? Icons.block : Icons.check),
                                    label: Text(status == 'active' ? 'Block User' : 'Activate User'),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: status == 'active' ? Colors.red : Colors.green,
                                      side: BorderSide(
                                        color: status == 'active' ? Colors.red : Colors.green,
                                        width: 2,
                                      ),
                                      minimumSize: const Size(double.infinity, 48),
                                    ),
                                  ),
                                  
                                  const SizedBox(height: 8),
                                  
                                  // Delete User
                                  OutlinedButton.icon(
                                    onPressed: () async {
                                      final userPhone = user['phone'] ?? 'User';
                                      final confirm = await showDialog<bool>(
                                        context: context,
                                        builder: (context) => AlertDialog(
                                          title: const Text('Delete User'),
                                          content: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text('Are you sure you want to permanently delete user $userPhone?'),
                                              const SizedBox(height: 16),
                                              Container(
                                                padding: const EdgeInsets.all(12),
                                                decoration: BoxDecoration(
                                                  color: Colors.red.shade50,
                                                  borderRadius: BorderRadius.circular(8),
                                                  border: Border.all(color: Colors.red.shade200),
                                                ),
                                                child: Row(
                                                  children: [
                                                    Icon(Icons.warning, color: Colors.red.shade700, size: 20),
                                                    const SizedBox(width: 8),
                                                    Expanded(
                                                      child: Text(
                                                        'This action cannot be undone!',
                                                        style: TextStyle(
                                                          color: Colors.red.shade900,
                                                          fontWeight: FontWeight.bold,
                                                          fontSize: 12,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () => Navigator.pop(context, false),
                                              child: const Text('Cancel'),
                                            ),
                                            ElevatedButton(
                                              onPressed: () => Navigator.pop(context, true),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.red,
                                              ),
                                              child: const Text('Delete'),
                                            ),
                                          ],
                                        ),
                                      );
                                      if (confirm == true) {
                                        _deleteUser(user['id'], userPhone);
                                      }
                                    },
                                    icon: const Icon(Icons.delete_forever),
                                    label: const Text('Delete User'),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.red.shade700,
                                      side: BorderSide(
                                        color: Colors.red.shade300,
                                        width: 1.5,
                                      ),
                                      minimumSize: const Size(double.infinity, 48),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
