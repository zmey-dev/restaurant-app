import 'package:flutter/material.dart';
import 'widgets/order_summary_details.dart';
import 'order_receipt_page.dart';
import '../widgets/custom_back_button.dart';
import '../utils/responsive_utils.dart';

class OrderSummaryPage extends StatelessWidget {
  final String orderType;
  final String? orderId;

  const OrderSummaryPage({
    super.key,
    this.orderType = 'DELIVERY',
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
          'Resumen de la orden',
          style: TextStyle(
            color: Color(0xFF2B475C),
            fontSize: 18,
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => OrderReceiptPage(orderType: orderType),
            ),
          );
        },
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: context.responsive.hp(3.7)),

              // QR Code
              Container(
                padding: EdgeInsets.all(context.responsive.wp(5.3)),
                child: Image.asset(
                  'assets/map/22.png',
                  width: context.responsive.wp(53.3),
                  height: context.responsive.wp(53.3),
                  fit: BoxFit.contain,
                ),
              ),

              SizedBox(height: context.responsive.hp(2.5)),

              // Order Summary Details Component
              OrderSummaryDetails(orderType: orderType),

              SizedBox(height: context.responsive.hp(2.5)),
            ],
          ),
        ),
      ),
    );
  }
}