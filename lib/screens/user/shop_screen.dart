import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:shimmer/shimmer.dart';
import 'package:page_transition/page_transition.dart';
import 'package:photo_view/photo_view.dart';
import '../../state/cart_model.dart';
import '../../state/session_model.dart';
import '../../state/wishlist_model.dart';
import '../../models/toy.dart';
import '../../services/supabase_service.dart';
import '../../core/app_theme.dart';
import 'wishlist_screen.dart';
import 'phone_auth_screen.dart';
import 'my_orders_screen.dart';
import '../admin/admin_login_screen.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  int _logoTapCount = 0;

  // Fallback sample toys for when database access fails (403 error)
  static final List<Toy> _sampleToys = [
    Toy(
      id: 'sample-1',
      name: 'LEGO City Police Station',
      description: 'Build and play with this amazing police station set. Includes police cars, helicopters, and mini-figures.',
      price: 199,
      stock: 5,
      category: 'Building Blocks',
      ageMin: 5,
      ageMax: 12,
      imageUrl: 'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=400',
    ),
    Toy(
      id: 'sample-2',
      name: 'Remote Control Car',
      description: 'Fast racing car with remote control. Perfect for outdoor play and racing competitions.',
      price: 149,
      stock: 8,
      category: 'RC Vehicles',
      ageMin: 6,
      ageMax: 14,
      imageUrl: 'https://images.unsplash.com/photo-1464207687429-7505649dae38?w=400',
    ),
    Toy(
      id: 'sample-3',
      name: 'Dollhouse Mansion',
      description: 'Beautiful three-story dollhouse with furniture and accessories. Hours of imaginative play.',
      price: 249,
      stock: 3,
      category: 'Dolls & Accessories',
      ageMin: 3,
      ageMax: 10,
      imageUrl: 'https://images.unsplash.com/photo-1558618047-3c8c76ca7d13?w=400',
    ),
    Toy(
      id: 'sample-4',
      name: 'Art & Craft Set',
      description: 'Complete art set with crayons, markers, paint, and paper. Perfect for creative kids.',
      price: 89,
      stock: 10,
      category: 'Arts & Crafts',
      ageMin: 4,
      ageMax: 12,
      imageUrl: 'https://images.unsplash.com/photo-1513475382585-d06e58bcb0e0?w=400',
    ),
    Toy(
      id: 'sample-5',
      name: 'Puzzle Adventure',
      description: '1000-piece jigsaw puzzle featuring beautiful landscapes. Great for family time.',
      price: 59,
      stock: 15,
      category: 'Puzzles & Games',
      ageMin: 8,
      ageMax: 16,
      imageUrl: 'https://images.unsplash.com/photo-1606092195730-5d7b9af1efc5?w=400',
    ),
    Toy(
      id: 'sample-6',
      name: 'Robot Builder Kit',
      description: 'Build your own robot with this educational STEM kit. Includes motors, sensors, and programming guide.',
      price: 299,
      stock: 4,
      category: 'STEM & Learning',
      ageMin: 10,
      ageMax: 16,
      imageUrl: 'https://images.unsplash.com/photo-1485827404703-89b55fcc595e?w=400',
    ),
  ];

  // Build a toy card widget
  Widget _buildToyCard(BuildContext context, Toy t, int index, CartModel cart, WishlistModel wishlist) {
    return AnimationConfiguration.staggeredGrid(
      position: index,
      duration: const Duration(milliseconds: 600),
      columnCount: 2,
      child: SlideAnimation(
        verticalOffset: 50.0,
        child: FadeInAnimation(
          child: Card(
            clipBehavior: Clip.antiAliasWithSaveLayer,
            elevation: 4,
            shadowColor: AppTheme.primaryColor.withOpacity(0.2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Hero(
                        tag: 'toy-image-${t.id}',
                        child: GestureDetector(
                          onTap: () {
                            _showToyDetailBottomSheet(context, t);
                          },
                          child: t.imageUrl.isEmpty 
                            ? Container(
                                color: AppTheme.backgroundLight,
                                child: Icon(
                                  Icons.toys_outlined, 
                                  size: 48,
                                  color: AppTheme.textSecondaryLight,
                                ),
                              )
                            : CachedNetworkImage(
                                imageUrl: t.imageUrl,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => Shimmer.fromColors(
                                  baseColor: Colors.grey[300]!,
                                  highlightColor: Colors.grey[100]!,
                                  child: Container(
                                    color: Colors.white,
                                  ),
                                ),
                                errorWidget: (context, url, error) => Container(
                                  color: AppTheme.backgroundLight,
                                  child: Icon(
                                    Icons.error_outline,
                                    color: AppTheme.error,
                                    size: 32,
                                  ),
                                ),
                              ),
                        ),
                      ),
                      // Wishlist button
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Consumer<WishlistModel>(
                          builder: (context, wishlist, child) {
                            final isWishlisted = wishlist.toyIds.contains(t.id);
                            return GestureDetector(
                              onTap: () {
                                if (isWishlisted) {
                                  wishlist.remove(t.id);
                                } else {
                                  wishlist.add(t.id);
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.9),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  isWishlisted ? Icons.favorite : Icons.favorite_border,
                                  color: isWishlisted ? AppTheme.error : AppTheme.textSecondaryLight,
                                  size: 20,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      if (t.stock <= 0)
                        Container(
                          color: Colors.black.withOpacity(0.7),
                          child: Center(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: AppTheme.error,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                'Out of Stock',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '₹${t.price} / rental',
                        style: TextStyle(
                          color: AppTheme.secondaryColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: t.stock <= 0 ? null : () async {
                            // Rent Now flow: directly create a rental order for this toy
                            await _rentNow(context, t);
                          },
                          icon: const Icon(Icons.shopping_bag, size: 16),
                          label: const Text('Rent Now'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: t.stock <= 0 ? Colors.grey : AppTheme.primaryColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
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
      // push phone auth and return here after login
      final res = await Navigator.push<bool?>(
        context,
        MaterialPageRoute(builder: (_) => const PhoneAuthScreen(returnToCaller: true)),
      );
      if (res != true && session.uid == null) {
        // user didn't complete login
        return;
      }
    }

    // Re-check session
    if (session.uid == null) return;

    // Check active rented toys count (pending/confirmed)
    try {
      final rows = await supa.client
          .from('rental_orders')
          .select('toy_ids')
          .filter('status', 'in', ['pending', 'confirmed'])
          .eq('user_id', session.uid!);      int existing = 0;
      for (final r in (rows as List)) {
        final list = r['toy_ids'] as List?;
        if (list != null) existing += list.length;
      }

      if (existing >= 3) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('You cannot rent more than 3 toys at a time')),
          );
        }
        return;
      }

      if (existing + 1 > 3) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Renting this toy would exceed your 3-toy limit')),
          );
        }
        return;
      }

      // Create rental order
      await supa.client.from('rental_orders').insert({
        'user_id': session.uid,
        'child_name': session.childName ?? 'Not provided',
        'phone': session.phone ?? session.email ?? '',
        'toy_ids': [toy.id],
        'pickup_date': null,
        'status': 'pending',
        'notify_when_available': false,
      });

      if (context.mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.check_circle, size: 72, color: Colors.green),
                    const SizedBox(height: 16),
                    const Text('Rental Created', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    const Text('Your rental request has been placed. Please pay at pickup.'),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('OK'),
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
          SnackBar(content: Text('Failed to create rental: $e')),
        );
      }
    }
  }

  // Function to show toy detail bottom sheet
  void _showToyDetailBottomSheet(BuildContext context, Toy toy) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.9,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return StatefulBuilder(
              builder: (context, setState) {
                int _currentImageIndex = 0;
                final PageController _pageController = PageController();
                
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(24),
                      topRight: Radius.circular(24),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, -5),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Drag handle
                      Container(
                        margin: const EdgeInsets.only(top: 12),
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      Expanded(
                        child: ListView(
                          controller: scrollController,
                          padding: const EdgeInsets.all(24),
                          children: [
                            // Image gallery section
                            Container(
                              height: 300,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme.primaryColor.withOpacity(0.1),
                                    blurRadius: 10,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(20),
                                    child: toy.imageUrls.isEmpty 
                                      ? Container(
                                          color: AppTheme.backgroundLight,
                                          child: Icon(
                                            Icons.toys_outlined,
                                            size: 100,
                                            color: AppTheme.textSecondaryLight,
                                          ),
                                        )
                                      : PageView.builder(
                                          controller: _pageController,
                                          itemCount: toy.imageUrls.length,
                                          onPageChanged: (index) {
                                            setState(() {
                                              _currentImageIndex = index;
                                            });
                                          },
                                          itemBuilder: (context, index) {
                                            return GestureDetector(
                                              onTap: () {
                                                Navigator.push(
                                                  context,
                                                  PageTransition(
                                                    type: PageTransitionType.fade,
                                                    child: PhotoView(
                                                      imageProvider: CachedNetworkImageProvider(toy.imageUrls[index]),
                                                      backgroundDecoration: const BoxDecoration(
                                                        color: Colors.black,
                                                      ),
                                                      minScale: PhotoViewComputedScale.contained,
                                                      maxScale: PhotoViewComputedScale.covered * 2,
                                                    ),
                                                  ),
                                                );
                                              },
                                              child: Hero(
                                                tag: 'toy-image-${toy.id}-$index',
                                                child: CachedNetworkImage(
                                                  imageUrl: toy.imageUrls[index],
                                                  fit: BoxFit.cover,
                                                  placeholder: (context, url) => Shimmer.fromColors(
                                                    baseColor: Colors.grey[300]!,
                                                    highlightColor: Colors.grey[100]!,
                                                    child: Container(color: Colors.white),
                                                  ),
                                                  errorWidget: (context, url, error) => Container(
                                                    color: AppTheme.backgroundLight,
                                                    child: Icon(
                                                      Icons.error_outline,
                                                      size: 50,
                                                      color: AppTheme.error,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                  ),
                                  // Image indicators
                                  if (toy.imageUrls.length > 1)
                                    Positioned(
                                      bottom: 16,
                                      left: 0,
                                      right: 0,
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: List.generate(
                                          toy.imageUrls.length,
                                          (index) => Container(
                                            margin: const EdgeInsets.symmetric(horizontal: 4),
                                            width: 8,
                                            height: 8,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: _currentImageIndex == index
                                                  ? AppTheme.primaryColor
                                                  : Colors.white.withOpacity(0.5),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black.withOpacity(0.3),
                                                  blurRadius: 4,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                            
                            // Title and price
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        toy.name,
                                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: AppTheme.textPrimaryLight,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: AppTheme.secondaryColor.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          '₹${toy.price} / rental period',
                                          style: TextStyle(
                                            color: AppTheme.secondaryColor,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Consumer<WishlistModel>(
                                  builder: (context, wishlist, child) {
                                    final isWishlisted = wishlist.toyIds.contains(toy.id);
                                    return Container(
                                      decoration: BoxDecoration(
                                        color: isWishlisted 
                                          ? AppTheme.error.withOpacity(0.1) 
                                          : AppTheme.backgroundLight,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: IconButton(
                                        onPressed: () {
                                          if (isWishlisted) {
                                            wishlist.remove(toy.id);
                                          } else {
                                            wishlist.add(toy.id);
                                          }
                                        },
                                        icon: Icon(
                                          isWishlisted ? Icons.favorite : Icons.favorite_border,
                                          color: isWishlisted ? AppTheme.error : AppTheme.textSecondaryLight,
                                          size: 28,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                            
                            const SizedBox(height: 20),
                            
                            // Info cards
                            Row(
                              children: [
                                Expanded(
                                  child: _buildInfoCard(
                                    Icons.category_outlined,
                                    'Category',
                                    toy.category,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildInfoCard(
                                    Icons.child_care,
                                    'Age Range',
                                    '${toy.ageMin}-${toy.ageMax} years',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            _buildInfoCard(
                              Icons.inventory_2_outlined,
                              'Stock Available',
                              toy.stock > 0 ? '${toy.stock} units' : 'Out of stock',
                              color: toy.stock > 0 ? AppTheme.success : AppTheme.error,
                            ),
                            
                            const SizedBox(height: 20),
                            
                            // Description
                            Text(
                              'Description',
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textPrimaryLight,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppTheme.backgroundLight,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: AppTheme.primaryColor.withOpacity(0.1),
                                ),
                              ),
                              child: Text(
                                toy.description,
                                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  color: AppTheme.textSecondaryLight,
                                  height: 1.6,
                                ),
                              ),
                            ),
                            
                            const SizedBox(height: 30),
                            
                            // Rent Now button
                            Consumer<CartModel>(
                              builder: (context, cart, child) {
                                return ElevatedButton.icon(
                                  onPressed: toy.stock <= 0 ? null : () async {
                                    // Close the modal and trigger rent now
                                    Navigator.pop(context);
                                    await _rentNow(context, toy);
                                  },
                                  icon: const Icon(Icons.shopping_bag_outlined),
                                  label: Text(toy.stock <= 0 ? 'Out of Stock' : 'Rent Now'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: toy.stock <= 0 ? Colors.grey : AppTheme.primaryColor,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                    minimumSize: const Size(double.infinity, 50),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                ).animate()
                                  .fadeIn(duration: 400.ms)
                                  .slideY(begin: 20, end: 0, duration: 400.ms, curve: Curves.easeOutQuad);
                              },
                            ),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildInfoCard(IconData icon, String label, String value, {Color? color}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.backgroundLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.primaryColor.withOpacity(0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: color ?? AppTheme.primaryColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondaryLight,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color ?? AppTheme.textPrimaryLight,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartModel>();
    final wishlist = context.watch<WishlistModel>();
    final supabaseService = SupabaseService();
    final session = context.watch<SessionModel>();

    // Initialize wishlist with user ID if available
    if (session.uid != null) {
      wishlist.init(session.uid!);
    }
    
    // No automatic login prompt - users can browse without logging in

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            GestureDetector(
              onTap: () {
                setState(() {
                  _logoTapCount++;
                });
                
                // Show admin login after 5 taps (only on logo image)
                if (_logoTapCount >= 5) {
                  _logoTapCount = 0; // Reset counter
                  // Show success feedback before navigation
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.admin_panel_settings, color: Colors.white, size: 20),
                          SizedBox(width: 8),
                          Text('Opening Admin Login...'),
                        ],
                      ),
                      backgroundColor: AppTheme.primaryColor,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      duration: const Duration(milliseconds: 800),
                    ),
                  );
                  
                  // Delay navigation slightly for better UX
                  Future.delayed(const Duration(milliseconds: 300), () {
                    if (mounted) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const AdminLoginScreen()),
                      );
                    }
                  });
                }
                
                // Reset counter after 3 seconds if not completed
                Future.delayed(const Duration(seconds: 3), () {
                  if (mounted) {
                    setState(() {
                      _logoTapCount = 0;
                    });
                  }
                });
              },
              child: Image.asset(
                'assets/logo.png',
                width: 32,
                height: 32,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'V Care',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
            ),
          ],
        ).animate().fadeIn(duration: 500.ms).slideX(
          begin: -20, 
          end: 0, 
          curve: Curves.easeOutQuad,
          duration: 500.ms
        ),
        backgroundColor: Colors.white.withOpacity(0.95),
        elevation: 0,
        scrolledUnderElevation: 3,
        shadowColor: AppTheme.primaryColor.withOpacity(0.2),
        actions: [
          // Wishlist button
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.favorite_border_outlined),
                onPressed: () => Navigator.push(
                  context, 
                  PageTransition(
                    type: PageTransitionType.rightToLeft, 
                    child: const WishlistScreen()
                  )
                ),
              ),
              if (wishlist.toyIds.isNotEmpty)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: AppTheme.error,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                    child: Text(
                      '${wishlist.toyIds.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ).animate(delay: 200.ms)
                    .scale(duration: 300.ms, curve: Curves.elasticOut),
                ),
            ],
          ),
          // My Orders button
          IconButton(
            icon: const Icon(Icons.history_outlined),
            tooltip: 'My Orders',
            onPressed: () => Navigator.push(
              context, 
              PageTransition(
                type: PageTransitionType.rightToLeft, 
                child: const MyOrdersScreen()
              )
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: StreamBuilder<List<Toy>>(
        stream: supabaseService.watchToys(),
        builder: (context, snap) {
          // Check if it's a 403 error and use sample data instead
          if (snap.hasError && snap.error.toString().contains('403')) {
            final toys = _sampleToys;
            // Show sample data with demo banner
            return SafeArea(
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    child: Text(
                      '📱 Demo Mode - Sample Data',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Expanded(
                    child: AnimationLimiter(
                      child: GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2, 
                          mainAxisSpacing: 16, 
                          crossAxisSpacing: 16, 
                          childAspectRatio: 0.65,
                        ),
                        itemCount: toys.length,
                        itemBuilder: (context, i) {
                          final t = toys[i];
                          return _buildToyCard(context, t, i, cart, wishlist);
                        },
                      ),
                    ),
                  ),
                ],
              ),
            );
          }
          
          if (snap.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: AppTheme.error,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Error loading toys',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppTheme.error,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      'Please check your internet connection and try again.\n\nError: ${snap.error}',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textSecondaryLight,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      // Force rebuild by creating new SupabaseService instance
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => const ShopScreen()),
                      );
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }
          
          if (!snap.hasData) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    color: AppTheme.primaryColor,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Loading toys...',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppTheme.textSecondaryLight,
                    ),
                  ),
                ],
              ),
            );
          }
          
          final toys = snap.data!;
          
          if (toys.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.toys_outlined,
                    size: 80,
                    color: AppTheme.textSecondaryLight,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'No toys available',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppTheme.textSecondaryLight,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Check back later for new toys!',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textSecondaryLight,
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => const ShopScreen()),
                      );
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Refresh'),
                  ),
                ],
              ),
            );
          }
          
          return SafeArea(
            child: AnimationLimiter(
              child: GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, 
                  mainAxisSpacing: 16, 
                  crossAxisSpacing: 16, 
                  childAspectRatio: 0.65,
                ),
                itemCount: toys.length,
                itemBuilder: (context, i) {
                  final t = toys[i];
                  return _buildToyCard(context, t, i, cart, wishlist);
                },
              ),
            ),
          );
        },
      ),
    );
  }
}