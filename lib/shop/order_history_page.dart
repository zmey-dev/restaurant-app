import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../utils/responsive_utils.dart';
import '../widgets/custom_back_button.dart';
import '../widgets/skeleton_loader.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/app_snackbar.dart';
import '../services/order_service.dart';
import '../services/cart_service.dart';
import '../models/order_model.dart' as order_model;
import 'widgets/order_history_item_widget.dart';
import '../home/home_page.dart';

class OrderHistoryPage extends StatefulWidget {
  const OrderHistoryPage({super.key});

  @override
  State<OrderHistoryPage> createState() => _OrderHistoryPageState();
}

class _OrderHistoryPageState extends State<OrderHistoryPage> {
  final OrderService _orderService = OrderService();
  final CartService _cartService = CartService();
  final String _userId = FirebaseAuth.instance.currentUser?.uid ?? 'anonymous';

  Future<void> _handleReorder(order_model.Order order) async {
    try {
      // Show loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        },
      );

      // Add all items from the order to the cart
      for (var item in order.items) {
        await _cartService.addToCart(_userId, item);
      }

      // Close loading dialog
      if (mounted) Navigator.pop(context);

      // Show success message
      if (mounted) {
        AppSnackbar.showSuccess(context, 'Productos agregados a tu bolsa');

        // Navigate to home page
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const HomePage(),
          ),
        );
      }
    } catch (e) {
      // Close loading dialog
      if (mounted) Navigator.pop(context);

      // Show error message
      if (mounted) {
        AppSnackbar.showError(
          context,
          AppSnackbar.getUserFriendlyMessage(e),
        );
      }
    }
  }

  Future<void> _handleOrderAction(order_model.Order order) async {
    switch (order.status) {
      case 'pending':
      case 'confirmed':
      case 'preparing':
      case 'ready':
        // Show order status dialog
        _showOrderStatusDialog(order);
        break;
      case 'delivered':
        // Reorder
        await _handleReorder(order);
        break;
      case 'cancelled':
        // Navigate to home to make new order
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const HomePage(),
          ),
        );
        break;
    }
  }

  void _showOrderStatusDialog(order_model.Order order) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(context.responsive.wp(5.3)),
          ),
          child: Padding(
            padding: EdgeInsets.all(context.responsive.wp(6.4)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Estado de la orden',
                  style: TextStyle(
                    color: const Color(0xFF2B475C),
                    fontSize: context.responsive.sp(18),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: context.responsive.hp(2)),
                Text(
                  'Tu orden está ${order.status == 'pending' ? 'pendiente' : order.status == 'confirmed' ? 'confirmada' : order.status == 'preparing' ? 'preparándose' : 'lista'}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: const Color(0xFF4E4D4D),
                    fontSize: context.responsive.sp(14),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w400,
                    height: 1.4,
                  ),
                ),
                SizedBox(height: context.responsive.hp(3)),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF5E8A75),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                      padding: EdgeInsets.symmetric(
                        vertical: context.responsive.hp(1.5),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'Cerrar',
                      style: TextStyle(
                        fontSize: context.responsive.sp(14),
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header with back button
            Container(
              color: Colors.white,
              padding: EdgeInsets.symmetric(
                horizontal: context.responsive.wp(5.3),
                vertical: context.responsive.hp(2),
              ),
              child: Row(
                children: [
                  CustomBackButton(
                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                  ),
                  SizedBox(width: context.responsive.wp(4.3)),
                  Text(
                    'Historial de pedidos',
                    style: TextStyle(
                      color: const Color(0xFF2B475C),
                      fontSize: context.responsive.sp(20),
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            // Order list from Firebase
            Expanded(
              child: FutureBuilder<List<order_model.Order>>(
                future: _orderService.getUserOrders(_userId),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return ListView.separated(
                      padding: EdgeInsets.all(context.responsive.wp(5.3)),
                      itemCount: 3,
                      separatorBuilder: (context, index) =>
                          SizedBox(height: context.responsive.hp(2)),
                      itemBuilder: (context, index) => const SkeletonOrderItem(),
                    );
                  }

                  if (snapshot.hasError) {
                    return EmptyStateWidget.error(
                      onRetry: () => setState(() {}),
                    );
                  }

                  final orders = snapshot.data ?? [];

                  if (orders.isEmpty) {
                    return EmptyStateWidget.orders(
                      onExplore: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const HomePage(),
                          ),
                        );
                      },
                    );
                  }

                  return ListView.separated(
                    padding: EdgeInsets.all(context.responsive.wp(5.3)),
                    itemCount: orders.length,
                    separatorBuilder: (context, index) =>
                        SizedBox(height: context.responsive.hp(2)),
                    itemBuilder: (context, index) {
                      return OrderHistoryItemWidget(
                        order: orders[index],
                        onButtonPressed: () => _handleOrderAction(orders[index]),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
