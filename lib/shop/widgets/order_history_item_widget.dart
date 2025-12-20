import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../utils/responsive_utils.dart';
import '../../models/order_model.dart' as order_model;

class OrderHistoryItemWidget extends StatelessWidget {
  final order_model.Order order;
  final VoidCallback? onButtonPressed;

  const OrderHistoryItemWidget({
    super.key,
    required this.order,
    this.onButtonPressed,
  });

  String _getStatusText() {
    switch (order.status) {
      case 'pending':
        return 'PENDIENTE';
      case 'confirmed':
        return 'CONFIRMADO';
      case 'preparing':
        return 'PREPARANDO';
      case 'ready':
        return 'LISTO';
      case 'delivered':
        return 'ENTREGADO';
      case 'cancelled':
        return 'CANCELADO';
      default:
        return order.status.toUpperCase();
    }
  }

  Color _getStatusColor() {
    switch (order.status) {
      case 'pending':
        return const Color(0xFFFFA726); // Orange
      case 'confirmed':
        return const Color(0xFF5E8A75); // Green
      case 'preparing':
        return const Color(0xFF4A9EE0); // Blue
      case 'ready':
        return const Color(0xFF66BB6A); // Light green
      case 'delivered':
        return const Color(0xFF66BB6A); // Green
      case 'cancelled':
        return const Color(0xFFEF5350); // Red
      default:
        return const Color(0xFF6B6B6B); // Gray
    }
  }

  String _getButtonText() {
    switch (order.status) {
      case 'pending':
      case 'confirmed':
      case 'preparing':
      case 'ready':
        return 'Ver estatus de orden';
      case 'delivered':
        return 'Reordenar';
      case 'cancelled':
        return 'Ordenar';
      default:
        return 'Ver orden';
    }
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd MMMM, yyyy', 'es_ES').format(date);
  }

  String _formatTime(DateTime date) {
    return DateFormat('h:mm a').format(date);
  }

  String _getProductCount() {
    final totalItems = order.items.fold(0, (sum, item) => sum + item.quantity);
    return '$totalItems Producto${totalItems != 1 ? 's' : ''}';
  }

  String _getOrderNumber() {
    // Use the last 6 characters of the order ID
    return order.id.length >= 6
        ? order.id.substring(order.id.length - 6)
        : order.id.padLeft(6, '0');
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(context.responsive.wp(5.3)),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F6F6),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 15,
            offset: const Offset(-4.5, 6),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 15,
            offset: const Offset(4.5, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left side content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Ticket and price row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Ticket: ${_getOrderNumber()}',
                          style: const TextStyle(
                            color: Color(0xFF2B475C),
                            fontSize: 14,
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '\$${order.totalAmount.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: Color(0xFF2B475C),
                            fontSize: 16,
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Date and time
                    Text(
                      '${_formatDate(order.createdAt)} | ${_formatTime(order.createdAt)}',
                      style: TextStyle(
                        color: const Color(0xFF4E4D4D).withOpacity(0.7),
                        fontSize: 12,
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Products count
                    Text(
                      _getProductCount(),
                      style: TextStyle(
                        color: const Color(0xFF4E4D4D).withOpacity(0.7),
                        fontSize: 12,
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Status badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: _getStatusColor(),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _getStatusText(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              // Right side - Food image (first item in order)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: order.items.isNotEmpty
                    ? Image.asset(
                        order.items.first.menuItemImage,
                        width: context.responsive.wp(26.4),
                        height: context.responsive.wp(26.4),
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: context.responsive.wp(26.4),
                            height: context.responsive.wp(26.4),
                            color: Colors.grey.shade300,
                            child: const Icon(Icons.fastfood, size: 40),
                          );
                        },
                      )
                    : Container(
                        width: context.responsive.wp(26.4),
                        height: context.responsive.wp(26.4),
                        color: Colors.grey.shade300,
                        child: const Icon(Icons.fastfood, size: 40),
                      ),
              ),
            ],
          ),
          SizedBox(height: context.responsive.hp(2)),
          // Action button - centered across full width
          Center(
            child: SizedBox(
              width: context.responsive.wp(57.6),
              height: context.responsive.hp(4.6),
              child: ElevatedButton(
                onPressed: onButtonPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5E8A75),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                  elevation: 0,
                  padding: EdgeInsets.zero,
                ),
                child: Text(
                  _getButtonText(),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: context.responsive.sp(14),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
