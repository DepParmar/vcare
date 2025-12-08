import 'package:flutter/material.dart';
import '../../services/supabase_service.dart';
import '../../models/order.dart';
// import '../../core/app_theme.dart';

class OrderManagementScreen extends StatefulWidget {
  const OrderManagementScreen({super.key});

  @override
  State<OrderManagementScreen> createState() => _OrderManagementScreenState();
}

class _OrderManagementScreenState extends State<OrderManagementScreen> {
  final SupabaseService _supabaseService = SupabaseService();
  List<RentalOrder> _orders = [];
  List<RentalOrder> _filteredOrders = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String _filterStatus = 'All';
  String _sortBy = 'date';
  bool _ascending = false; // Default to newest first
  
  // Selected order for view/edit
  RentalOrder? _selectedOrder;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    setState(() => _isLoading = true);
    
    try {
      // Listen to the stream of orders
      _supabaseService.watchOrders().listen((orders) {
        if (mounted) {
          setState(() {
            _orders = orders;
            _applyFilters();
            _isLoading = false;
          });
        }
      });
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        _showErrorSnackBar('Failed to load orders: ${e.toString()}');
      }
    }
  }

  void _applyFilters() {
    List<RentalOrder> result = List.from(_orders);
    
    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      result = result.where((order) => 
        order.id.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        order.userId.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        order.childName.toLowerCase().contains(_searchQuery.toLowerCase())
      ).toList();
    }
    
    // Apply status filter
    if (_filterStatus != 'All') {
      result = result.where((order) => order.status == _filterStatus.toLowerCase()).toList();
    }
    
    // Apply sorting
    result.sort((a, b) {
      int compareResult;
      switch (_sortBy) {
        case 'date':
          compareResult = a.createdAt.compareTo(b.createdAt);
          break;
        case 'status':
          compareResult = a.status.compareTo(b.status);
          break;
        case 'duration':
          // Use pickup date for duration comparison
          final aDuration = a.pickupDate != null ? a.pickupDate!.difference(a.createdAt).inDays : 0;
          final bDuration = b.pickupDate != null ? b.pickupDate!.difference(b.createdAt).inDays : 0;
          compareResult = aDuration.compareTo(bDuration);
          break;
        case 'price':
          // We don't have price in the model, so we'll use toyIds length as a proxy
          compareResult = a.toyIds.length.compareTo(b.toyIds.length);
          break;
        default:
          compareResult = a.createdAt.compareTo(b.createdAt);
      }
      
      return _ascending ? compareResult : -compareResult;
    });
    
    setState(() {
      _filteredOrders = result;
    });
  }

  void _showOrderDetails(RentalOrder order) async {
    setState(() {
      _selectedOrder = order;
    });
    
    _showOrderBottomSheet();
  }

  Future<void> _updateOrderStatus(String newStatus) async {
    try {
      await _supabaseService.setOrderStatus(_selectedOrder!.id, newStatus);
      if (mounted) {
        Navigator.pop(context); // Close bottom sheet
        _showSuccessSnackBar('Order status updated successfully');
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar('Failed to update order status: ${e.toString()}');
      }
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _getStatusChipColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'amber';
      case 'active':
        return 'green';
      case 'completed':
        return 'blue';
      case 'cancelled':
        return 'red';
      default:
        return 'grey';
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

  void _showOrderBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: const EdgeInsets.all(16),
              height: MediaQuery.of(context).size.height * 0.7,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Order Details',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const Divider(),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ListTile(
                            title: const Text('Order ID'),
                            subtitle: Text(_selectedOrder!.id),
                          ),
                          ListTile(
                            title: const Text('User'),
                            subtitle: FutureBuilder(
                              future: _supabaseService.getUserById(_selectedOrder!.userId),
                              builder: (context, snapshot) {
                                if (snapshot.connectionState == ConnectionState.waiting) {
                                  return const Text('Loading...');
                                }
                                if (snapshot.hasError || !snapshot.hasData) {
                                  return Text('User ID: ${_selectedOrder!.userId}');
                                }
                                return Text(snapshot.data!.fullName);
                              },
                            ),
                            trailing: const Icon(Icons.person),
                          ),
                          ListTile(
                            title: const Text('Toy'),
                            subtitle: FutureBuilder(
                              future: _supabaseService.getToysByIds(_selectedOrder!.toyIds),
                              builder: (context, snapshot) {
                                if (snapshot.connectionState == ConnectionState.waiting) {
                                  return const Text('Loading...');
                                }
                                if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
                                  return Text('Toys: ${_selectedOrder!.toyIds.join(", ")}');
                                }
                                final toyNames = snapshot.data!.map((toyData) => toyData['name'] ?? 'Unknown Toy').join(", ");
                                return Text(toyNames);
                              },
                            ),
                            trailing: const Icon(Icons.toys),
                          ),
                          ListTile(
                            title: const Text('Pickup Date'),
                            subtitle: Text(_selectedOrder!.pickupDate != null 
                                ? _formatDate(_selectedOrder!.pickupDate!) 
                                : 'Not scheduled'),
                            trailing: const Icon(Icons.date_range),
                          ),
                          ListTile(
                            title: const Text('Child Name'),
                            subtitle: Text(_selectedOrder!.childName),
                            trailing: const Icon(Icons.child_care),
                          ),
                          ListTile(
                            title: const Text('Phone'),
                            subtitle: Text(_selectedOrder!.phone),
                            trailing: const Icon(Icons.phone),
                          ),
                          ListTile(
                            title: const Text('Status'),
                            subtitle: Chip(
                              label: Text(
                                _selectedOrder!.status.toUpperCase(),
                                style: TextStyle(
                                  color: _getStatusChipColor(_selectedOrder!.status) == 'amber'
                                      ? Colors.amber.shade900
                                      : _getStatusChipColor(_selectedOrder!.status) == 'green'
                                          ? Colors.green.shade900
                                          : _getStatusChipColor(_selectedOrder!.status) == 'blue'
                                              ? Colors.blue.shade900
                                              : _getStatusChipColor(_selectedOrder!.status) == 'red'
                                                  ? Colors.red.shade900
                                                  : Colors.grey.shade900,
                                ),
                              ),
                              backgroundColor: _getStatusChipColor(_selectedOrder!.status) == 'amber'
                                  ? Colors.amber.shade100
                                  : _getStatusChipColor(_selectedOrder!.status) == 'green'
                                      ? Colors.green.shade100
                                      : _getStatusChipColor(_selectedOrder!.status) == 'blue'
                                          ? Colors.blue.shade100
                                          : _getStatusChipColor(_selectedOrder!.status) == 'red'
                                              ? Colors.red.shade100
                                              : Colors.grey.shade100,
                            ),
                          ),
                          ListTile(
                            title: const Text('Created At'),
                            subtitle: Text(_formatDate(_selectedOrder!.createdAt)),
                            trailing: const Icon(Icons.access_time),
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'Update Status',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _buildStatusButton('pending', 'Pending', Colors.amber),
                              _buildStatusButton('active', 'Active', Colors.green),
                              _buildStatusButton('completed', 'Completed', Colors.blue),
                              _buildStatusButton('cancelled', 'Cancelled', Colors.red),
                            ],
                          ),
                        ],
                      ),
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

  Widget _buildStatusButton(String status, String label, Color color) {
    final isCurrentStatus = _selectedOrder!.status.toLowerCase() == status;
    
    return ElevatedButton(
      onPressed: isCurrentStatus ? null : () => _updateOrderStatus(status),
      style: ElevatedButton.styleFrom(
        backgroundColor: isCurrentStatus ? color : color.withOpacity(0.3),
        foregroundColor: isCurrentStatus ? Colors.white : Colors.black87,
        disabledBackgroundColor: color,
        disabledForegroundColor: Colors.white,
      ),
      child: Text(label),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Management'),
        automaticallyImplyLeading: false, // Remove back button (accessed via bottom nav)
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadOrders,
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
                  decoration: const InputDecoration(
                    hintText: 'Search by order ID or user',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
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
                    // Status filter
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
                          labelText: 'Filter by Status',
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        value: _filterStatus,
                        items: const [
                          DropdownMenuItem(value: 'All', child: Text('All Statuses')),
                          DropdownMenuItem(value: 'Pending', child: Text('Pending')),
                          DropdownMenuItem(value: 'Active', child: Text('Active')),
                          DropdownMenuItem(value: 'Completed', child: Text('Completed')),
                          DropdownMenuItem(value: 'Cancelled', child: Text('Cancelled')),
                        ],
                        onChanged: (String? value) {
                          setState(() {
                            _filterStatus = value!;
                            _applyFilters();
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Sort by
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
                          labelText: 'Sort by',
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        value: _sortBy,
                        items: const [
                          DropdownMenuItem(value: 'date', child: Text('Date')),
                          DropdownMenuItem(value: 'status', child: Text('Status')),
                          DropdownMenuItem(value: 'duration', child: Text('Duration')),
                          DropdownMenuItem(value: 'price', child: Text('Price')),
                        ],
                        onChanged: (String? value) {
                          setState(() {
                            _sortBy = value!;
                            _applyFilters();
                          });
                        },
                      ),
                    ),
                    IconButton(
                      icon: Icon(_ascending ? Icons.arrow_upward : Icons.arrow_downward),
                      onPressed: () {
                        setState(() {
                          _ascending = !_ascending;
                          _applyFilters();
                        });
                      },
                      tooltip: _ascending ? 'Ascending' : 'Descending',
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Orders list
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredOrders.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.shopping_bag_outlined, size: 64, color: Colors.grey),
                            const SizedBox(height: 16),
                            Text(
                              _searchQuery.isNotEmpty || _filterStatus != 'All'
                                  ? 'No orders match the current filters'
                                  : 'No orders found',
                              style: const TextStyle(
                                fontSize: 18,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 80),
                        itemCount: _filteredOrders.length,
                        itemBuilder: (context, index) {
                          final order = _filteredOrders[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            child: ListTile(
                              // 🖼️ Add toy image as leading
                              leading: FutureBuilder<List<Map<String, dynamic>>>(
                                future: _supabaseService.getToysByIds(order.toyIds),
                                builder: (context, snapshot) {
                                  if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                                    final toy = snapshot.data!.first;
                                    String? imageUrl;
                                    
                                    // Parse image_url (format: "url1||url2||url3" or single url)
                                    if (toy['image_url'] != null) {
                                      final urls = (toy['image_url'] as String).split('||');
                                      imageUrl = urls.first.trim();
                                    }
                                    
                                    if (imageUrl != null && imageUrl.isNotEmpty) {
                                      return Container(
                                        width: 50,
                                        height: 50,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(
                                            color: Colors.grey.shade300,
                                            width: 1,
                                          ),
                                        ),
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(8),
                                          child: Image.network(
                                            imageUrl,
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, error, stackTrace) {
                                              return Container(
                                                color: Colors.grey.shade200,
                                                child: Icon(
                                                  Icons.toys,
                                                  color: Colors.grey.shade400,
                                                ),
                                              );
                                            },
                                            loadingBuilder: (context, child, progress) {
                                              if (progress == null) return child;
                                              return Container(
                                                color: Colors.grey.shade200,
                                                child: const Center(
                                                  child: SizedBox(
                                                    width: 20,
                                                    height: 20,
                                                    child: CircularProgressIndicator(strokeWidth: 2),
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                      );
                                    }
                                  }
                                  
                                  // Fallback icon
                                  return Container(
                                    width: 50,
                                    height: 50,
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade200,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Icon(
                                      Icons.toys,
                                      color: Colors.grey.shade400,
                                    ),
                                  );
                                },
                              ),
                              title: Text(
                                'Order #${order.id.substring(0, 8)}...',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 4),
                                  Text('Placed on ${_formatDate(order.createdAt)}'),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Icon(Icons.toys, size: 16, color: Colors.grey[600]),
                                      const SizedBox(width: 4),
                                      Text('${order.toyIds.length} ${order.toyIds.length == 1 ? 'toy' : 'toys'}'),
                                      const SizedBox(width: 16),
                                      Icon(Icons.person, size: 16, color: Colors.grey[600]),
                                      const SizedBox(width: 4),
                                      Text(order.childName),
                                    ],
                                  ),
                                ],
                              ),
                              trailing: Chip(
                                label: Text(
                                  order.status.toUpperCase(),
                                  style: TextStyle(
                                    color: _getStatusChipColor(order.status) == 'amber'
                                        ? Colors.amber.shade900
                                        : _getStatusChipColor(order.status) == 'green'
                                            ? Colors.green.shade900
                                            : _getStatusChipColor(order.status) == 'blue'
                                                ? Colors.blue.shade900
                                                : _getStatusChipColor(order.status) == 'red'
                                                    ? Colors.red.shade900
                                                    : Colors.grey.shade900,
                                    fontSize: 12,
                                  ),
                                ),
                                backgroundColor: _getStatusChipColor(order.status) == 'amber'
                                    ? Colors.amber.shade100
                                    : _getStatusChipColor(order.status) == 'green'
                                        ? Colors.green.shade100
                                        : _getStatusChipColor(order.status) == 'blue'
                                            ? Colors.blue.shade100
                                            : _getStatusChipColor(order.status) == 'red'
                                                ? Colors.red.shade100
                                                : Colors.grey.shade100,
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              ),
                              onTap: () => _showOrderDetails(order),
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