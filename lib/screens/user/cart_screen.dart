import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/supabase_service.dart';
import '../../state/cart_model.dart';
import '../../state/session_model.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  DateTime? _pickup;
  bool _isSubmitting = false;
  final _supabaseService = SupabaseService();
  
  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartModel>();
    final ids = cart.toyIds;
    final session = context.watch<SessionModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Your Cart')),
      body: ids.isEmpty ? const Center(child: Text('Your cart is empty.')) : Column(
        children: [
          Expanded(child: ListView.builder(itemCount: ids.length, itemBuilder: (_, i) => ListTile(
            leading: const Icon(Icons.toys),
            title: Text('Toy ID: ${ids[i]}'),
            trailing: IconButton(icon: const Icon(Icons.delete), onPressed: () => context.read<CartModel>().remove(ids[i])),
          ))),
          ListTile(
            title: const Text('Pick-up Date'),
            subtitle: Text(_pickup==null ? 'Not set' : _pickup.toString()),
            trailing: ElevatedButton(onPressed: () async {
              final d = await showDatePicker(context: context, initialDate: DateTime.now().add(const Duration(days:1)), firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days:365)));
              if (d!=null) setState(() => _pickup = d);
            }, child: const Text('Select'))
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: ElevatedButton.icon(
              onPressed: ids.isEmpty || _pickup==null || _isSubmitting ? null : () async {
                if (session.uid == null || session.email == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please login to place an order'))
                  );
                  return;
                }
                
                setState(() => _isSubmitting = true);
                
                try {
                  // Create order in Supabase
                  await _supabaseService.client.from('orders').insert({
                    'user_id': session.uid,
                    'child_name': session.childName ?? '',
                    'email': session.email ?? '',
                    'toy_ids': ids,
                    'pickup_date': _pickup!.toIso8601String(),
                    'status': 'pending'
                  });
                  
                  // Clear cart
                  context.read<CartModel>().clear();
                  
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Order placed. Pay offline at pickup.'))
                    );
                    Navigator.pop(context);
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error placing order: $e'))
                    );
                  }
                } finally {
                  if (mounted) setState(() => _isSubmitting = false);
                }
              },
              icon: const Icon(Icons.check),
              label: const Text('Confirm Rent (Offline Payment)'),
            ),
          )
        ],
      ),
    );
  }
}
