import 'package:flutter/material.dart';
import '../utils/responsive_utils.dart';
import '../home/home_page.dart';

/// Payment Failed Page
/// Shown when a payment is declined or cancelled
class PaymentFailedPage extends StatelessWidget {
  final String orderId;
  final String orderType;
  final String? errorMessage;

  const PaymentFailedPage({
    super.key,
    required this.orderId,
    required this.orderType,
    this.errorMessage,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(context.responsive.wp(5.3)),
          child: Column(
            children: [
              const Spacer(),

              // Error icon
              Container(
                width: context.responsive.wp(30),
                height: context.responsive.wp(30),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.close_rounded,
                  size: context.responsive.wp(15),
                  color: Colors.red,
                ),
              ),

              SizedBox(height: context.responsive.hp(4)),

              // Title
              Text(
                'Transacción fallida',
                style: TextStyle(
                  color: const Color(0xFF2B475C),
                  fontSize: context.responsive.sp(22),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700,
                ),
              ),

              SizedBox(height: context.responsive.hp(2)),

              // Error message
              Padding(
                padding: EdgeInsets.symmetric(horizontal: context.responsive.wp(8)),
                child: Text(
                  errorMessage ?? 'Tu pago no pudo ser procesado. Por favor, intenta nuevamente o utiliza otro método de pago.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: const Color(0xFF9E9E9E),
                    fontSize: context.responsive.sp(14),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),

              SizedBox(height: context.responsive.hp(3)),

              // Order info
              Container(
                padding: EdgeInsets.all(context.responsive.wp(4)),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    _buildInfoRow(context, 'Order ID', orderId.length > 8 ? orderId.substring(0, 8) : orderId),
                    SizedBox(height: context.responsive.hp(1)),
                    _buildInfoRow(context, 'Tipo de orden', orderType),
                    SizedBox(height: context.responsive.hp(1)),
                    _buildInfoRow(context, 'Estado', 'Pago fallido'),
                  ],
                ),
              ),

              const Spacer(),

              // Try again button
              SizedBox(
                width: double.infinity,
                height: AppSizes.buttonHeight(context),
                child: ElevatedButton(
                  onPressed: () {
                    // Go back to checkout
                    Navigator.of(context).popUntil((route) => route.isFirst);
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
                    'Intentar de nuevo',
                    style: TextStyle(
                      fontSize: context.responsive.sp(16),
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              SizedBox(height: context.responsive.hp(2)),

              // Go to home button
              SizedBox(
                width: double.infinity,
                height: AppSizes.buttonHeight(context),
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (context) => const HomePage()),
                      (route) => false,
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF2B475C),
                    side: const BorderSide(color: Color(0xFFE0E0E0)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: Text(
                    'Volver al inicio',
                    style: TextStyle(
                      fontSize: context.responsive.sp(14),
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              SizedBox(height: context.responsive.hp(3)),

              // Help text
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.help_outline, size: 14, color: Color(0xFF9E9E9E)),
                  const SizedBox(width: 4),
                  Text(
                    'Necesitas ayuda? Contacta soporte',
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
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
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
