import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'orden_exitosa_page.dart';
import 'payment_failed_page.dart';
import '../widgets/custom_back_button.dart';
import '../utils/responsive_utils.dart';
import '../services/order_service.dart';
import '../services/cart_service.dart';
import '../services/loyalty_service.dart';

/// Payment Processing Page
/// Handles 3DS verification by opening the Wompi URL
/// and monitoring for payment completion
class PaymentProcessingPage extends StatefulWidget {
  final String threeDsUrl;
  final String orderId;
  final String transactionId;
  final String orderType;
  final double totalAmount;

  const PaymentProcessingPage({
    super.key,
    required this.threeDsUrl,
    required this.orderId,
    required this.transactionId,
    required this.orderType,
    required this.totalAmount,
  });

  @override
  State<PaymentProcessingPage> createState() => _PaymentProcessingPageState();
}

class _PaymentProcessingPageState extends State<PaymentProcessingPage> {
  final OrderService _orderService = OrderService();
  final CartService _cartService = CartService();
  final LoyaltyService _loyaltyService = LoyaltyService();
  bool _isChecking = false;
  bool _paymentLaunched = false;
  String _statusMessage = 'Preparando pago seguro...';

  @override
  void initState() {
    super.initState();
    _launchPayment();
  }

  Future<void> _launchPayment() async {
    setState(() {
      _statusMessage = 'Abriendo pasarela de pago...';
    });

    try {
      final uri = Uri.parse(widget.threeDsUrl);

      if (await canLaunchUrl(uri)) {
        await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );
        setState(() {
          _paymentLaunched = true;
          _statusMessage = 'Complete el pago en la ventana abierta.\nPresione "Verificar pago" cuando termine.';
        });
      } else {
        setState(() {
          _statusMessage = 'No se pudo abrir la pasarela de pago.\nPor favor, intente de nuevo.';
        });
      }
    } catch (e) {
      debugPrint('Error launching payment URL: $e');
      setState(() {
        _statusMessage = 'Error al abrir el pago: $e';
      });
    }
  }

  Future<void> _checkPaymentStatus() async {
    setState(() {
      _isChecking = true;
      _statusMessage = 'Verificando estado del pago...';
    });

    try {
      // Get the order to check payment status
      final order = await _orderService.getOrderById(widget.orderId);

      if (order != null) {
        if (order.paymentStatus == 'approved') {
          // Payment successful - check for reward items and deduct points
          for (final item in order.items) {
            if (item.isReward && item.rewardPointsRequired > 0) {
              await _loyaltyService.deductPointsForRewardItems(
                orderId: widget.orderId,
                rewardName: item.menuItemName,
                pointsRequired: item.rewardPointsRequired,
              );
            }
          }

          // Add loyalty points for the order (excluding reward items)
          final nonRewardTotal = order.items
              .where((item) => !item.isReward)
              .fold(0.0, (sum, item) => sum + item.totalPrice);

          if (nonRewardTotal > 0) {
            await _loyaltyService.addPointsFromOrder(
              orderId: widget.orderId,
              orderTotal: nonRewardTotal,
            );
          }

          await _cartService.clearCart(order.userId);

          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => OrdenExitosaPage(
                  orderType: widget.orderType,
                  orderId: widget.orderId,
                ),
              ),
            );
          }
        } else if (order.paymentStatus == 'declined' || order.paymentStatus == 'cancelled') {
          // Payment failed
          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => PaymentFailedPage(
                  orderId: widget.orderId,
                  orderType: widget.orderType,
                  errorMessage: 'El pago fue rechazado o cancelado.',
                ),
              ),
            );
          }
        } else {
          // Still processing or pending
          setState(() {
            _isChecking = false;
            _statusMessage = 'El pago aun esta en proceso.\nPor favor espere o verifique nuevamente.';
          });
        }
      } else {
        setState(() {
          _isChecking = false;
          _statusMessage = 'No se pudo verificar el estado del pago.';
        });
      }
    } catch (e) {
      debugPrint('Error checking payment status: $e');
      setState(() {
        _isChecking = false;
        _statusMessage = 'Error al verificar el pago: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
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
            onPressed: () {
              // Show confirmation dialog before leaving
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Cancelar pago?'),
                  content: const Text('Si sales ahora, el pago no sera completado.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Continuar pago'),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.pop(context);
                      },
                      child: const Text('Salir', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        title: const Text(
          'Procesando pago',
          style: TextStyle(
            color: Color(0xFF2B475C),
            fontSize: 18,
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: EdgeInsets.all(context.responsive.wp(5.3)),
        child: Column(
          children: [
            const Spacer(),

            // Payment processing animation
            Container(
              width: context.responsive.wp(30),
              height: context.responsive.wp(30),
              decoration: BoxDecoration(
                color: const Color(0xFF5E8A75).withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: _isChecking
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF5E8A75),
                        strokeWidth: 3,
                      ),
                    )
                  : Icon(
                      _paymentLaunched ? Icons.open_in_new : Icons.payment,
                      size: context.responsive.wp(15),
                      color: const Color(0xFF5E8A75),
                    ),
            ),

            SizedBox(height: context.responsive.hp(4)),

            // Status message
            Text(
              _statusMessage,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: const Color(0xFF2B475C),
                fontSize: context.responsive.sp(16),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w500,
              ),
            ),

            SizedBox(height: context.responsive.hp(2)),

            // Order info
            Container(
              padding: EdgeInsets.all(context.responsive.wp(4)),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  _buildInfoRow('Order ID', widget.orderId.substring(0, 8)),
                  SizedBox(height: context.responsive.hp(1)),
                  _buildInfoRow('Total', '\$${widget.totalAmount.toStringAsFixed(2)}'),
                  SizedBox(height: context.responsive.hp(1)),
                  _buildInfoRow('Tipo', widget.orderType),
                ],
              ),
            ),

            const Spacer(),

            // Action buttons
            if (_paymentLaunched) ...[
              // Verify payment button
              SizedBox(
                width: double.infinity,
                height: AppSizes.buttonHeight(context),
                child: ElevatedButton(
                  onPressed: _isChecking ? null : _checkPaymentStatus,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF5E8A75),
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: const Color(0xFFE0E0E0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 0,
                  ),
                  child: _isChecking
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          'Verificar pago',
                          style: TextStyle(
                            fontSize: context.responsive.sp(16),
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),

              SizedBox(height: context.responsive.hp(2)),

              // Re-open payment button
              SizedBox(
                width: double.infinity,
                height: AppSizes.buttonHeight(context),
                child: OutlinedButton(
                  onPressed: _launchPayment,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF5E8A75),
                    side: const BorderSide(color: Color(0xFF5E8A75)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: Text(
                    'Abrir pago nuevamente',
                    style: TextStyle(
                      fontSize: context.responsive.sp(14),
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],

            SizedBox(height: context.responsive.hp(3)),

            // Secure payment info
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.lock_outline, size: 14, color: Color(0xFF9E9E9E)),
                const SizedBox(width: 4),
                Text(
                  'Pago seguro procesado por Wompi',
                  style: TextStyle(
                    color: const Color(0xFF9E9E9E),
                    fontSize: context.responsive.sp(11),
                    fontFamily: 'Poppins',
                  ),
                ),
              ],
            ),

            SizedBox(height: context.responsive.hp(2)),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF9E9E9E),
            fontSize: 13,
            fontFamily: 'Poppins',
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFF2B475C),
            fontSize: 13,
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
