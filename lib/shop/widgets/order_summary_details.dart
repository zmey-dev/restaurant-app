import 'package:flutter/material.dart';
import '../../utils/responsive_utils.dart';

class OrderSummaryDetails extends StatelessWidget {
  final String orderType;

  const OrderSummaryDetails({
    super.key,
    this.orderType = 'DELIVERY',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.all(AppSizes.spacingLarge(context) - context.responsive.wp(0.5)),
      padding: EdgeInsets.all(AppSizes.spacingLarge(context) - context.responsive.wp(0.5)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSizes.radiusLarge(context)),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRow(context, 'Nombre', 'William Paz', isTitle: true),
          SizedBox(height: AppSizes.spacingMedium(context)),
          _buildInfoRow(context, 'Orden', '467550', isTitle: true),
          SizedBox(height: AppSizes.spacingMedium(context)),
          _buildInfoRow(context, 'Tipo de orden', _getOrderTypeDisplay(), isTitle: true),
          SizedBox(height: AppSizes.spacingMedium(context)),

          // Conditionally show address, restaurant, or table info
          if (orderType == 'DELIVERY')
            _buildInfoRow(
              context,
              'Dirección de envío',
              'Casa (Calle Los Alme...)',
              isTitle: true,
            )
          else if (orderType == 'EN LA MESA') ...[
            _buildInfoRow(context, 'N° de mesa', 'Mesa 4', isTitle: true),
            SizedBox(height: AppSizes.spacingMedium(context)),
            _buildInfoRow(context, 'Fecha de orden', '26 Agosto, 2025 | 11:30 AM', isTitle: true),
            SizedBox(height: AppSizes.spacingMedium(context)),
            _buildInfoRow(context, 'Pedido en la mesa', '26 Agosto, 2025 | 11:45 AM', isTitle: true),
            SizedBox(height: AppSizes.spacingMedium(context)),
            _buildInfoRow(
              context,
              'Restaurante',
              'San Miguel Plaza Mónaco',
              isTitle: true,
            ),
          ] else if (orderType == 'PICKUP') ...[
            _buildInfoRow(
              context,
              'Retirar en',
              'San Miguel Plaza Mónaco',
              isTitle: true,
            ),
            SizedBox(height: AppSizes.spacingMedium(context)),
            _buildInfoRow(context, 'Fecha de orden', '26 Agosto, 2025 | 11:30 AM', isTitle: true),
            SizedBox(height: AppSizes.spacingMedium(context)),
            _buildInfoRow(context, 'Fecha de retiro', '26 Agosto, 2025 | 12:15 AM', isTitle: true),
          ],

          if (orderType == 'DELIVERY') ...[
            SizedBox(height: AppSizes.spacingMedium(context)),
            _buildInfoRow(context, 'Fecha', '26 Agosto, 2025 | 11:30 AM', isTitle: true),
          ],

          SizedBox(height: AppSizes.spacingLarge(context)),
          const Divider(color: Color(0xFFE0E0E0), thickness: 1),
          SizedBox(height: AppSizes.spacingMedium(context)),
          _buildPriceRow(context, 'Subtotal', '\$14.35'),
          SizedBox(height: context.responsive.wp(3.2)),

          // Only show delivery fee for delivery orders
          if (orderType == 'DELIVERY') ...[
            _buildPriceRow(context, 'Envío', '\$1.64'),
            SizedBox(height: AppSizes.spacingMedium(context)),
            const Divider(color: Color(0xFFE0E0E0), thickness: 1),
            SizedBox(height: AppSizes.spacingMedium(context)),
          ],

          _buildPriceRow(context, 'Total', '\$15.99', isTotal: true),
        ],
      ),
    );
  }

  String _getOrderTypeDisplay() {
    switch (orderType) {
      case 'EN LA MESA':
        return 'En la mesa';
      case 'PICKUP':
        return 'Recoger';
      case 'DELIVERY':
      default:
        return 'Domicilio';
    }
  }

  Widget _buildInfoRow(BuildContext context, String label, String value, {bool isTitle = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: const Color(0xFF2B475C),
            fontSize: context.responsive.sp(14),
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w400,
          ),
        ),
        Flexible(
          child: Text(
            value,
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

  Widget _buildPriceRow(BuildContext context, String label, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: const Color(0xFF2B475C),
            fontSize: isTotal ? context.responsive.sp(16) : context.responsive.sp(14),
            fontFamily: 'Poppins',
            fontWeight: isTotal ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: const Color(0xFF2B475C),
            fontSize: isTotal ? context.responsive.sp(16) : context.responsive.sp(14),
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
