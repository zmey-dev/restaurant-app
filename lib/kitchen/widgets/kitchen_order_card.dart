import 'package:flutter/material.dart';
import '../../models/order_model.dart' as order_model;
import '../kitchen_service.dart';

class KitchenOrderCard extends StatelessWidget {
  final order_model.Order order;
  final VoidCallback? onTap;
  final VoidCallback? onStartPreparing;
  final VoidCallback? onMarkReady;
  final VoidCallback? onMarkDelivered;

  const KitchenOrderCard({
    super.key,
    required this.order,
    this.onTap,
    this.onStartPreparing,
    this.onMarkReady,
    this.onMarkDelivered,
  });

  String _getOrderNumber() {
    if (order.id.length >= 6) {
      return order.id.substring(order.id.length - 6).toUpperCase();
    }
    return order.id.toUpperCase();
  }

  String _getTimeElapsed() {
    final elapsed = DateTime.now().difference(order.createdAt);
    if (elapsed.inMinutes < 1) {
      return 'Ahora';
    } else if (elapsed.inMinutes < 60) {
      return '${elapsed.inMinutes} min';
    } else {
      return '${elapsed.inHours}h ${elapsed.inMinutes % 60}m';
    }
  }

  Color _getStatusColor() {
    switch (order.status) {
      case 'pending':
        return const Color(0xFFFF9800);
      case 'confirmed':
        return const Color(0xFF2196F3);
      case 'preparing':
        return const Color(0xFFE53935);
      case 'ready':
        return const Color(0xFF4CAF50);
      default:
        return const Color(0xFF9E9E9E);
    }
  }

  String _getStatusText() {
    switch (order.status) {
      case 'pending':
        return 'PENDIENTE';
      case 'confirmed':
        return 'CONFIRMADO';
      case 'preparing':
        return 'COCINANDO';
      case 'ready':
        return 'LISTO';
      default:
        return order.status.toUpperCase();
    }
  }

  IconData _getOrderTypeIcon() {
    switch (order.orderType) {
      case 'delivery':
        return Icons.delivery_dining;
      case 'pickup':
        return Icons.shopping_bag_outlined;
      case 'mesa':
        return Icons.table_restaurant;
      default:
        return Icons.restaurant;
    }
  }

  String _getOrderTypeText() {
    switch (order.orderType) {
      case 'delivery':
        return 'Domicilio';
      case 'pickup':
        return 'Recoger';
      case 'mesa':
        return 'Mesa ${order.tableNumber ?? ""}';
      default:
        return order.orderType;
    }
  }

  bool _isUrgent() {
    return KitchenService().isOrderUrgent(order);
  }

  bool _isCritical() {
    return KitchenService().isOrderCritical(order);
  }

  @override
  Widget build(BuildContext context) {
    final isUrgent = _isUrgent();
    final isCritical = _isCritical();
    final statusColor = _getStatusColor();

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isCritical
                ? const Color(0xFFE53935)
                : isUrgent
                    ? const Color(0xFFFF9800)
                    : Colors.transparent,
            width: isCritical || isUrgent ? 2 : 0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            // Header row
            Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.08),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  // Order number
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: statusColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '#${_getOrderNumber()}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),

                  // Order type badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2B475C).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _getOrderTypeIcon(),
                          size: 14,
                          color: const Color(0xFF2B475C),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _getOrderTypeText(),
                          style: const TextStyle(
                            color: Color(0xFF2B475C),
                            fontSize: 11,
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),

                  // Time elapsed with urgency indicator
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: isCritical
                          ? const Color(0xFFE53935).withValues(alpha: 0.15)
                          : isUrgent
                              ? const Color(0xFFFF9800).withValues(alpha: 0.15)
                              : const Color(0xFFE0E0E0),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 12,
                          color: isCritical
                              ? const Color(0xFFE53935)
                              : isUrgent
                                  ? const Color(0xFFFF9800)
                                  : const Color(0xFF666666),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _getTimeElapsed(),
                          style: TextStyle(
                            color: isCritical
                                ? const Color(0xFFE53935)
                                : isUrgent
                                    ? const Color(0xFFFF9800)
                                    : const Color(0xFF666666),
                            fontSize: 11,
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Items list
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Items preview (max 3 items shown)
                  ...order.items.take(3).map((item) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Quantity badge
                        Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: const Color(0xFF5E8A75).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Center(
                            child: Text(
                              '${item.quantity}x',
                              style: const TextStyle(
                                color: Color(0xFF5E8A75),
                                fontSize: 11,
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        // Item details
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.menuItemName,
                                style: const TextStyle(
                                  color: Color(0xFF2B475C),
                                  fontSize: 13,
                                  fontFamily: 'Poppins',
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (item.selectedModifiers.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Text(
                                    item.selectedModifiers.map((m) => m.name).join(', '),
                                    style: const TextStyle(
                                      color: Color(0xFF9E9E9E),
                                      fontSize: 11,
                                      fontFamily: 'Poppins',
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )),

                  // More items indicator
                  if (order.items.length > 3)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        '+${order.items.length - 3} más productos',
                        style: const TextStyle(
                          color: Color(0xFF5E8A75),
                          fontSize: 12,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Action buttons
            Container(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
              child: Row(
                children: [
                  // Status badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: statusColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _getStatusText(),
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 11,
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),

                  // Action button
                  if (onStartPreparing != null)
                    _buildActionButton(
                      label: 'Empezar',
                      icon: Icons.local_fire_department,
                      color: const Color(0xFFE53935),
                      onPressed: onStartPreparing!,
                    ),

                  if (onMarkReady != null)
                    _buildActionButton(
                      label: 'Marcar Listo',
                      icon: Icons.check_circle,
                      color: const Color(0xFF4CAF50),
                      onPressed: onMarkReady!,
                    ),

                  if (onMarkDelivered != null)
                    _buildActionButton(
                      label: 'Completar',
                      icon: Icons.done_all,
                      color: const Color(0xFF2196F3),
                      onPressed: onMarkDelivered!,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 16,
                color: Colors.white,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
