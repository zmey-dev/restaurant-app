import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../widgets/custom_back_button.dart';
import 'bag_detail_component.dart';
import '../utils/responsive_utils.dart';
import '../services/cart_service.dart';

class BagPage extends StatefulWidget {
  final bool showDetailedView;

  const BagPage({super.key, this.showDetailedView = false});

  @override
  State<BagPage> createState() => _BagPageState();
}

class _BagPageState extends State<BagPage> {
  final CartService _cartService = CartService();
  final String _userId = FirebaseAuth.instance.currentUser?.uid ?? 'anonymous';
  final double _deliveryFee = 2.93;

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
          'Mi bolsa',
          style: TextStyle(
            color: Color(0xFF2B475C),
            fontSize: 18,
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: widget.showDetailedView
          ? StreamBuilder<double>(
              stream: _cartService.getCartTotal(_userId),
              builder: (context, snapshot) {
                final cartTotal = snapshot.data ?? 0.0;
                final grandTotal = cartTotal + _deliveryFee;

                return Stack(
                  children: [
                    const BagDetailComponent(),
                    // Bottom payment button
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        color: Colors.white,
                        padding: EdgeInsets.fromLTRB(
                          context.responsive.wp(5.3),
                          context.responsive.hp(2),
                          context.responsive.wp(5.3),
                          context.responsive.hp(5),
                        ),
                        child: SizedBox(
                          width: double.infinity,
                          height: AppSizes.buttonHeight(context),
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.pushNamed(context, '/checkout');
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
                              'Pagar \$${grandTotal.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: context.responsive.sp(16),
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            )
          : Column(
              children: [
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Bag icon
                        Image.asset(
                          'assets/shop/10.png',
                          width: context.responsive.wp(32),
                          height: context.responsive.wp(32),
                          fit: BoxFit.contain,
                        ),
                        SizedBox(height: context.responsive.hp(4)),
                        // Empty state text
                        Text(
                          'No tienes nada en',
                          style: TextStyle(
                            color: const Color(0xFF2B475C),
                            fontSize: context.responsive.sp(18),
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          'tu bolsa',
                          style: TextStyle(
                            color: const Color(0xFF2B475C),
                            fontSize: context.responsive.sp(18),
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: context.responsive.hp(1)),
                        Text(
                          '¿Qué tal empezar con tu burrito favorito?',
                          style: TextStyle(
                            color: const Color(0xFF4E4D4D).withOpacity(0.7),
                            fontSize: context.responsive.sp(13),
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Order now button
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    context.responsive.wp(5.3),
                    0,
                    context.responsive.wp(5.3),
                    context.responsive.hp(5),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: AppSizes.buttonHeight(context),
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pushReplacementNamed(context, '/home');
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
                        'Ordenar ahora',
                        style: TextStyle(
                          fontSize: context.responsive.sp(16),
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}