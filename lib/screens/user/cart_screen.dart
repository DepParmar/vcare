import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/firestore_service.dart';
import '../../state/cart_model.dart';
import '../../state/session_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  DateTime? _pickup;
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
              onPressed: ids.isEmpty || _pickup==null ? null : () async {
                final u = FirebaseAuth.instance.currentUser!;
                await FirestoreService().createOrder(userId: u.uid, childName: session.childName ?? '', phone: session.phone ?? '', toyIds: ids, pickupDate: Timestamp.fromDate(_pickup!));
                context.read<CartModel>().clear();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Order placed. Pay offline at pickup.')));
                  Navigator.pop(context);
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
