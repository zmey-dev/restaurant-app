import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../utils/responsive_utils.dart';
import '../models/order_item_model.dart';
import '../services/cart_service.dart';
import 'rewards_page.dart';
import 'burrito_order_page.dart';
import '../home/home_page.dart';
import 'widgets/bag_order_item_widget.dart';

class BagDetailComponent extends StatefulWidget {
  const BagDetailComponent({super.key});

  @override
  State<BagDetailComponent> createState() => _BagDetailComponentState();
}

class _BagDetailComponentState extends State<BagDetailComponent> {
  final CartService _cartService = CartService();
  final String _userId = FirebaseAuth.instance.currentUser?.uid ?? 'anonymous';

  // List to store added extra items with their quantities
  final List<Map<String, dynamic>> _addedExtraItems = [];
  // Track if reward card should be visible
  bool _showRewardCard = true;

  // Pricing configuration
  final double _deliveryFee = 2.93; // Configurable from admin panel

  void _addExtraItem(String imagePath, String title, String price) {
    setState(() {
      // Check if item already exists
      final existingIndex = _addedExtraItems.indexWhere(
        (item) => item['title'] == title,
      );

      if (existingIndex >= 0) {
        // Item exists, increase quantity
        _addedExtraItems[existingIndex]['quantity']++;
      } else {
        // Add new item
        _addedExtraItems.add({
          'imagePath': imagePath,
          'title': title,
          'price': price,
          'quantity': 1,
        });
      }
    });
  }

  void _removeExtraItem(int index) {
    setState(() {
      _addedExtraItems.removeAt(index);
    });
  }

  void _updateQuantity(int index, int delta) {
    setState(() {
      final newQuantity = _addedExtraItems[index]['quantity'] + delta;
      if (newQuantity > 0) {
        _addedExtraItems[index]['quantity'] = newQuantity;
      } else {
        _addedExtraItems.removeAt(index);
      }
    });
  }

  // Calculate subtotal (all cart items + extra items)
  double _calculateSubtotal(List<OrderItem> cartItems) {
    double subtotal = 0;

    // Add all cart items
    for (var item in cartItems) {
      subtotal += item.totalPrice;
    }

    // Add extra items
    for (var item in _addedExtraItems) {
      final priceStr = item['price'] as String;
      final price = double.tryParse(priceStr.replaceAll('\$', '')) ?? 0;
      final quantity = item['quantity'] as int;
      subtotal += price * quantity;
    }

    return subtotal;
  }

  // Calculate grand total (subtotal + delivery)
  double _calculateGrandTotal(List<OrderItem> cartItems) {
    return _calculateSubtotal(cartItems) + _deliveryFee;
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<OrderItem>>(
      stream: _cartService.getCartItems(_userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Text('Error: ${snapshot.error}'),
          );
        }

        final cartItems = snapshot.data ?? [];

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Cart items from Firebase
              ...cartItems.map((orderItem) {
                return BagOrderItemWidget(
                  orderItem: orderItem,
                  onEdit: () {
                    // Navigate to edit page with existing item data
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => BurritoOrderPage(
                          categoryId: orderItem.categoryId,
                          categoryName: orderItem.menuItemName,
                          categoryImagePath: orderItem.menuItemImage,
                          editingOrderItem: orderItem,
                        ),
                      ),
                    );
                  },
                  onDelete: () async {
                    await _cartService.removeFromCart(_userId, orderItem.id);
                  },
                  onQuantityChanged: (newQuantity) async {
                    await _cartService.updateCartItemQuantity(
                      _userId,
                      orderItem.id,
                      newQuantity,
                    );
                  },
                );
              }).toList(),

          // Added extra items
          ...List.generate(_addedExtraItems.length, (index) {
            final item = _addedExtraItems[index];
            return Container(
              margin: EdgeInsets.fromLTRB(
                context.responsive.wp(5.3),
                context.responsive.hp(2),
                context.responsive.wp(5.3),
                0,
              ),
              padding: EdgeInsets.all(context.responsive.wp(4.3)),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(context.responsive.wp(4.3)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: context.responsive.wp(2.7),
                    offset: Offset(0, context.responsive.hp(0.25)),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Item image
                  ClipRRect(
                    borderRadius: BorderRadius.circular(context.responsive.wp(3.2)),
                    child: Image.asset(
                      item['imagePath'],
                      width: context.responsive.wp(21.3),
                      height: context.responsive.wp(21.3),
                      fit: BoxFit.cover,
                    ),
                  ),
                  SizedBox(width: context.responsive.wp(3.2)),
                  // Item details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                item['title'],
                                style: TextStyle(
                                  color: const Color(0xFF2B475C),
                                  fontSize: context.responsive.sp(14),
                                  fontFamily: 'Poppins',
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Text(
                              item['price'],
                              style: TextStyle(
                                color: const Color(0xFF2B475C),
                                fontSize: context.responsive.sp(14),
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: context.responsive.hp(0.5)),
                        Text(
                          'Total ${item['price']}',
                          style: TextStyle(
                            color: const Color(0xFF4E4D4D).withOpacity(0.6),
                            fontSize: context.responsive.sp(12),
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        SizedBox(height: context.responsive.hp(1.5)),
                        // Quantity controls and delete button
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Quantity counter
                            Container(
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: const Color(0xFFE0E0E0),
                                  width: 1,
                                ),
                                borderRadius: BorderRadius.circular(context.responsive.wp(2.1)),
                              ),
                              child: Row(
                                children: [
                                  InkWell(
                                    onTap: () => _updateQuantity(index, -1),
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: context.responsive.wp(3.2),
                                        vertical: context.responsive.hp(0.75),
                                      ),
                                      child: Icon(
                                        Icons.remove,
                                        size: context.responsive.sp(16),
                                        color: const Color(0xFF2B475C),
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: context.responsive.wp(3.2),
                                      vertical: context.responsive.hp(0.75),
                                    ),
                                    child: Text(
                                      '${item['quantity']}',
                                      style: TextStyle(
                                        color: const Color(0xFF2B475C),
                                        fontSize: context.responsive.sp(14),
                                        fontFamily: 'Poppins',
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () => _updateQuantity(index, 1),
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: context.responsive.wp(3.2),
                                        vertical: context.responsive.hp(0.75),
                                      ),
                                      child: Icon(
                                        Icons.add,
                                        size: context.responsive.sp(16),
                                        color: const Color(0xFF2B475C),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Delete button
                            InkWell(
                              onTap: () => _removeExtraItem(index),
                              child: Padding(
                                padding: EdgeInsets.all(context.responsive.wp(2.1)),
                                child: Icon(
                                  Icons.delete_outline,
                                  size: context.responsive.sp(20),
                                  color: const Color(0xFF2B475C),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),

          SizedBox(height: context.responsive.hp(2)),
          // Add more products button
          Padding(
            padding: EdgeInsets.symmetric(horizontal: context.responsive.wp(5.3)),
            child: TextButton.icon(
              onPressed: () {
                // Navigate to main menu (home page)
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const HomePage(),
                  ),
                );
              },
              icon: Icon(
                Icons.add_circle_outline,
                color: const Color(0xFF5E8A75),
                size: context.responsive.sp(20),
              ),
              label: Text(
                'Agregar más productos',
                style: TextStyle(
                  color: const Color(0xFF5E8A75),
                  fontSize: context.responsive.sp(14),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
              ),
            ),
          ),
          SizedBox(height: context.responsive.hp(2)),
          // Extra touch message
          Padding(
            padding: EdgeInsets.symmetric(horizontal: context.responsive.wp(5.3)),
            child: Text(
              '¡Dale un toque extra a tu orden!',
              style: TextStyle(
                color: const Color(0xFF2B475C),
                fontSize: context.responsive.sp(16),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          SizedBox(height: context.responsive.hp(2)),
          // Extra items - always visible
          Padding(
            padding: EdgeInsets.symmetric(horizontal: context.responsive.wp(5.3)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildExtraItem('assets/shop/53.png', 'Chips n Guac', '\$1.99'),
                _buildExtraItem('assets/shop/52.png', 'Chips n queso', '\$2.99'),
                _buildExtraItem('assets/shop/54.png', 'Coca Cola', '\$1.29'),
              ],
            ),
          ),
          SizedBox(height: context.responsive.hp(3)),
          // Order summary section
          if (_showRewardCard)
            // With grey container and reward card
            Container(
              margin: EdgeInsets.symmetric(horizontal: context.responsive.wp(5.3)),
              decoration: BoxDecoration(
                color: const Color(0xFFE8E8E8),
                borderRadius: BorderRadius.circular(context.responsive.wp(4.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      context.responsive.wp(5.3),
                      context.responsive.hp(2),
                      context.responsive.wp(5.3),
                      context.responsive.hp(2),
                    ),
                    child: Text(
                      'Resumen de tu orden',
                      style: TextStyle(
                        color: const Color(0xFF2B475C),
                        fontSize: context.responsive.sp(16),
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  // Rewards card with dark background
                  Container(
                    margin: EdgeInsets.symmetric(horizontal: context.responsive.wp(5.3)),
                    padding: EdgeInsets.all(context.responsive.wp(5.3)),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2B475C),
                      borderRadius: BorderRadius.circular(context.responsive.wp(3.2)),
                    ),
                    child: Column(
                      children: [
                        // Chicken icon
                        Image.asset(
                          'assets/shop/55.png',
                          width: context.responsive.wp(13.3),
                          height: context.responsive.wp(13.3),
                          fit: BoxFit.contain,
                        ),
                        SizedBox(height: context.responsive.hp(1.5)),
                        Text(
                          '¡Tienes recompensas disponibles!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: context.responsive.sp(14),
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: context.responsive.hp(0.5)),
                        Text(
                          'Gallos acumulados: 200',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: context.responsive.sp(12),
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        SizedBox(height: context.responsive.hp(1.5)),
                        // Choose reward button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const RewardsPage(),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF5E8A75),
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(vertical: context.responsive.hp(1.25)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(context.responsive.wp(5.3)),
                              ),
                              elevation: 0,
                            ),
                            child: Text(
                              'Elige tu recompensa',
                              style: TextStyle(
                                fontSize: context.responsive.sp(13),
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: context.responsive.hp(1)),
                        Text(
                          'Límite: 1 recompensa por orden',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: context.responsive.sp(11),
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: context.responsive.hp(2)),
                  // Subtotal and Delivery
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      context.responsive.wp(5.3),
                      0,
                      context.responsive.wp(5.3),
                      context.responsive.hp(2.5),
                    ),
                    child: Column(
                      children: [
                        // Subtotal
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Subtotal',
                              style: TextStyle(
                                color: const Color(0xFF2B475C),
                                fontSize: context.responsive.sp(14),
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            Text(
                              '\$${_calculateSubtotal(cartItems).toStringAsFixed(2)}',
                              style: TextStyle(
                                color: const Color(0xFF2B475C),
                                fontSize: context.responsive.sp(14),
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: context.responsive.hp(1)),
                        // Delivery
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Envío',
                              style: TextStyle(
                                color: const Color(0xFF2B475C),
                                fontSize: context.responsive.sp(14),
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            Text(
                              '\$${_deliveryFee.toStringAsFixed(2)}',
                              style: TextStyle(
                                color: const Color(0xFF2B475C),
                                fontSize: context.responsive.sp(14),
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          else
            // Without grey container - just title and prices with no background
            Padding(
              padding: EdgeInsets.symmetric(horizontal: context.responsive.wp(5.3)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    'Resumen de tu orden',
                    style: TextStyle(
                      color: const Color(0xFF2B475C),
                      fontSize: context.responsive.sp(16),
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: context.responsive.hp(2)),
                  // Subtotal
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Subtotal',
                        style: TextStyle(
                          color: const Color(0xFF2B475C),
                          fontSize: context.responsive.sp(14),
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      Text(
                        '\$${_calculateSubtotal(cartItems).toStringAsFixed(2)}',
                        style: TextStyle(
                          color: const Color(0xFF2B475C),
                          fontSize: context.responsive.sp(14),
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: context.responsive.hp(1)),
                  // Delivery
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Envío',
                        style: TextStyle(
                          color: const Color(0xFF2B475C),
                          fontSize: context.responsive.sp(14),
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      Text(
                        '\$${_deliveryFee.toStringAsFixed(2)}',
                        style: TextStyle(
                          color: const Color(0xFF2B475C),
                          fontSize: context.responsive.sp(14),
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
              SizedBox(height: context.responsive.hp(12.5)), // Space for bottom button
            ],
          ),
        );
      },
    );
  }

  Widget _buildExtraItem(String imagePath, String title, String price) {
    return GestureDetector(
      onTap: () => _addExtraItem(imagePath, title, price),
      child: Container(
        width: context.responsive.wp(26.7),
        padding: EdgeInsets.all(context.responsive.wp(3.2)),
        decoration: BoxDecoration(
          color: const Color(0xFFF6F6F6),
          borderRadius: BorderRadius.circular(context.responsive.wp(3.2)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: context.responsive.wp(2.7),
              offset: Offset(0, context.responsive.hp(0.25)),
            ),
          ],
        ),
        child: Column(
          children: [
            Image.asset(
              imagePath,
              width: context.responsive.wp(13.3),
              height: context.responsive.wp(13.3),
              fit: BoxFit.contain,
            ),
            SizedBox(height: context.responsive.hp(1)),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: const Color(0xFF2B475C),
                fontSize: context.responsive.sp(11),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: context.responsive.hp(0.5)),
            Text(
              '+$price',
              style: TextStyle(
                color: const Color(0xFF5E8A75),
                fontSize: context.responsive.sp(11),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
