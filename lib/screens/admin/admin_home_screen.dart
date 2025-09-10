import 'package:flutter/material.dart';
import '../../services/firestore_service.dart';
import '../../models/order.dart';
import 'add_toy_screen.dart';
import 'settings_screen.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final fs = FirestoreService();
    return Scaffold(
      appBar: AppBar(title: const Text('V Care – Admin')),
      body: StreamBuilder<List<RentalOrder>>(stream: fs.watchOrders(), builder: (context, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final orders = snap.data!;
        return ListView.separated(itemCount: orders.length, separatorBuilder: (_,__)=>const Divider(), itemBuilder: (_, i){
          final o = orders[i];
          return ListTile(
            title: Text('User: ${o.userId} • ${o.phone}'),
            subtitle: Text('Toys: ${o.toyIds.join(", ")}'),
            trailing: DropdownButton<String>(
              value: o.status,
              items: const [
                DropdownMenuItem(value: 'pending', child: Text('pending')),
                DropdownMenuItem(value: 'collected', child: Text('collected')),
                DropdownMenuItem(value: 'returned', child: Text('returned')),
                DropdownMenuItem(value: 'cancelled', child: Text('cancelled')),
              ],
              onChanged: (v) { if (v!=null) fs.setOrderStatus(o.id, v); },
            ),
          );
        });
      }),
      floatingActionButton: FloatingActionButton.extended(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddToyScreen())), icon: const Icon(Icons.add), label: const Text('Add Toy')),
      drawer: Drawer(child: ListView(children: [const DrawerHeader(child: Text('V Care Admin')), ListTile(leading: const Icon(Icons.settings), title: const Text('Settings'), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())))]))
    );
  }
}
