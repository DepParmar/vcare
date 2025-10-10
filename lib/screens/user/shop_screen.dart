import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/service_locator.dart';
import '../../state/cart_model.dart';
import '../../state/session_model.dart';
import '../../models/toy.dart';
import 'cart_screen.dart';
import 'package:photo_view/photo_view.dart';

class ShopScreen extends StatelessWidget {
  const ShopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final watchToysUseCase = ServiceLocator().watchToysUseCase;
    final cart = context.watch<CartModel>();
    final session = context.watch<SessionModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('V Care – Shop'),
        actions: [
          Stack(children: [
            IconButton(icon: const Icon(Icons.shopping_cart), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CartScreen()))),
            if (cart.toyIds.isNotEmpty) Positioned(right: 8, top: 8, child: CircleAvatar(radius: 8, child: Text('${cart.toyIds.length}', style: const TextStyle(fontSize: 10))))
          ])
        ],
      ),
      body: StreamBuilder(
        stream: watchToysUseCase.execute(),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final result = snap.data!;
          
          if (result.isFailure) {
            return Center(child: Text('Error: ${result.error.message}'));
          }
          
          final toys = result.value;
          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 0.7),
            itemCount: toys.length,
            itemBuilder: (context, i) {
              final t = toys[i];
              return Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          showDialog(context: context, builder: (_) => Dialog(child: SizedBox(height: 400, child: PhotoView(imageProvider: NetworkImage(t.imageUrl)))));
                        },
                        child: t.imageUrl.isEmpty ? Container(color: Colors.grey.shade200, child: const Icon(Icons.toys, size: 48)) : Image.network(t.imageUrl, fit: BoxFit.cover),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(t.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text('₹${t.price} / period'),
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Text('Stock: ${t.stock}'),
                          IconButton(icon: const Icon(Icons.favorite_border), onPressed: () {/* wishlist action */})
                        ]),
                        ElevatedButton(onPressed: t.stock>0 ? () {
                          if (cart.toyIds.length >= 5) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Max 5 items in cart')));
                            return;
                          }
                          context.read<CartModel>().add(t.id);
                        } : null, child: const Text('Add'))
                      ]),
                    )
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
