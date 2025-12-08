import 'package:flutter/material.dart';
import '../../services/supabase_service.dart';
import '../../models/order.dart';

class AdminAnalyticsScreen extends StatefulWidget {
  const AdminAnalyticsScreen({super.key});

  @override
  State<AdminAnalyticsScreen> createState() => _AdminAnalyticsScreenState();
}

class _AdminAnalyticsScreenState extends State<AdminAnalyticsScreen> {
  final SupabaseService _supabaseService = SupabaseService();
  bool _isLoading = true;
  
  // Analytics data
  int _totalOrders = 0;
  int _activeOrders = 0;
  int _completedOrders = 0;
  int _pendingOrders = 0;
  int _cancelledOrders = 0;
  int _totalUsers = 0;
  int _totalToys = 0;
  int _toysInStock = 0;
  
  // Order data by date
  Map<String, int> _ordersByDate = {};
  String _timePeriod = 'Month';
  
  @override
  void initState() {
    super.initState();
    _loadAnalytics();
  }
  
  Future<void> _loadAnalytics() async {
    setState(() => _isLoading = true);
    
    try {
      // Load all orders
      final orders = await _supabaseService.watchOrders().first;
      
      // Count orders by status
      _totalOrders = orders.length;
      _activeOrders = orders.where((order) => order.status == 'active').length;
      _completedOrders = orders.where((order) => order.status == 'completed').length;
      _pendingOrders = orders.where((order) => order.status == 'pending').length;
      _cancelledOrders = orders.where((order) => order.status == 'cancelled').length;
      
      // Calculate orders by date
      _ordersByDate = _calculateOrdersByDate(orders);
      
      // Load users
      final users = await _supabaseService.getAllUsers();
      _totalUsers = users.length;
      
      // Load toys
      final toys = await _supabaseService.watchToys().first;
      _totalToys = toys.length;
      
      // Calculate toys in stock (as a placeholder)
      _toysInStock = _totalToys - _activeOrders;
      if (_toysInStock < 0) _toysInStock = 0;
      
      setState(() => _isLoading = false);
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorSnackBar('Failed to load analytics: ${e.toString()}');
    }
  }
  
  Map<String, int> _calculateOrdersByDate(List<RentalOrder> orders) {
    final Map<String, int> result = {};
    
    // Determine date range based on selected time period
    final DateTime now = DateTime.now();
    DateTime startDate;
    
    switch (_timePeriod) {
      case 'Week':
        startDate = now.subtract(const Duration(days: 7));
        break;
      case 'Month':
        startDate = DateTime(now.year, now.month - 1, now.day);
        break;
      case 'Year':
        startDate = DateTime(now.year - 1, now.month, now.day);
        break;
      default:
        startDate = DateTime(now.year, now.month - 1, now.day);
    }
    
    // Initialize all dates in range with zero counts
    for (int i = 0; i <= now.difference(startDate).inDays; i++) {
      final date = startDate.add(Duration(days: i));
      final dateStr = _formatDateShort(date);
      result[dateStr] = 0;
    }
    
    // Count orders per day
    for (final order in orders) {
      if (order.createdAt.isAfter(startDate) && order.createdAt.isBefore(now)) {
        final dateStr = _formatDateShort(order.createdAt);
        result[dateStr] = (result[dateStr] ?? 0) + 1;
      }
    }
    
    return result;
  }
  
  String _formatDateShort(DateTime date) {
    return '${date.day}/${date.month}';
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAnalytics,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stats Overview Cards
                  Text(
                    'Business Overview',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildStatsGrid(),
                  
                  const SizedBox(height: 32),
                  
                  // Order Status Distribution
                  Text(
                    'Order Status Distribution',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildOrderStatusCards(),
                  
                  const SizedBox(height: 32),
                  
                  // Orders by Date
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(        
                        'Orders Trend',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(value: 'Week', label: Text('Week')),
                          ButtonSegment(value: 'Month', label: Text('Month')),
                          ButtonSegment(value: 'Year', label: Text('Year')),
                        ],
                        selected: {_timePeriod},
                        onSelectionChanged: (Set<String> newSelection) {
                          setState(() {
                            _timePeriod = newSelection.first;
                            _loadAnalytics();
                          });
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildOrdersTable(),
                ],
              ),
            ),
    );
  }
  
  Widget _buildStatsGrid() {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Calculate columns for stats grid
        int crossAxisCount = 2; // Default
        if (constraints.maxWidth > 1200) {
          crossAxisCount = 4; // Large screens
        } else if (constraints.maxWidth > 800) {
          crossAxisCount = 3; // Tablets
        }
        
        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: crossAxisCount,
          childAspectRatio: 1.5,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          children: [
        _buildStatCard(
          title: 'Total Orders',
          value: _totalOrders.toString(),
          icon: Icons.shopping_bag,
          color: Colors.blue,
        ),
        _buildStatCard(
          title: 'Active Rentals',
          value: _activeOrders.toString(),
          icon: Icons.calendar_today,
          color: Colors.green,
        ),
        _buildStatCard(
          title: 'Total Users',
          value: _totalUsers.toString(),
          icon: Icons.people,
          color: Colors.purple,
        ),
        _buildStatCard(
          title: 'Toys In Stock',
          value: '$_toysInStock / $_totalToys',
          icon: Icons.toys,
          color: Colors.orange,
        ),
      ],
        );
      },
    );
  }
  
  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildOrderStatusCards() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatusCard(
                'Pending',
                _pendingOrders,
                Colors.amber,
                Icons.hourglass_empty,
                _totalOrders > 0 ? (_pendingOrders / _totalOrders) : 0,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatusCard(
                'Active',
                _activeOrders,
                Colors.green,
                Icons.play_circle_fill,
                _totalOrders > 0 ? (_activeOrders / _totalOrders) : 0,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildStatusCard(
                'Completed',
                _completedOrders,
                Colors.blue,
                Icons.check_circle,
                _totalOrders > 0 ? (_completedOrders / _totalOrders) : 0,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatusCard(
                'Cancelled',
                _cancelledOrders,
                Colors.red,
                Icons.cancel,
                _totalOrders > 0 ? (_cancelledOrders / _totalOrders) : 0,
              ),
            ),
          ],
        ),
      ],
    );
  }
  
  Widget _buildStatusCard(
    String status, 
    int count, 
    Color color, 
    IconData icon,
    double percentage,
  ) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 8),
                Text(
                  status,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              count.toString(),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: percentage,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
            const SizedBox(height: 4),
            Text(
              '${(percentage * 100).toStringAsFixed(0)}% of orders',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildOrdersTable() {
    if (_ordersByDate.isEmpty) {
      return const Center(
        child: Text(
          'No order data to display',
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }
    
    final sortedDates = _ordersByDate.keys.toList()..sort();
    
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Orders by Date',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('Date')),
                  DataColumn(label: Text('Order Count')),
                ],
                rows: sortedDates.map((date) {
                  return DataRow(
                    cells: [
                      DataCell(Text(date)),
                      DataCell(Text(_ordersByDate[date].toString())),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}