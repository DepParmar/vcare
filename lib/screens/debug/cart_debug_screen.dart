import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../state/cart_model.dart';
import '../../services/supabase_service.dart';
import '../../models/toy.dart';

class CartDebugScreen extends StatefulWidget {
  const CartDebugScreen({super.key});

  @override
  State<CartDebugScreen> createState() => _CartDebugScreenState();
}

class _CartDebugScreenState extends State<CartDebugScreen> {
  String _debugInfo = 'Loading...';
  final _supabaseService = SupabaseService();

  @override
  void initState() {
    super.initState();
    _loadDebugInfo();
  }

  Future<void> _loadDebugInfo() async {
    final cart = context.read<CartModel>();
    final prefs = await SharedPreferences.getInstance();
    final savedCart = prefs.getStringList('shopping_cart');
    
    // Get all toys from database
    final toysData = await _supabaseService.client
        .from('toys')
        .select();
    
    final toys = (toysData as List).map((json) {
      return Toy.fromMap(json['id'] as String, json as Map<String, dynamic>);
    }).toList();

    setState(() {
      _debugInfo = '''
=== CART DEBUG INFO ===

📦 Cart Model State:
- Items in cart: ${cart.toyIds.length}
- Cart IDs: ${cart.toyIds.isEmpty ? 'Empty' : cart.toyIds.join(', ')}
- Contains check (first toy): ${toys.isNotEmpty ? cart.contains(toys.first.id) : 'N/A'}

💾 SharedPreferences Storage:
- Saved cart exists: ${savedCart != null}
- Saved cart items: ${savedCart?.length ?? 0}
- Saved IDs: ${savedCart?.isEmpty ?? true ? 'Empty' : savedCart!.join(', ')}

🎮 Database Toys:
- Total toys in DB: ${toys.length}
- First 3 toy IDs:
${toys.take(3).map((t) => '  - ${t.id} (${t.name})').join('\n')}

✅ Comparison:
${_compareCartWithDatabase(cart.toyIds, toys)}

🔍 Storage Key: 'shopping_cart'
      ''';
    });
  }

  String _compareCartWithDatabase(List<String> cartIds, List<Toy> toys) {
    if (cartIds.isEmpty) {
      return '  ⚠️ Cart is empty - no comparison needed';
    }

    final toyIds = toys.map((t) => t.id).toSet();
    final matchingIds = cartIds.where((id) => toyIds.contains(id)).toList();
    final missingIds = cartIds.where((id) => !toyIds.contains(id)).toList();

    return '''
  - Matching toys: ${matchingIds.length}/${cartIds.length}
  - Missing from DB: ${missingIds.length}
  ${missingIds.isEmpty ? '  ✅ All cart items exist in database' : '  ❌ Some cart items missing:\n${missingIds.map((id) => '    - $id').join('\n')}'}
''';
  }

  Future<void> _clearCart() async {
    final cart = context.read<CartModel>();
    cart.clear();
    await _loadDebugInfo();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cart cleared!')),
      );
    }
  }

  Future<void> _addTestItem() async {
    final cart = context.read<CartModel>();
    
    // Get first available toy
    final toysData = await _supabaseService.client
        .from('toys')
        .select()
        .limit(1);

    final toys = (toysData as List).map((json) {
      return Toy.fromMap(json['id'] as String, json as Map<String, dynamic>);
    }).toList();

    if (toys.isNotEmpty) {
      cart.add(toys.first.id);
      await _loadDebugInfo();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Added ${toys.first.name} to cart!')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cart Debug'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SelectableText(
                  _debugInfo,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 14,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadDebugInfo,
              icon: const Icon(Icons.refresh),
              label: const Text('Refresh Debug Info'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: _addTestItem,
              icon: const Icon(Icons.add),
              label: const Text('Add Test Item to Cart'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: _clearCart,
              icon: const Icon(Icons.delete),
              label: const Text('Clear Cart'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
