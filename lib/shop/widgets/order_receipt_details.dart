import 'package:flutter/material.dart';
import '../../utils/responsive_utils.dart';

class OrderReceiptDetails extends StatelessWidget {
  final String orderType;

  const OrderReceiptDetails({
    super.key,
    this.orderType = 'DELIVERY',
  });

  @override
  Widget build(BuildContext context) {
    // Calculate total based on order type
    final bool hasDeliveryFee = orderType == 'DELIVERY';
    final String total = hasDeliveryFee ? '\$15.99' : '\$14.35';

    return Column(
      children: [
        // Date and time
        Text(
          '26 Agosto, 25 | 11:30 AM',
          style: TextStyle(
            color: const Color(0xFF2B475C),
            fontSize: context.responsive.sp(12),
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w400,
          ),
        ),

        SizedBox(height: AppSizes.spacingLarge(context)),

        // Total section
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Total',
              style: TextStyle(
                color: const Color(0xFF2B475C),
                fontSize: context.responsive.sp(18),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              total,
              style: TextStyle(
                color: const Color(0xFF2B475C),
                fontSize: context.responsive.sp(18),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),

        SizedBox(height: AppSizes.spacingLarge(context) - context.responsive.wp(0.5)),

        // Order items
        _buildOrderItem(context, 'Burrito Grilled Chicken', 'x1', '\$8.89'),
        SizedBox(height: context.responsive.wp(3.2)),
        _buildOrderItem(context, 'Coca Cola', 'x1', '\$1.29'),
        SizedBox(height: context.responsive.wp(3.2)),
        _buildOrderItem(context, 'Chips n queso', 'x1', '\$2.99'),
        SizedBox(height: context.responsive.wp(3.2)),
        _buildOrderItem(context, 'Guac', 'x2', '\$3.58'),

        SizedBox(height: AppSizes.spacingLarge(context)),

        // Points section
        Container(
          padding: EdgeInsets.symmetric(vertical: context.responsive.wp(3.2)),
          decoration: const BoxDecoration(
            border: Border(
              top: BorderSide(color: Color(0xFFE0E0E0), width: 1),
              bottom: BorderSide(color: Color(0xFFE0E0E0), width: 1),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Gallos acumulados',
                style: TextStyle(
                  color: const Color(0xFF2B475C),
                  fontSize: context.responsive.sp(14),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w400,
                ),
              ),
              Text(
                '100',
                style: TextStyle(
                  color: const Color(0xFF2B475C),
                  fontSize: context.responsive.sp(14),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: AppSizes.spacingLarge(context)),

        // Thank you message
        Text(
          '¡Gracias!',
          style: TextStyle(
            color: const Color(0xFF2B475C),
            fontSize: context.responsive.sp(36),
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w700,
          ),
        ),

        SizedBox(height: AppSizes.spacingLarge(context) - context.responsive.wp(0.5)),
      ],
    );
  }

  Widget _buildOrderItem(BuildContext context, String name, String quantity, String price) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            name,
            style: TextStyle(
              color: const Color(0xFF2B475C),
              fontSize: context.responsive.sp(14),
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
        SizedBox(width: AppSizes.spacingSmall(context)),
        Text(
          quantity,
          style: TextStyle(
            color: const Color(0xFF2B475C),
            fontSize: context.responsive.sp(14),
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w400,
          ),
        ),
        SizedBox(width: AppSizes.spacingMedium(context)),
        SizedBox(
          width: context.responsive.wp(16),
          child: Text(
            price,
            textAlign: TextAlign.right,
            style: TextStyle(
              color: const Color(0xFF2B475C),
              fontSize: context.responsive.sp(14),
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
