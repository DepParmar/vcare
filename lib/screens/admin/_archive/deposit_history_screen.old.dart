import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/app_theme.dart';
import '../../services/supabase_service.dart';

class DepositHistoryScreen extends StatefulWidget {
  const DepositHistoryScreen({super.key});

  @override
  State<DepositHistoryScreen> createState() => _DepositHistoryScreenState();
}

class _DepositHistoryScreenState extends State<DepositHistoryScreen> {
  final _supabase = SupabaseService();
  List<Map<String, dynamic>> _deposits = [];
  bool _isLoading = true;
  String _filterStatus = 'all';

  @override
  void initState() {
    super.initState();
    _loadDeposits();
  }

  Future<void> _loadDeposits() async {
    try {
      setState(() => _isLoading = true);
      
      var query = _supabase.client
          .from('deposit_history')
          .select('''
            *,
            users (
              phone,
              full_name,
              email
            )
          ''');
      
      if (_filterStatus != 'all') {
        query = query.eq('status', _filterStatus);
      }
      
      final response = await query.order('created_at', ascending: false);

      setState(() {
        _deposits = List<Map<String, dynamic>>.from(response);
        _isLoading = false;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading deposits: $e')),
      );
      setState(() => _isLoading = false);
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'confirmed':
        return Colors.green;
      case 'refunded':
        return Colors.blue;
      case 'pending':
      default:
        return Colors.orange;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'confirmed':
        return Icons.check_circle;
      case 'refunded':
        return Icons.replay;
      case 'pending':
      default:
        return Icons.pending;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Deposit History',
          style: TextStyle(
            color: AppTheme.primaryColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          PopupMenuButton<String>(
            icon: Icon(Icons.filter_list, color: AppTheme.primaryColor),
            onSelected: (value) {
              setState(() => _filterStatus = value);
              _loadDeposits();
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'all', child: Text('All')),
              const PopupMenuItem(value: 'pending', child: Text('Pending')),
              const PopupMenuItem(value: 'confirmed', child: Text('Confirmed')),
              const PopupMenuItem(value: 'refunded', child: Text('Refunded')),
            ],
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _deposits.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.account_balance_wallet_outlined,
                        size: 64,
                        color: AppTheme.textSecondaryLight,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No deposits found',
                        style: TextStyle(
                          fontSize: 18,
                          color: AppTheme.textSecondaryLight,
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadDeposits,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _deposits.length,
                    itemBuilder: (context, index) {
                      final deposit = _deposits[index];
                      final user = deposit['users'];
                      final amount = deposit['amount'];
                      final status = deposit['status'];
                      final createdAt = DateTime.parse(deposit['created_at']);
                      final updatedAt = deposit['updated_at'] != null
                          ? DateTime.parse(deposit['updated_at'])
                          : null;

                      return Card(
                        elevation: 2,
                        margin: const EdgeInsets.only(bottom: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: InkWell(
                          onTap: () => _showDepositDetails(deposit),
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      backgroundColor: _getStatusColor(status).withOpacity(0.2),
                                      child: Icon(
                                        _getStatusIcon(status),
                                        color: _getStatusColor(status),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            user['phone'] ?? 'Unknown',
                                            style: const TextStyle(
                                              fontSize: 16,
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
                                        ],
                                      ),
                                    ),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          '₹${amount.toStringAsFixed(2)}',
                                          style: const TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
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
                                      ],
                                    ),
                                  ],
                                ),
                                const Divider(height: 24),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.calendar_today,
                                      size: 16,
                                      color: AppTheme.textSecondaryLight,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Created: ${DateFormat('MMM dd, yyyy').format(createdAt)}',
                                      style: TextStyle(
                                        color: AppTheme.textSecondaryLight,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                                if (updatedAt != null) ...[
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.update,
                                        size: 16,
                                        color: AppTheme.textSecondaryLight,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Updated: ${DateFormat('MMM dd, yyyy').format(updatedAt)}',
                                        style: TextStyle(
                                          color: AppTheme.textSecondaryLight,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                                if (deposit['payment_method'] != null) ...[
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.payment,
                                        size: 16,
                                        color: AppTheme.textSecondaryLight,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Payment: ${deposit['payment_method']}',
                                        style: TextStyle(
                                          color: AppTheme.textSecondaryLight,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }

  void _showDepositDetails(Map<String, dynamic> deposit) {
    final user = deposit['users'];
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Deposit Details'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('User', user['full_name'] ?? 'Unknown'),
              _buildDetailRow('Phone', user['phone'] ?? 'N/A'),
              _buildDetailRow('Email', user['email'] ?? 'N/A'),
              const Divider(height: 24),
              _buildDetailRow('Amount', '₹${deposit['amount']}'),
              _buildDetailRow('Status', deposit['status'].toUpperCase()),
              if (deposit['payment_method'] != null)
                _buildDetailRow('Payment Method', deposit['payment_method']),
              if (deposit['transaction_id'] != null)
                _buildDetailRow('Transaction ID', deposit['transaction_id']),
              if (deposit['notes'] != null) ...[
                const SizedBox(height: 12),
                const Text(
                  'Notes:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(deposit['notes']),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: AppTheme.textSecondaryLight,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}