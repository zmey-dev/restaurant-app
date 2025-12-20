import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'dart:async';
import 'widgets/menu_item_widget.dart';
import '../shop/order_history_page.dart';
import '../shop/loyalty_page.dart';
import '../shop/bag_page.dart';
import '../shop/burrito_order_page.dart';
import '../utils/responsive_utils.dart';
import '../services/auth_service.dart';
import '../services/cart_service.dart';
import '../services/menu_service.dart';
import '../services/user_service.dart';
import '../services/loyalty_service.dart';
import '../models/menu_category_model.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentSlide = 0;
  int _bagItemCount = 0; // Track items in bag
  double _bagTotal = 0.0; // Track bag total
  String _userName = 'Usuario'; // Default name
  String _userGender = ''; // User gender for greeting
  int _userPoints = 0; // User loyalty points
  final AuthService _authService = AuthService();
  final CartService _cartService = CartService();
  final MenuService _menuService = MenuService();
  final UserService _userService = UserService();
  final LoyaltyService _loyaltyService = LoyaltyService();
  List<MenuCategory> _categories = [];
  StreamSubscription<int>? _pointsSubscription;

  final List<String> _bannerImages = [
    'assets/Banner Pics/\$5 Jueves.png',
    'assets/Banner Pics/4.png',
    'assets/Banner Pics/5.png',
    'assets/Banner Pics/I Love PDG.png',
    'assets/Banner Pics/Tacos.png',
  ];

  @override
  void initState() {
    super.initState();
    _loadUserName();
    _loadCategories();
    _listenToCartChanges();
    _listenToPointsChanges();
  }

  @override
  void dispose() {
    _pointsSubscription?.cancel();
    super.dispose();
  }

  void _listenToPointsChanges() {
    _pointsSubscription = _loyaltyService.getUserPointsStream().listen((points) {
      if (mounted) {
        setState(() {
          _userPoints = points;
        });
      }
    });
  }

  void _listenToCartChanges() {
    final user = _authService.currentUser;
    if (user != null) {
      // Listen to cart count
      _cartService.getCartItemsCount(user.uid).listen((count) {
        if (mounted) {
          setState(() {
            _bagItemCount = count;
          });
        }
      });

      // Listen to cart total
      _cartService.getCartTotal(user.uid).listen((total) {
        if (mounted) {
          setState(() {
            _bagTotal = total;
          });
        }
      });
    }
  }

  Future<void> _loadCategories() async {
    try {
      final categories = await _menuService.getCategories();
      if (mounted) {
        setState(() {
          _categories = categories;
        });
      }
    } catch (e) {
      print('Error loading categories: $e');
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Check if returning from another page with bag count
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map && args.containsKey('bagItemCount')) {
      setState(() {
        _bagItemCount = args['bagItemCount'] as int;
      });
    }
  }

  Future<void> _loadUserName() async {
    final userData = await _userService.getCurrentUserData();
    if (userData != null && mounted) {
      setState(() {
        _userName = userData.name;
        _userGender = userData.gender;
        _userPoints = userData.loyaltyPoints;
      });
    }
  }

  // Get greeting based on gender
  String _getGreeting() {
    if (_userGender.toLowerCase() == 'masculino' || _userGender.toLowerCase() == 'male') {
      return 'Bienvenido $_userName!';
    } else if (_userGender.toLowerCase() == 'femenino' || _userGender.toLowerCase() == 'female') {
      return 'Bienvenida $_userName!';
    } else {
      return '¡Hola $_userName!';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 80), // Space for sticky button
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
              // Header
              Container(
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Logo and bag icon
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Image.asset(
                          'assets/home/20.png',
                          height: context.responsive.hp(5.5),
                          fit: BoxFit.contain,
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => BagPage(showDetailedView: _bagItemCount > 0),
                              ),
                            );
                          },
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Image.asset(
                                'assets/home/13.png',
                                width: AppSizes.imageSmall(context),
                                height: AppSizes.imageSmall(context),
                                fit: BoxFit.contain,
                              ),
                              // Notification badge - only show if items in bag
                              if (_bagItemCount > 0)
                                Positioned(
                                  top: 0,
                                  right: 0,
                                  child: Container(
                                    width: AppSizes.iconMedium(context),
                                    height: AppSizes.iconMedium(context),
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Color(0xFF5E8A75),
                                    ),
                                    child: Center(
                                      child: Text(
                                        '$_bagItemCount',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontFamily: 'Poppins',
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    // Location button - centered
                    Center(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.pushNamed(context, '/my-addresses');
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: const Color(0xFF5E8A75),
                              width: AppSizes.borderWidth,
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Image.asset(
                                'assets/home/14.png',
                                width: AppSizes.iconSmall(context),
                                height: AppSizes.iconSmall(context),
                                color: const Color(0xFF5E8A75),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'PICKUP, DELIVERY O EN MESA',
                                style: TextStyle(
                                  color: Color(0xFF5E8A75),
                                  fontSize: 10,
                                  fontFamily: 'Poppins',
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Body content - Greeting section with white background
              Container(
                color: Colors.white,
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 2, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Greeting
                    Text(
                      _getGreeting(),
                      style: const TextStyle(
                        color: Color(0xFF2B475C),
                        fontSize: 24,
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Listo/a para ordenar.',
                      style: TextStyle(
                        color: const Color(0xFF4E4D4D).withOpacity(0.8),
                        fontSize: 13,
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Rewards card with pink background and shadow
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF0F3),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 10,
                            offset: const Offset(-2, 0),
                          ),
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 10,
                            offset: const Offset(2, 0),
                          ),
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: AppSizes.imageSmall(context),
                            height: AppSizes.imageSmall(context),
                            child: Center(
                              child: Image.asset(
                                'assets/home/17.png',
                                width: AppSizes.imageSmall(context),
                                height: AppSizes.imageSmall(context),
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Container(
                            width: AppSizes.dividerHeight,
                            height: AppSizes.imageSmall(context),
                            color: const Color(0xFFE0E0E0),
                          ),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                RichText(
                                  text: TextSpan(
                                    children: [
                                      TextSpan(
                                        text: '$_userPoints ',
                                        style: const TextStyle(
                                          color: Color(0xFF4E4D4D),
                                          fontSize: 22,
                                          fontFamily: 'Poppins',
                                          fontWeight: FontWeight.w700,
                                          height: 0.91, // 20px line height / 22px font size
                                        ),
                                      ),
                                      const TextSpan(
                                        text: 'gallos',
                                        style: TextStyle(
                                          color: Color(0xFF4E4D4D),
                                          fontSize: 22,
                                          fontFamily: 'Poppins',
                                          fontWeight: FontWeight.w700,
                                          height: 0.91, // 20px line height / 22px font size
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'disponibles',
                                  style: TextStyle(
                                    color: const Color(0xFF4E4D4D).withOpacity(0.7),
                                    fontSize: 12,
                                    fontFamily: 'Poppins',
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const LoyaltyPage(),
                                ),
                              );
                            },
                            child: Container(
                              width: AppSizes.imageSmall(context),
                              height: AppSizes.imageSmall(context),
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF5F5F5),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: const Color(0xFFE0E0E0),
                                  width: AppSizes.dividerHeight,
                                ),
                              ),
                              child: Image.asset(
                                'assets/home/19.png',
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Image swiper/carousel
              CarouselSlider(
                options: CarouselOptions(
                  height: context.responsive.hp(20),
                  viewportFraction: 0.88,
                  enlargeCenterPage: false,
                  autoPlay: true,
                  autoPlayInterval: const Duration(seconds: 4),
                  enableInfiniteScroll: true,
                  onPageChanged: (index, reason) {
                    setState(() {
                      _currentSlide = index;
                    });
                  },
                ),
                items: _bannerImages.map((imagePath) {
                  return Builder(
                    builder: (BuildContext context) {
                      return Container(
                        width: MediaQuery.of(context).size.width,
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.asset(
                            imagePath,
                            fit: BoxFit.cover,
                          ),
                        ),
                      );
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              // Carousel indicator dots
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: _bannerImages.asMap().entries.map((entry) {
                  return Container(
                    width: context.responsive.wp(1.5),
                    height: context.responsive.wp(1.5),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _currentSlide == entry.key
                          ? const Color(0xFF5E8A75)
                          : const Color(0xFFD9D9D9),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              // Menu section - centered
              Center(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'MENÚ',
                            style: TextStyle(
                              color: Color(0xFF5E8A75),
                              fontSize: 14,
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Container(
                            width: double.infinity,
                            height: AppSizes.borderWidth,
                            color: const Color(0xFF5E8A75),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    // Menu items - centered vertical list
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: _categories.isEmpty
                          ? const Center(
                              child: CircularProgressIndicator(
                                color: Color(0xFF5E8A75),
                              ),
                            )
                          : Column(
                              children: _categories.map((category) {
                                return MenuItemWidget(
                                  imagePath: category.imagePath,
                                  title: category.name,
                                  isFeatured: category.id == 'burrito',
                                  onTap: () {
                                    // All categories navigate to burrito_order_page
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => BurritoOrderPage(
                                          categoryId: category.id,
                                          categoryName: category.name,
                                          categoryImagePath: category.imagePath,
                                        ),
                                      ),
                                    );
                                  },
                                );
                              }).toList(),
                            ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
            // Sticky "Ver mi bolsa" button - only show if items in bag
            if (_bagItemCount > 0)
              Positioned(
                bottom: 80, // Position above bottom nav bar
                left: 20,
                right: 20,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const BagPage(showDetailedView: true),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF5E8A75),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 4,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Ver mi bolsa',
                        style: TextStyle(
                          fontSize: 15,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Total \$${_bagTotal.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Bag icon with notification badge
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Image.asset(
                            'assets/home/13.png',
                            width: AppSizes.iconLarge(context),
                            height: AppSizes.iconLarge(context),
                            color: Colors.white,
                          ),
                          // Notification badge on bag icon
                          Positioned(
                            top: -4,
                            right: -4,
                            child: Container(
                              width: AppSizes.iconSmall(context),
                              height: AppSizes.iconSmall(context),
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color(0xFF2B475C),
                              ),
                              child: Center(
                                child: Text(
                                  '$_bagItemCount',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontFamily: 'Poppins',
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
      // Bottom navigation bar
      bottomNavigationBar: Container(
        color: const Color(0xFFF8F8F8),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                GestureDetector(
                  onTap: () async {
                    await Navigator.pushNamed(context, '/profile');
                    // Reload user name when returning from profile page
                    _loadUserName();
                  },
                  child: _buildNavItem('PERFIL', false),
                ),
                _buildNavItem('MENÚ', true),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const OrderHistoryPage(),
                      ),
                    );
                  },
                  child: _buildNavItem('REORDENAR', false),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LoyaltyPage(),
                      ),
                    );
                  },
                  child: _buildNavItem('LEALTAD', false),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(String label, bool isSelected) {
    return Transform.translate(
      offset: const Offset(2, -2),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: isSelected ? const Color(0xFF5E8A75) : const Color(0xFF2B475C),
              fontSize: 14,
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 4),
          if (isSelected)
            Container(
              width: 40,
              height: 2,
              decoration: BoxDecoration(
                color: const Color(0xFF5E8A75),
                borderRadius: BorderRadius.circular(1),
              ),
            ),
        ],
      ),
    );
  }
}
