import 'package:flutter/material.dart';
import 'order_status_page.dart';
import 'order_summary_page.dart';
import '../widgets/custom_back_button.dart';
import 'widgets/delivery_success_content.dart';
import 'widgets/pickup_success_content.dart';
import 'widgets/mesa_success_content.dart';
import '../utils/responsive_utils.dart';

class OrdenExitosaPage extends StatelessWidget {
  final String orderType;
  final String? orderId;

  const OrdenExitosaPage({
    super.key,
    required this.orderType,
    this.orderId,
  });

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
            backgroundColor: Colors.white.withOpacity(0.2),
          ),
        ),
        title: const Text(
          'Orden exitosa',
          style: TextStyle(
            color: Color(0xFF2B475C),
            fontSize: 18,
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(context.responsive.wp(5.3)),
        child: Column(
          children: [
            // Conditional content based on order type
            Expanded(
              child: SingleChildScrollView(
                child: _buildContentByOrderType(),
              ),
            ),

            // Button section
            _buildBottomButton(context),

            SizedBox(height: context.responsive.hp(2.5)),
          ],
        ),
      ),
    );
  }

  Widget _buildContentByOrderType() {
    switch (orderType) {
      case 'PICKUP':
        return const PickupSuccessContent();
      case 'EN LA MESA':
        return const MesaSuccessContent();
      case 'DELIVERY':
      default:
        return const DeliverySuccessContent();
    }
  }

  Widget _buildBottomButton(BuildContext context) {
    String buttonText;

    switch (orderType) {
      case 'PICKUP':
        buttonText = 'Ver QR para retirar orden';
        break;
      case 'EN LA MESA':
        buttonText = 'Ver mi orden';
        break;
      case 'DELIVERY':
      default:
        buttonText = 'Ver estatus de orden';
        break;
    }

    return SizedBox(
      width: double.infinity,
      height: AppSizes.buttonHeight(context),
      child: ElevatedButton(
        onPressed: () {
          // Navigate based on order type
          if (orderType == 'EN LA MESA' || orderType == 'PICKUP') {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => OrderSummaryPage(
                  orderType: orderType,
                  orderId: orderId,
                ),
              ),
            );
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => OrderStatusPage(orderId: orderId),
              ),
            );
          }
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
          buttonText,
          style: TextStyle(
            fontSize: context.responsive.sp(16),
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}