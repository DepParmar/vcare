import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:lottie/lottie.dart';
import 'package:intl/intl.dart';

import '../../services/supabase_service.dart';
import '../../state/wishlist_model.dart';
import '../../state/session_model.dart';
import '../../models/toy.dart';
import '../../core/app_theme.dart';
import 'phone_auth_screen.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final wishlist = context.watch<WishlistModel>();
    final supabaseService = SupabaseService();
    
    if (wishlist.toyIds.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            'My Wishlist',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryColor,
            ),
          ),
          backgroundColor: Colors.white,
          elevation: 0,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Lottie.network(
                'https://assets9.lottiefiles.com/temp/lf20_U1CPFF.json',
                width: 200,
                height: 200,
              ),
              const SizedBox(height: 20),
              Text(
                'Your wishlist is empty',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: AppTheme.primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Add some toys to your wishlist',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppTheme.textSecondaryLight,
                ),
              ),
              const SizedBox(height: 30),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.shopping_bag_outlined),
                label: const Text('Continue Shopping'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ],
          ).animate()
           .fadeIn(duration: 600.ms)
           .slideY(begin: 20, end: 0, duration: 600.ms, curve: Curves.easeOutQuad),
        ),
      );
    }
    
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'My Wishlist',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryColor,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 3,
        shadowColor: AppTheme.primaryColor.withOpacity(0.2),
        actions: [
          if (wishlist.toyIds.isNotEmpty) 
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Clear Wishlist?'),
                    content: const Text('Are you sure you want to clear your wishlist?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('CANCEL'),
                      ),
                      TextButton(
                        onPressed: () {
                          wishlist.clear();
                          Navigator.pop(context);
                        },
                        child: Text(
                          'CLEAR',
                          style: TextStyle(color: AppTheme.error),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: StreamBuilder<List<Toy>>(
        stream: supabaseService.watchToys(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          
          final toys = snapshot.data!;
          final wishlistToys = toys.where((t) => wishlist.toyIds.contains(t.id)).toList();
          
          return AnimationLimiter(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: wishlistToys.length,
              itemBuilder: (_, i) {
                final toy = wishlistToys[i];
                
                return AnimationConfiguration.staggeredList(
                  position: i,
                  duration: const Duration(milliseconds: 375),
                  child: SlideAnimation(
                    horizontalOffset: 50.0,
                    child: FadeInAnimation(
                      child: Card(
                        elevation: 2,
                        shadowColor: AppTheme.primaryColor.withOpacity(0.1),
                        margin: const EdgeInsets.only(bottom: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              Hero(
                                tag: 'toy-image-${toy.id}',
                                child: Container(
                                  width: 80,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.grey.withOpacity(0.2),
                                        spreadRadius: 1,
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: toy.imageUrl.isEmpty
                                      ? Container(
                                          color: AppTheme.backgroundLight,
                                          child: const Icon(Icons.toys, size: 36),
                                        )
                                      : Image.network(toy.imageUrl, fit: BoxFit.cover),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      toy.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: AppTheme.secondaryColor.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        '₹${toy.price} / period',
                                        style: TextStyle(
                                          color: AppTheme.secondaryColor,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: toy.stock > 0 
                                                ? AppTheme.success.withOpacity(0.1) 
                                                : AppTheme.error.withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            toy.stock > 0 ? 'In Stock' : 'Out of Stock',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                              color: toy.stock > 0 
                                                  ? AppTheme.success 
                                                  : AppTheme.error,
                                            ),
                                          ),
                                        ),
                                        const Spacer(),
                                        if (toy.stock > 0)
                                          ElevatedButton.icon(
                                            onPressed: () async {
                                              await _rentNow(context, toy);
                                            },
                                            icon: const Icon(Icons.shopping_bag, size: 16),
                                            label: const Text('Rent Now'),
                                            style: ElevatedButton.styleFrom(
                                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                              backgroundColor: AppTheme.primaryColor,
                                              foregroundColor: Colors.white,
                                              minimumSize: Size.zero,
                                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: Icon(
                                  Icons.favorite,
                                  color: AppTheme.accentColor,
                                ),
                                onPressed: () {
                                  wishlist.remove(toy.id);
                                  
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('${toy.name} removed from wishlist'),
                                      behavior: SnackBarBehavior.floating,
                                      action: SnackBarAction(
                                        label: 'UNDO',
                                        onPressed: () => wishlist.add(toy.id),
                                      ),
                                    )
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Future<void> _rentNow(BuildContext context, Toy toy) async {
    final session = context.read<SessionModel>();
    final supa = SupabaseService();

    if (toy.stock <= 0) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Toy is out of stock')),
        );
      }
      return;
    }

    // Ensure user is logged in
    if (session.uid == null) {
      if (context.mounted) {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PhoneAuthScreen(returnToCaller: true)),
        );
        if (result != true) return; // User cancelled login
      }
    }

    // Check 3-toy limit
    try {
      final userId = session.uid!;
      final rentalsResponse = await supa.client
          .from('rental_orders')
          .select('toy_id')
          .eq('user_id', userId)
          .filter('status', 'in', '("pending","confirmed")');

      final currentRentals = rentalsResponse as List;
      if (currentRentals.length >= 3) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('You can only rent up to 3 toys at a time'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return;
      }
    } catch (e) {
      print('Error checking rental limit: $e');
    }

    // Show date/time picker dialog
    if (context.mounted) {
      final rentalDetails = await showDialog<Map<String, dynamic>>(
        context: context,
        builder: (context) => RentalDateTimeDialog(toyName: toy.name),
      );

      if (rentalDetails == null) return; // User cancelled

      // Create rental order
      try {
        await supa.client.from('rental_orders').insert({
          'user_id': session.uid!,
          'toy_id': toy.id,
          'child_name': session.childName ?? 'Not provided',
          'child_age': 5, // Default
          'rental_start_date': rentalDetails['start_date'],
          'rental_end_date': rentalDetails['end_date'],
          'pickup_time_slot': rentalDetails['time_slot'],
          'total_amount': toy.price,
          'status': 'pending',
        });

        if (context.mounted) {
          // Remove from wishlist after successful rental
          context.read<WishlistModel>().remove(toy.id);
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${toy.name} rental request submitted!'),
              backgroundColor: AppTheme.success,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to create rental: $e')),
          );
        }
      }
    }
  }
}

// Rental Date & Time Picker Dialog
class RentalDateTimeDialog extends StatefulWidget {
  final String toyName;
  const RentalDateTimeDialog({super.key, required this.toyName});

  @override
  State<RentalDateTimeDialog> createState() => _RentalDateTimeDialogState();
}

class _RentalDateTimeDialogState extends State<RentalDateTimeDialog> {
  DateTime? _startDate;
  DateTime? _endDate;
  String? _timeSlot;

  final List<String> _timeSlots = [
    '9:00 AM - 1:00 PM',
    '3:00 PM - 5:00 PM',
  ];

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Schedule Rental\n${widget.toyName}', 
        style: const TextStyle(fontSize: 18)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Start Date
            const Text('Pickup Date', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now().add(const Duration(days: 1)),
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 90)),
                );
                if (date != null) {
                  setState(() => _startDate = date);
                }
              },
              icon: const Icon(Icons.calendar_today),
              label: Text(_startDate == null 
                  ? 'Select Pickup Date' 
                  : DateFormat('MMM dd, yyyy').format(_startDate!)),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // End Date
            const Text('Return Date', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _startDate == null ? null : () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _startDate!.add(const Duration(days: 7)),
                  firstDate: _startDate!.add(const Duration(days: 1)),
                  lastDate: _startDate!.add(const Duration(days: 30)),
                );
                if (date != null) {
                  setState(() => _endDate = date);
                }
              },
              icon: const Icon(Icons.calendar_today),
              label: Text(_endDate == null 
                  ? 'Select Return Date' 
                  : DateFormat('MMM dd, yyyy').format(_endDate!)),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Time Slot
            const Text('Pickup Time Slot', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ..._timeSlots.map((slot) => RadioListTile<String>(
              title: Text(slot),
              value: slot,
              groupValue: _timeSlot,
              onChanged: (value) => setState(() => _timeSlot = value),
              contentPadding: EdgeInsets.zero,
            )).toList(),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _startDate == null || _endDate == null || _timeSlot == null
              ? null
              : () {
                  Navigator.pop(context, {
                    'start_date': _startDate!.toIso8601String(),
                    'end_date': _endDate!.toIso8601String(),
                    'time_slot': _timeSlot,
                  });
                },
          child: const Text('Confirm Rental'),
        ),
      ],
    );
  }
}