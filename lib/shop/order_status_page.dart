import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'order_summary_page.dart';
import '../utils/responsive_utils.dart';
import '../widgets/custom_back_button.dart';
import '../services/order_service.dart';
import '../models/order_model.dart' as order_model;

class OrderStatusPage extends StatefulWidget {
  final String? orderId;
  final String orderNumber;

  const OrderStatusPage({
    super.key,
    this.orderId,
    this.orderNumber = '',
  });

  @override
  State<OrderStatusPage> createState() => _OrderStatusPageState();
}

class _OrderStatusPageState extends State<OrderStatusPage> {
  final OrderService _orderService = OrderService();
  order_model.Order? _order;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadOrder();
  }

  Future<void> _loadOrder() async {
    if (widget.orderId == null) {
      setState(() {
        _isLoading = false;
        _error = 'No order ID provided';
      });
      return;
    }

    try {
      final order = await _orderService.getOrderById(widget.orderId!);
      if (mounted) {
        setState(() {
          _order = order;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Error loading order: $e';
          _isLoading = false;
        });
      }
    }
  }

  String _getOrderNumber() {
    if (_order != null && _order!.id.length >= 6) {
      return _order!.id.substring(_order!.id.length - 6).toUpperCase();
    }
    return widget.orderNumber.isNotEmpty ? widget.orderNumber : '------';
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '--';
    return DateFormat('dd MMMM, yyyy', 'es_ES').format(date);
  }

  String _formatTime(DateTime? date) {
    if (date == null) return '--';
    final now = DateTime.now();
    final difference = now.difference(date);
    if (difference.inMinutes < 60) {
      return '${difference.inMinutes} min';
    }
    return DateFormat('h:mm a').format(date);
  }

  int _getStatusIndex(String? status) {
    switch (status) {
      case 'pending':
        return 0;
      case 'confirmed':
        return 1;
      case 'preparing':
        return 2;
      case 'ready':
        return 3;
      case 'delivered':
        return 4;
      case 'cancelled':
        return -1;
      default:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leadingWidth: 56,
          leading: Padding(
            padding: const EdgeInsets.only(left: 8.0),
            child: CustomBackButton(
              backgroundColor: Colors.white.withValues(alpha: 0.2),
            ),
          ),
          title: const Text(
            'Estatus de orden',
            style: TextStyle(
              color: Color(0xFF2B475C),
              fontSize: 18,
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        body: const Center(
          child: CircularProgressIndicator(
            color: Color(0xFF5E8A75),
          ),
        ),
      );
    }

    if (_error != null || _order == null) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leadingWidth: 56,
          leading: Padding(
            padding: const EdgeInsets.only(left: 8.0),
            child: CustomBackButton(
              backgroundColor: Colors.white.withValues(alpha: 0.2),
            ),
          ),
          title: const Text(
            'Estatus de orden',
            style: TextStyle(
              color: Color(0xFF2B475C),
              fontSize: 18,
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 64,
                color: Color(0xFFEF5350),
              ),
              const SizedBox(height: 16),
              Text(
                _error ?? 'Order not found',
                style: const TextStyle(
                  color: Color(0xFF2B475C),
                  fontSize: 16,
                  fontFamily: 'Poppins',
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    final statusIndex = _getStatusIndex(_order!.status);
    final isCancelled = _order!.status == 'cancelled';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leadingWidth: 56,
        leading: Padding(
          padding: const EdgeInsets.only(left: 8.0),
          child: CustomBackButton(
            backgroundColor: Colors.white.withValues(alpha: 0.2),
          ),
        ),
        title: const Text(
          'Estatus de orden',
          style: TextStyle(
            color: Color(0xFF2B475C),
            fontSize: 18,
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Column(
        children: [
          SizedBox(height: context.responsive.hp(2.5)),

          // Order number
          Text(
            'ORDEN: ${_getOrderNumber()}',
            style: TextStyle(
              color: const Color(0xFF2B475C),
              fontSize: context.responsive.sp(14),
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w400,
            ),
          ),

          SizedBox(height: context.responsive.hp(3)),

          // Status icon
          Container(
            width: context.responsive.wp(32),
            height: context.responsive.wp(32),
            decoration: BoxDecoration(
              color: isCancelled
                  ? const Color(0xFFFFEBEE)
                  : const Color(0xFFE8F5E9),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isCancelled
                  ? Icons.cancel_outlined
                  : statusIndex >= 4
                      ? Icons.check_circle_outline
                      : Icons.shopping_bag_outlined,
              size: context.responsive.wp(18),
              color: isCancelled
                  ? const Color(0xFFEF5350)
                  : const Color(0xFF5E8A75),
            ),
          ),

          SizedBox(height: context.responsive.hp(2)),

          // Current status text
          Text(
            isCancelled
                ? 'Orden cancelada'
                : statusIndex >= 4
                    ? '¡Orden entregada!'
                    : 'Tu orden está en proceso',
            style: TextStyle(
              color: const Color(0xFF2B475C),
              fontSize: context.responsive.sp(18),
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
            ),
          ),

          SizedBox(height: context.responsive.hp(4)),

          // Timeline
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: context.responsive.wp(10.7)),
                child: Column(
                  children: [
                    _buildTimelineItem(
                      context,
                      icon: 'assets/map/88.png',
                      title: 'Orden recibida',
                      time: _formatTime(_order!.createdAt),
                      date: _formatDate(_order!.createdAt),
                      isCompleted: statusIndex >= 0 && !isCancelled,
                      isFirst: true,
                    ),
                    _buildTimelineItem(
                      context,
                      icon: 'assets/map/89.png',
                      title: 'Orden confirmada',
                      time: _formatTime(_order!.confirmedAt ?? _order!.createdAt),
                      date: _formatDate(_order!.confirmedAt ?? _order!.createdAt),
                      isCompleted: statusIndex >= 1 && !isCancelled,
                    ),
                    _buildTimelineItem(
                      context,
                      icon: 'assets/map/89.png',
                      title: 'Preparando tu orden',
                      time: statusIndex >= 2 ? _formatTime(DateTime.now()) : '--',
                      date: statusIndex >= 2 ? _formatDate(DateTime.now()) : '--',
                      isCompleted: statusIndex >= 2 && !isCancelled,
                    ),
                    _buildTimelineItem(
                      context,
                      icon: 'assets/map/90.png',
                      title: _order!.orderType == 'delivery' ? 'En camino' : 'Listo para recoger',
                      time: statusIndex >= 3 ? _formatTime(DateTime.now()) : '--',
                      date: statusIndex >= 3 ? _formatDate(DateTime.now()) : '--',
                      isCompleted: statusIndex >= 3 && !isCancelled,
                    ),
                    _buildTimelineItem(
                      context,
                      icon: 'assets/map/91.png',
                      title: 'Entregado',
                      time: _formatTime(_order!.completedAt),
                      date: _formatDate(_order!.completedAt),
                      isCompleted: statusIndex >= 4 && !isCancelled,
                      isLast: true,
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Summary button
          Padding(
            padding: EdgeInsets.all(context.responsive.wp(5.3)),
            child: SizedBox(
              width: double.infinity,
              height: AppSizes.buttonHeight(context),
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => OrderSummaryPage(
                        orderId: widget.orderId,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5E8A75),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Resumen de la orden',
                  style: TextStyle(
                    fontSize: context.responsive.sp(16),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem(
    BuildContext context, {
    required String icon,
    required String title,
    required String time,
    required String date,
    required bool isCompleted,
    bool isFirst = false,
    bool isLast = false,
  }) {
    return SizedBox(
      height: context.responsive.hp(12.5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon and line
          Column(
            children: [
              // Top line
              if (!isFirst)
                Container(
                  width: 2,
                  height: 20,
                  color: isCompleted
                      ? const Color(0xFF5E8A75)
                      : const Color(0xFFE0E0E0),
                ),

              // Icon circle
              Container(
                width: context.responsive.wp(13.3),
                height: context.responsive.wp(13.3),
                decoration: BoxDecoration(
                  color: isCompleted
                      ? const Color(0xFF5E8A75)
                      : const Color(0xFFE8E8E8),
                  shape: BoxShape.circle,
                ),
                padding: EdgeInsets.all(context.responsive.wp(3.2)),
                child: Image.asset(
                  icon,
                  fit: BoxFit.contain,
                  color: isCompleted ? Colors.white : const Color(0xFF9E9E9E),
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(
                      isCompleted ? Icons.check : Icons.circle_outlined,
                      color: isCompleted ? Colors.white : const Color(0xFF9E9E9E),
                      size: context.responsive.wp(6.5),
                    );
                  },
                ),
              ),

              // Bottom line
              if (!isLast)
                Container(
                  width: 2,
                  height: 30,
                  color: isCompleted
                      ? const Color(0xFF5E8A75)
                      : const Color(0xFFE0E0E0),
                ),
            ],
          ),

          const SizedBox(width: 20),

          // Text content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: isCompleted
                          ? const Color(0xFF2B475C)
                          : const Color(0xFF9E9E9E),
                      fontSize: 16,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time,
                        size: 14,
                        color: isCompleted
                            ? const Color(0xFF2B475C)
                            : const Color(0xFF9E9E9E),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        time,
                        style: TextStyle(
                          color: isCompleted
                              ? const Color(0xFF2B475C)
                              : const Color(0xFF9E9E9E),
                          fontSize: 12,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '|',
                        style: TextStyle(
                          color: isCompleted
                              ? const Color(0xFF2B475C)
                              : const Color(0xFF9E9E9E),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          date,
                          style: TextStyle(
                            color: isCompleted
                                ? const Color(0xFF2B475C)
                                : const Color(0xFF9E9E9E),
                            fontSize: 12,
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w400,
                          ),
                          overflow: TextOverflow.ellipsis,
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
    );
  }
}
