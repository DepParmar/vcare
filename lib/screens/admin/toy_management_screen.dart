import 'package:flutter/material.dart';
import '../../services/supabase_service.dart';
import '../../models/toy.dart';
import '../../core/app_theme.dart';
import 'add_toy_screen.dart';

class ToyManagementScreen extends StatefulWidget {
  const ToyManagementScreen({super.key});

  @override
  State<ToyManagementScreen> createState() => _ToyManagementScreenState();
}

class _ToyManagementScreenState extends State<ToyManagementScreen> {
  final _supabaseService = SupabaseService();
  String _searchQuery = '';
  String _selectedCategory = 'All Categories';
  List<String> _categories = ['All Categories'];
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Toy Inventory Management'),
        automaticallyImplyLeading: false, // Remove back button (accessed via bottom nav)
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddToyScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterBar(),
          Expanded(
            child: StreamBuilder<List<Toy>>(
              stream: _supabaseService.watchToys(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                
                if (snapshot.hasError) {
                  return Center(
                    child: Text('Error: ${snapshot.error}'),
                  );
                }
                
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                    child: Text('No toys found. Add some toys to get started.'),
                  );
                }
                
                // Extract all categories for the filter
                final allCategories = snapshot.data!
                    .map((toy) => toy.category)
                    .toSet()
                    .toList();
                
                // Update categories if they've changed
                if (!const ListEquality().equals(
                    _categories.sublist(1), allCategories)) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    setState(() {
                      _categories = ['All Categories', ...allCategories];
                    });
                  });
                }
                
                // Apply filters
                final filteredToys = snapshot.data!.where((toy) {
                  // Filter by search query
                  final matchesSearch = _searchQuery.isEmpty ||
                      toy.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                      toy.description.toLowerCase().contains(_searchQuery.toLowerCase());
                  
                  // Filter by category
                  final matchesCategory = _selectedCategory == 'All Categories' ||
                      toy.category == _selectedCategory;
                  
                  return matchesSearch && matchesCategory;
                }).toList();
                
                return filteredToys.isEmpty
                    ? const Center(
                        child: Text('No toys match your search criteria.'),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: filteredToys.length,
                        itemBuilder: (context, index) {
                          final toy = filteredToys[index];
                          return _buildToyCard(context, toy);
                        },
                      );
              },
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildFilterBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          TextField(
            decoration: InputDecoration(
              hintText: 'Search toys...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.grey[200],
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
            ),
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
            },
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final category in _categories)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(category),
                      selected: _selectedCategory == category,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _selectedCategory = category;
                          });
                        }
                      },
                      backgroundColor: Colors.grey[200],
                      selectedColor: AppTheme.primaryColor.withOpacity(0.2),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildToyCard(BuildContext context, Toy toy) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildToyImage(toy),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          toy.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      _buildStockBadge(toy.stock),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '₹${(toy.price / 100).toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    toy.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Chip(
                        label: Text(toy.category),
                        backgroundColor: Colors.grey[200],
                        padding: EdgeInsets.zero,
                        labelStyle: const TextStyle(fontSize: 12),
                      ),
                      const Spacer(),
                      _buildEditButton(context, toy),
                      const SizedBox(width: 8),
                      _buildDeleteButton(context, toy),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildToyImage(Toy toy) {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: Colors.grey[200],
      ),
      child: toy.imageUrl.isNotEmpty
          ? ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                toy.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const Center(
                    child: Icon(Icons.image_not_supported, color: Colors.grey),
                  );
                },
              ),
            )
          : const Center(
              child: Icon(Icons.toys, size: 40, color: Colors.grey),
            ),
    );
  }
  
  Widget _buildStockBadge(int stock) {
    final Color badgeColor = stock > 5
        ? Colors.green
        : (stock > 0 ? Colors.orange : Colors.red);
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: badgeColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: badgeColor),
      ),
      child: Text(
        stock > 0 ? '$stock in stock' : 'Out of stock',
        style: TextStyle(
          fontSize: 12,
          color: badgeColor,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
  
  Widget _buildEditButton(BuildContext context, Toy toy) {
    return SizedBox(
      height: 32,
      width: 32,
      child: IconButton(
        padding: EdgeInsets.zero,
        icon: const Icon(Icons.edit, size: 20),
        onPressed: () {
          _showEditToyDialog(context, toy);
        },
      ),
    );
  }
  
  Widget _buildDeleteButton(BuildContext context, Toy toy) {
    return SizedBox(
      height: 32,
      width: 32,
      child: IconButton(
        padding: EdgeInsets.zero,
        icon: const Icon(Icons.delete, size: 20, color: Colors.red),
        onPressed: () {
          _showDeleteConfirmationDialog(context, toy);
        },
      ),
    );
  }
  
  Future<void> _showEditToyDialog(BuildContext context, Toy toy) async {
    final nameController = TextEditingController(text: toy.name);
    final descriptionController = TextEditingController(text: toy.description);
    final priceController = TextEditingController(text: (toy.price / 100).toString());
    final stockController = TextEditingController(text: toy.stock.toString());
    final categoryController = TextEditingController(text: toy.category);
    
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Edit Toy'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Name'),
                ),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(labelText: 'Description'),
                  maxLines: 3,
                ),
                TextField(
                  controller: priceController,
                  decoration: const InputDecoration(
                    labelText: 'Price (₹)',
                    prefixText: '₹',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                ),
                TextField(
                  controller: stockController,
                  decoration: const InputDecoration(labelText: 'Stock'),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: categoryController,
                  decoration: const InputDecoration(labelText: 'Category'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Save'),
              onPressed: () async {
                try {
                  final price = (double.parse(priceController.text) * 100).round();
                  final stock = int.parse(stockController.text);
                  
                  await _supabaseService.updateToy(toy.id, {
                    'name': nameController.text,
                    'description': descriptionController.text,
                    'price': price,
                    'stock': stock,
                    'category': categoryController.text,
                  });
                  
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Toy updated successfully')),
                    );
                    Navigator.of(context).pop();
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error updating toy: $e')),
                    );
                  }
                }
              },
            ),
          ],
        );
      },
    );
  }
  
  Future<void> _showDeleteConfirmationDialog(BuildContext context, Toy toy) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Toy'),
          content: Text('Are you sure you want to delete ${toy.name}?'),
          actions: [
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
              onPressed: () async {
                try {
                  await _supabaseService.deleteToy(toy.id);
                  
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Toy deleted successfully')),
                    );
                    Navigator.of(context).pop();
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error deleting toy: $e')),
                    );
                  }
                }
              },
            ),
          ],
        );
      },
    );
  }
}

// Helper class for list comparison
class ListEquality {
  const ListEquality();
  
  bool equals<T>(List<T>? list1, List<T>? list2) {
    if (identical(list1, list2)) return true;
    if (list1 == null || list2 == null) return false;
    if (list1.length != list2.length) return false;

    for (int i = 0; i < list1.length; i++) {
      if (list1[i] != list2[i]) return false;
    }
    
    return true;
  }
}