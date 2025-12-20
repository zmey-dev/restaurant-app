import 'package:flutter/material.dart';
import 'widgets/order_receipt_details.dart';
import '../home/home_page.dart';
import '../widgets/custom_back_button.dart';
import '../utils/responsive_utils.dart';

class OrderReceiptPage extends StatelessWidget {
  final String orderType;

  const OrderReceiptPage({
    super.key,
    this.orderType = 'DELIVERY',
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
          'Orden',
          style: TextStyle(
            color: Color(0xFF2B475C),
            fontSize: 18,
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: GestureDetector(
        onTap: () {
          // Navigate to home page and remove all previous routes
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) => const HomePage(),
            ),
            (route) => false,
          );
        },
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: context.responsive.wp(5.3),
              vertical: context.responsive.hp(1.2),
            ),
            child: Container(
              constraints: BoxConstraints(
                maxWidth: context.responsive.wp(106.7),
                minHeight: context.responsive.hp(75),
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.all(context.responsive.wp(8)),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Logo
                      Image.asset(
                        'assets/map/33.png',
                        width: context.responsive.wp(21.3),
                        height: context.responsive.wp(21.3),
                        fit: BoxFit.contain,
                      ),

                      SizedBox(height: context.responsive.hp(1)),

                      // Receipt details component
                      OrderReceiptDetails(orderType: orderType),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
