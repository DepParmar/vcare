import 'package:flutter/material.dart';
import 'package:v_care/services/supabase_service.dart';
import 'package:v_care/core/app_theme.dart';

class AdminPaymentScreen extends StatefulWidget {
  const AdminPaymentScreen({super.key});

  @override
  State<AdminPaymentScreen> createState() => _AdminPaymentScreenState();
}

class _AdminPaymentScreenState extends State<AdminPaymentScreen> {
  final SupabaseService _supabaseService = SupabaseService();
  List<Map<String, dynamic>> _users = [];
  List<Map<String, dynamic>> _filteredUsers = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String _filterStatus = 'All'; // All, pending, paid, verified
  bool _ascending = true;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() => _isLoading = true);
    try {
      final response = await _supabaseService.client
          .from('users')
          .select()
          .order('deposit_amount', ascending: false);

      setState(() {
        _users = List<Map<String, dynamic>>.from(response);
        _applyFilters();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorSnackBar('Failed to load users: ${e.toString()}');
    }
  }

  void _applyFilters() {
    List<Map<String, dynamic>> result = List.from(_users);

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      result = result.where((user) {
        final name = (user['full_name'] ?? '').toString().toLowerCase();
        final phone = (user['phone'] ?? '').toString().toLowerCase();
        final email = (user['email'] ?? '').toString().toLowerCase();
        final query = _searchQuery.toLowerCase();
        return name.contains(query) || phone.contains(query) || email.contains(query);
      }).toList();
    }

    // Apply payment status filter
    if (_filterStatus != 'All') {
      result = result.where((user) {
        final status = (user['payment_status'] ?? 'pending').toString();
        return status.toLowerCase() == _filterStatus.toLowerCase();
      }).toList();
    }

    // Sort by deposit amount
    result.sort((a, b) {
      final depositA = (a['deposit_amount'] ?? 0) as int;
      final depositB = (b['deposit_amount'] ?? 0) as int;
      final comparison = depositB.compareTo(depositA);
      return _ascending ? -comparison : comparison;
    });

    setState(() {
      _filteredUsers = result;
    });
  }

  Future<void> _updatePaymentStatus(String userId, String newStatus) async {
    try {
      await _supabaseService.client
          .from('users')
          .update({
            'payment_status': newStatus,
            if (newStatus == 'verified') 'verified_by_admin': true,
            if (newStatus == 'paid' || newStatus == 'verified')
              'payment_date': DateTime.now().toIso8601String(),
          })
          .eq('id', userId);

      _loadUsers();
      if (mounted) {
        _showSuccessSnackBar('Payment status updated to $newStatus');
      }
    } catch (e) {
      _showErrorSnackBar('Failed to update status: $e');
    }
  }

  Future<void> _updateDepositAmount(String userId, int amount) async {
    try {
      await _supabaseService.client
          .from('users')
          .update({'deposit_amount': amount})
          .eq('id', userId);

      _loadUsers();
      if (mounted) {
        _showSuccessSnackBar('Deposit amount updated');
      }
    } catch (e) {
      _showErrorSnackBar('Failed to update deposit: $e');
    }
  }

  Future<void> _viewUserWishlist(String userId, String userName) async {
    try {
      final wishlist = await _supabaseService.client
          .from('wishlists')
          .select('toy_id, toys(id, name, price)')
          .eq('user_id', userId);

      if (mounted) {
        _showWishlistBottomSheet(userName, wishlist);
      }
    } catch (e) {
      _showErrorSnackBar('Failed to load wishlist: $e');
    }
  }

  void _showWishlistBottomSheet(String userName, List<dynamic> wishlist) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              child: Column(
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 12),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      "$userName's Wishlist",
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimaryLight,
                      ),
                    ),
                  ),
                  Expanded(
                    child: wishlist.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.favorite_border,
                                  size: 64,
                                  color: Colors.grey[300],
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'No wishlisted items',
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.separated(
                            controller: scrollController,
                            padding: const EdgeInsets.all(16),
                            itemCount: wishlist.length,
                            separatorBuilder: (context, index) => const Divider(),
                            itemBuilder: (context, index) {
                              final item = wishlist[index];
                              final toyData = item['toys'] as Map<String, dynamic>?;
                              final toyName = toyData?['name'] ?? 'Unknown Toy';
                              final toyPrice = toyData?['price'] ?? 0;

                              return ListTile(
                                leading: Icon(
                                  Icons.toys_outlined,
                                  color: AppTheme.primaryColor,
                                ),
                                title: Text(toyName),
                                subtitle: Text('₹$toyPrice per rental'),
                                trailing: const Icon(Icons.favorite, color: Colors.red),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showDepositEditDialog(String userId, int currentDeposit) {
    final controller = TextEditingController(text: currentDeposit.toString());

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Deposit Amount'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Deposit Amount (₹)',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.currency_rupee),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final newAmount = int.tryParse(controller.text) ?? currentDeposit;
              Navigator.pop(context);
              _updateDepositAmount(userId, newAmount);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showPaymentStatusMenu(String userId, String currentStatus) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Update Payment Status',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.schedule),
              title: const Text('Pending'),
              selected: currentStatus == 'pending',
              onTap: () {
                Navigator.pop(context);
                _updatePaymentStatus(userId, 'pending');
              },
            ),
            ListTile(
              leading: const Icon(Icons.check_circle_outline),
              title: const Text('Paid'),
              selected: currentStatus == 'paid',
              onTap: () {
                Navigator.pop(context);
                _updatePaymentStatus(userId, 'paid');
              },
            ),
            ListTile(
              leading: const Icon(Icons.verified),
              title: const Text('Verified'),
              selected: currentStatus == 'verified',
              onTap: () {
                Navigator.pop(context);
                _updatePaymentStatus(userId, 'verified');
              },
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'paid':
        return Colors.blue;
      case 'verified':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Icons.schedule;
      case 'paid':
        return Icons.check_circle_outline;
      case 'verified':
        return Icons.verified_user;
      default:
        return Icons.help;
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment Management'),
        backgroundColor: AppTheme.primaryColor,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadUsers,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Column(
        children: [
          // Search and filters bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Search by name, email or phone',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                      _applyFilters();
                    });
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    // Payment Status filter
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        decoration: InputDecoration(
                          labelText: 'Payment Status',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        value: _filterStatus,
                        items: const [
                          DropdownMenuItem(value: 'All', child: Text('All Status')),
                          DropdownMenuItem(value: 'pending', child: Text('Pending')),
                          DropdownMenuItem(value: 'paid', child: Text('Paid')),
                          DropdownMenuItem(value: 'verified', child: Text('Verified')),
                        ],
                        onChanged: (String? value) {
                          setState(() {
                            _filterStatus = value!;
                            _applyFilters();
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    IconButton(
                      icon: Icon(
                        _ascending ? Icons.arrow_upward : Icons.arrow_downward,
                        color: AppTheme.primaryColor,
                      ),
                      onPressed: () {
                        setState(() {
                          _ascending = !_ascending;
                          _applyFilters();
                        });
                      },
                      tooltip: _ascending ? 'Descending' : 'Ascending',
                    ),
                  ],
                ),
              ],
            ),
          ),
          // User list
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredUsers.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.no_accounts,
                              size: 64,
                              color: Colors.grey[300],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No users found',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: _filteredUsers.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final user = _filteredUsers[index];
                          final userId = user['id'] as String;
                          final fullName = (user['full_name'] ?? 'Unknown') as String;
                          final phone = (user['phone'] ?? '-') as String;
                          final deposit = (user['deposit_amount'] ?? 0) as int;
                          final status = (user['payment_status'] ?? 'pending') as String;

                          return Card(
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                children: [
                                  // Header: Name and deposit
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                                        child: Icon(
                                          Icons.person,
                                          color: AppTheme.primaryColor,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              fullName,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16,
                                              ),
                                            ),
                                            Text(
                                              phone,
                                              style: TextStyle(
                                                color: Colors.grey[600],
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            '₹$deposit',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 18,
                                              color: AppTheme.secondaryColor,
                                            ),
                                          ),
                                          Text(
                                            'Deposit',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey[600],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  // Status chip and buttons
                                  Row(
                                    children: [
                                      Chip(
                                        label: Text(status.toUpperCase()),
                                        backgroundColor: _getStatusColor(status).withOpacity(0.1),
                                        labelStyle: TextStyle(
                                          color: _getStatusColor(status),
                                          fontWeight: FontWeight.bold,
                                        ),
                                        avatar: Icon(
                                          _getStatusIcon(status),
                                          color: _getStatusColor(status),
                                          size: 18,
                                        ),
                                      ),
                                      const Spacer(),
                                      SizedBox(
                                        height: 32,
                                        child: OutlinedButton.icon(
                                          onPressed: () => _showDepositEditDialog(userId, deposit),
                                          icon: const Icon(Icons.edit, size: 16),
                                          label: const Text('Edit', style: TextStyle(fontSize: 12)),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      SizedBox(
                                        height: 32,
                                        child: OutlinedButton.icon(
                                          onPressed: () => _showPaymentStatusMenu(userId, status),
                                          icon: const Icon(Icons.update, size: 16),
                                          label: const Text('Status', style: TextStyle(fontSize: 12)),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      SizedBox(
                                        height: 32,
                                        child: OutlinedButton.icon(
                                          onPressed: () => _viewUserWishlist(userId, fullName),
                                          icon: const Icon(Icons.favorite, size: 16),
                                          label: const Text('Wishlist', style: TextStyle(fontSize: 12)),
                                        ),
                                      ),
                                    ],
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
