import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:intl/intl.dart';
import '../../services/supabase_service.dart';
import '../../state/cart_model.dart';
import '../../state/session_model.dart';
import '../../core/app_theme.dart';
import '../../models/toy.dart';
import 'phone_auth_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  DateTime? _pickup;
  TimeOfDay? _pickupTime;
  bool _isSubmitting = false;
  final _supabaseService = SupabaseService();
  bool _termsAccepted = false;
  
  Widget _buildEmptyCart(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Lottie.network(
            'https://assets8.lottiefiles.com/private_files/lf30_5izk1s.json',
            width: 200,
            height: 200,
          ),
          const SizedBox(height: 20),
          Text(
            'Your cart is empty',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: AppTheme.primaryColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Add some toys to get started',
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
    );
  }
  
  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartModel>();
    final ids = cart.toyIds;
    final session = context.watch<SessionModel>();

    // Debug logging
    debugPrint('=== CART SCREEN BUILD ===');
    debugPrint('Cart has ${ids.length} items');
    debugPrint('Cart IDs: $ids');
    debugPrint('User session: ${session.uid ?? "not logged in"}');

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Your Cart',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryColor,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 3,
        shadowColor: AppTheme.primaryColor.withOpacity(0.2),
      ),
      body: ids.isEmpty 
        ? _buildEmptyCart(context)
        : AnimationLimiter(
            child: Column(
              children: AnimationConfiguration.toStaggeredList(
                duration: const Duration(milliseconds: 600),
                childAnimationBuilder: (widget) => SlideAnimation(
                  horizontalOffset: 50.0,
                  child: FadeInAnimation(
                    child: widget,
                  ),
                ),
                children: [
                  Expanded(
                    child: StreamBuilder<List<Toy>>(
                      stream: _supabaseService.watchToys(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Lottie.network(
                                  'https://assets6.lottiefiles.com/packages/lf20_usmfx6bp.json',
                                  width: 100,
                                  height: 100,
                                ),
                                const SizedBox(height: 16),
                                const Text('Loading your cart...'),
                              ],
                            ),
                          );
                        }
                        
                        if (snapshot.hasError) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.error_outline, size: 64, color: Colors.red),
                                const SizedBox(height: 16),
                                Text('Error: ${snapshot.error}'),
                                const SizedBox(height: 16),
                                ElevatedButton(
                                  onPressed: () => setState(() {}),
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          );
                        }
                        
                        final toys = snapshot.data ?? [];
                        final cartToys = toys.where((t) => ids.contains(t.id)).toList();
                        
                        // Debug: Show cart items even if toys list is empty
                        if (cartToys.isEmpty && ids.isNotEmpty) {
                          // Debug info
                          print('=== CART DEBUG ===');
                          print('Cart IDs (${ids.length}): $ids');
                          print('Available toy IDs (${toys.length}): ${toys.map((t) => t.id).toList()}');
                          print('==================');
                          
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.warning_amber, size: 64, color: Colors.orange),
                                  const SizedBox(height: 16),
                                  const Text(
                                    'Cart Items Not Found',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'The toys in your cart are not available in the database.',
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 16),
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade100,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Column(
                                      children: [
                                        Text('Cart items: ${ids.length}'),
                                        Text('Available toys: ${toys.length}'),
                                        const SizedBox(height: 8),
                                        Text(
                                          'Cart IDs: ${ids.take(3).join(", ")}${ids.length > 3 ? "..." : ""}',
                                          style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  ElevatedButton.icon(
                                    onPressed: () => context.read<CartModel>().clear(),
                                    icon: const Icon(Icons.delete),
                                    label: const Text('Clear Cart'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.red,
                                      foregroundColor: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }
                        
                        return ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: cartToys.length,
                          itemBuilder: (_, i) {
                            final toy = cartToys[i];
                            return Card(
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
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      icon: Icon(
                                        Icons.delete_outline,
                                        color: AppTheme.error,
                                      ),
                                      onPressed: () {
                                        context.read<CartModel>().remove(toy.id);
                                        
                                        // Show removal animation and message
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text('${toy.name} removed from cart'),
                                            backgroundColor: AppTheme.error.withOpacity(0.8),
                                            behavior: SnackBarBehavior.floating,
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                            action: SnackBarAction(
                                              label: 'UNDO',
                                              textColor: Colors.white,
                                              onPressed: () {
                                                context.read<CartModel>().add(toy.id);
                                              },
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ).animate()
                              .fadeIn(duration: 400.ms)
                              .slideX(begin: 20, end: 0, duration: 400.ms, curve: Curves.easeOutQuad);
                          },
                        );
                      },
                    ),
                  ),
                  
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(24),
                        topRight: Radius.circular(24),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryColor.withOpacity(0.1),
                          offset: const Offset(0, -3),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppTheme.backgroundLight,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: _pickup == null 
                                ? Colors.grey.withOpacity(0.3) 
                                : AppTheme.primaryColor.withOpacity(0.5),
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.calendar_today,
                                color: _pickup == null 
                                  ? AppTheme.textSecondaryLight 
                                  : AppTheme.primaryColor,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Pick-up Date',
                                      style: TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _pickup == null 
                                        ? 'Not set' 
                                        : DateFormat('EEEE, MMM d, yyyy').format(_pickup!),
                                      style: TextStyle(
                                        color: _pickup == null 
                                          ? AppTheme.textSecondaryLight 
                                          : AppTheme.primaryColor,
                                      ),
                                    ),
                                    if (_pickupTime != null)
                                      Text(
                                        'at ${_pickupTime!.format(context)}',
                                        style: TextStyle(
                                          color: AppTheme.primaryColor,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              ElevatedButton.icon(
                                onPressed: () async {
                                  final d = await showDatePicker(
                                    context: context, 
                                    initialDate: DateTime.now().add(const Duration(days: 1)), 
                                    firstDate: DateTime.now(), 
                                    lastDate: DateTime.now().add(const Duration(days: 7)), // Max 7 days rental
                                    builder: (context, child) {
                                      return Theme(
                                        data: Theme.of(context).copyWith(
                                          colorScheme: ColorScheme.light(
                                            primary: AppTheme.primaryColor,
                                            onPrimary: Colors.white,
                                            surface: Colors.white,
                                            onSurface: AppTheme.textPrimaryLight,
                                          ),
                                        ),
                                        child: child!,
                                      );
                                    },
                                  );
                                  if (d != null) {
                                    // After selecting date, show time picker (10am-5pm)
                                    if (context.mounted) {
                                      final t = await showTimePicker(
                                        context: context,
                                        initialTime: const TimeOfDay(hour: 10, minute: 0),
                                        builder: (context, child) {
                                          return MediaQuery(
                                            data: MediaQuery.of(context).copyWith(
                                              alwaysUse24HourFormat: false,
                                            ),
                                            child: Theme(
                                              data: Theme.of(context).copyWith(
                                                colorScheme: ColorScheme.light(
                                                  primary: AppTheme.primaryColor,
                                                  onPrimary: Colors.white,
                                                ),
                                              ),
                                              child: child!,
                                            ),
                                          );
                                        },
                                      );
                                      
                                      if (t != null) {
                                        // Validate time is between 10am-5pm
                                        if (t.hour < 10 || t.hour >= 17) {
                                          if (context.mounted) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(
                                                content: const Text('Pickup time must be between 10:00 AM and 5:00 PM'),
                                                backgroundColor: Colors.red,
                                                behavior: SnackBarBehavior.floating,
                                              ),
                                            );
                                          }
                                        } else {
                                          setState(() {
                                            _pickup = d;
                                            _pickupTime = t;
                                          });
                                        }
                                      }
                                    }
                                  }
                                },
                                icon: const Icon(Icons.edit_calendar, size: 18),
                                label: const Text('Select'),
                                style: ElevatedButton.styleFrom(
                                  elevation: 0,
                                  foregroundColor: AppTheme.primaryColor,
                                  backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Rental information card
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppTheme.primaryColor.withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: AppTheme.primaryColor,
                                size: 20,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Max rental: 7 days • Pickup: 10 AM - 5 PM',
                                  style: TextStyle(
                                    color: AppTheme.primaryColor,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Terms and conditions
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppTheme.backgroundLight,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: _termsAccepted
                                ? AppTheme.primaryColor.withOpacity(0.5)
                                : Colors.grey.withOpacity(0.3),
                              width: 1.5,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Terms & Conditions',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'By placing this order, I agree to:',
                                style: TextStyle(fontSize: 14),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                '• Return all toys in good condition\n• Pay for any damages beyond normal wear\n• Make payment in full at pickup\n• Follow all safety guidelines for children',
                                style: TextStyle(fontSize: 14),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Checkbox(
                                    value: _termsAccepted,
                                    activeColor: AppTheme.primaryColor,
                                    onChanged: (value) {
                                      setState(() {
                                        _termsAccepted = value ?? false;
                                      });
                                    },
                                  ),
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _termsAccepted = !_termsAccepted;
                                        });
                                      },
                                      child: const Text(
                                        'I agree to the terms and conditions',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: ids.isEmpty || _pickup == null || _pickupTime == null || _isSubmitting || !_termsAccepted
                            ? null 
                            : () async {
                                if (session.uid == null || session.email == null) {
                                  // Navigate to phone auth screen for checkout
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const PhoneAuthScreen(),
                                    ),
                                  );
                                  return;
                                }
                                
                                setState(() => _isSubmitting = true);
                                
                                try {
                                  // Combine date and time for pickup
                                  final pickupDateTime = DateTime(
                                    _pickup!.year,
                                    _pickup!.month,
                                    _pickup!.day,
                                    _pickupTime!.hour,
                                    _pickupTime!.minute,
                                  );
                                  
                                  // Create order in Supabase - using rental_orders table
                                  await _supabaseService.client.from('rental_orders').insert({
                                    'user_id': session.uid,
                                    'child_name': session.childName ?? 'Not provided',
                                    'phone': session.phone ?? session.email ?? '',
                                    'toy_ids': ids,
                                    'pickup_date': pickupDateTime.toIso8601String(),
                                    'status': 'pending',
                                    'notify_when_available': false,
                                  });
                                  
                                  // Clear cart
                                  context.read<CartModel>().clear();
                                  
                                  if (context.mounted) {
                                    // Show success dialog
                                    showDialog(
                                      context: context,
                                      barrierDismissible: false,
                                      builder: (BuildContext context) {
                                        return Dialog(
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.all(24.0),
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Lottie.network(
                                                  'https://assets10.lottiefiles.com/packages/lf20_ix3icjzp.json',
                                                  width: 150,
                                                  height: 150,
                                                  repeat: false,
                                                ),
                                                const SizedBox(height: 16),
                                                Text(
                                                  'Order Placed!',
                                                  style: TextStyle(
                                                    fontSize: 24,
                                                    fontWeight: FontWeight.bold,
                                                    color: AppTheme.primaryColor,
                                                  ),
                                                ),
                                                const SizedBox(height: 16),
                                                const Text(
                                                  'Your order has been placed successfully. Please pay the amount at the time of pickup.',
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                    fontSize: 16,
                                                  ),
                                                ),
                                                const SizedBox(height: 24),
                                                ElevatedButton(
                                                  onPressed: () {
                                                    Navigator.of(context).pop(); // Close dialog
                                                    Navigator.of(context).pop(); // Return to shop
                                                  },
                                                  style: ElevatedButton.styleFrom(
                                                    backgroundColor: AppTheme.primaryColor,
                                                    foregroundColor: Colors.white,
                                                    minimumSize: const Size(double.infinity, 50),
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius: BorderRadius.circular(16),
                                                    ),
                                                  ),
                                                  child: const Text('Continue Shopping'),
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                    );
                                  }
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Error placing order: $e'),
                                        backgroundColor: AppTheme.error,
                                        behavior: SnackBarBehavior.floating,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                      )
                                    );
                                  }
                                } finally {
                                  if (mounted) setState(() => _isSubmitting = false);
                                }
                              },
                              icon: _isSubmitting 
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.check_circle_outline),
                              label: Text(
                                _isSubmitting 
                                  ? 'Processing...' 
                                  : _pickup == null || _pickupTime == null
                                    ? 'Select Date & Time'
                                    : 'Confirm Rent (Pay at Pickup)'
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.primaryColor,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                minimumSize: const Size(double.infinity, 50),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                            ),
                            if (_pickup == null || _pickupTime == null || !_termsAccepted)
                              Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Text(
                                  _pickup == null 
                                    ? '⚠ Please select pickup date and time'
                                    : _pickupTime == null
                                      ? '⚠ Please select pickup time (10 AM - 5 PM)'
                                      : '⚠ Please accept terms and conditions',
                                  style: TextStyle(
                                    color: Colors.red.shade700,
                                    fontSize: 12,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }
        }