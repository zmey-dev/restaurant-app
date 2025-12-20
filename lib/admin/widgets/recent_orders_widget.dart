import 'package:flutter/material.dart';
import 'dart:async';
import '../services/admin_service.dart';

class RecentOrdersWidget extends StatefulWidget {
  final VoidCallback? onViewAll;

  const RecentOrdersWidget({
    super.key,
    this.onViewAll,
  });

  @override
  State<RecentOrdersWidget> createState() => _RecentOrdersWidgetState();
}

class _RecentOrdersWidgetState extends State<RecentOrdersWidget> {
  final AdminService _adminService = AdminService();
  List<Map<String, dynamic>> _recentActivity = [];
  StreamSubscription? _subscription;

  bool _isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < 800;
  }

  @override
  void initState() {
    super.initState();
    _setupStream();
  }

  void _setupStream() {
    _subscription = _adminService.getRecentActivityStream(limit: 5).listen(
      (activity) {
        if (mounted) {
          setState(() {
            _recentActivity = activity;
          });
        }
      },
    );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = _isMobile(context);

    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      decoration: BoxDecoration(
        color: const Color(0xFF252836),
        borderRadius: BorderRadius.circular(isMobile ? 16 : 20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(isMobile ? 8 : 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2196F3).withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(isMobile ? 10 : 12),
                      ),
                      child: Icon(
                        Icons.receipt_long_rounded,
                        color: const Color(0xFF2196F3),
                        size: isMobile ? 18 : 22,
                      ),
                    ),
                    SizedBox(width: isMobile ? 10 : 12),
                    Flexible(
                      child: Text(
                        isMobile ? 'Pedidos Recientes' : 'Pedidos Recientes',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isMobile ? 14 : 16,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: widget.onViewAll,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 8 : 12,
                    vertical: isMobile ? 4 : 8,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'Ver todos',
                  style: TextStyle(
                    color: const Color(0xFF6C63FF),
                    fontSize: isMobile ? 11 : 13,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: isMobile ? 16 : 20),
          if (_recentActivity.isEmpty)
            Center(
              child: Padding(
                padding: EdgeInsets.all(isMobile ? 24 : 40),
                child: Column(
                  children: [
                    Icon(
                      Icons.receipt_long_outlined,
                      color: Colors.white.withValues(alpha: 0.3),
                      size: isMobile ? 36 : 48,
                    ),
                    SizedBox(height: isMobile ? 8 : 12),
                    Text(
                      'No hay pedidos recientes',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.5),
                        fontSize: isMobile ? 12 : 14,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Column(
              children: _recentActivity.map((order) {
                return _buildOrderItem(order, isMobile);
              }).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildOrderItem(Map<String, dynamic> order, bool isMobile) {
    final status = order['status'] ?? 'pending';
    final orderType = order['orderType'] ?? 'pickup';
    final totalAmount = (order['totalAmount'] ?? 0).toDouble();
    final orderId = order['id'] ?? '';
    final shortId = orderId.length > 6
        ? orderId.substring(orderId.length - 6).toUpperCase()
        : orderId.toUpperCase();

    return Container(
      margin: EdgeInsets.only(bottom: isMobile ? 8 : 12),
      padding: EdgeInsets.all(isMobile ? 12 : 16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1D29),
        borderRadius: BorderRadius.circular(isMobile ? 10 : 14),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.05),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Order type icon
          Container(
            padding: EdgeInsets.all(isMobile ? 8 : 10),
            decoration: BoxDecoration(
              color: _getOrderTypeColor(orderType).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(isMobile ? 8 : 10),
            ),
            child: Icon(
              _getOrderTypeIcon(orderType),
              color: _getOrderTypeColor(orderType),
              size: isMobile ? 16 : 20,
            ),
          ),
          SizedBox(width: isMobile ? 10 : 14),
          // Order info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '#$shortId',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isMobile ? 12 : 14,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _getOrderTypeLabel(orderType),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: isMobile ? 10 : 12,
                    fontFamily: 'Poppins',
                  ),
                ),
              ],
            ),
          ),
          // Amount
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '\$${totalAmount.toStringAsFixed(2)}',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isMobile ? 12 : 14,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: isMobile ? 2 : 4),
              _buildStatusBadge(status, isMobile),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status, bool isMobile) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 6 : 10,
        vertical: isMobile ? 2 : 4,
      ),
      decoration: BoxDecoration(
        color: _getStatusColor(status).withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _getStatusLabel(status),
        style: TextStyle(
          color: _getStatusColor(status),
          fontSize: isMobile ? 8 : 10,
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return const Color(0xFFFF9800);
      case 'confirmed':
        return const Color(0xFF2196F3);
      case 'preparing':
        return const Color(0xFFE53935);
      case 'ready':
        return const Color(0xFF9C27B0);
      case 'delivered':
        return const Color(0xFF4CAF50);
      case 'cancelled':
        return const Color(0xFF757575);
      default:
        return const Color(0xFF9E9E9E);
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'pending':
        return 'Pendiente';
      case 'confirmed':
        return 'Confirmado';
      case 'preparing':
        return 'Preparando';
      case 'ready':
        return 'Listo';
      case 'delivered':
        return 'Entregado';
      case 'cancelled':
        return 'Cancelado';
      default:
        return status;
    }
  }

  IconData _getOrderTypeIcon(String orderType) {
    switch (orderType) {
      case 'delivery':
        return Icons.delivery_dining;
      case 'pickup':
        return Icons.shopping_bag_outlined;
      case 'mesa':
        return Icons.table_restaurant;
      default:
        return Icons.receipt_long;
    }
  }

  Color _getOrderTypeColor(String orderType) {
    switch (orderType) {
      case 'delivery':
        return const Color(0xFF2196F3);
      case 'pickup':
        return const Color(0xFF4CAF50);
      case 'mesa':
        return const Color(0xFFFF9800);
      default:
        return const Color(0xFF9E9E9E);
    }
  }

  String _getOrderTypeLabel(String orderType) {
    switch (orderType) {
      case 'delivery':
        return 'Delivery';
      case 'pickup':
        return 'Pickup';
      case 'mesa':
        return 'Mesa';
      default:
        return orderType;
    }
  }
}
