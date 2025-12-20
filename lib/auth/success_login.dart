import 'package:flutter/material.dart';
import '../utils/responsive_utils.dart';
import '../widgets/custom_back_button.dart';

class SuccessLoginPage extends StatelessWidget {
  const SuccessLoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // Prevent back button from popping
      onPopInvoked: (bool didPop) {
        if (!didPop) {
          // Navigate to login page (named route)
          Navigator.pushNamedAndRemoveUntil(
            context,
            '/login',
            (route) => false,
          );
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: context.responsive.hp(2.5)),
                // Back button
                CustomBackButton(
                  backgroundColor: Colors.white.withOpacity(0.2),
                  onPressed: () {
                    // Navigate to login page and clear stack
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      '/login',
                      (route) => false,
                    );
                  },
                ),
              const Spacer(flex: 2),
              // Success illustration
              Center(
                child: Image.asset(
                  'assets/Rectangle 288 (1).png',
                  width: 141,
                  height: 137,
                  fit: BoxFit.contain,
                ),
              ),
              SizedBox(height: context.responsive.hp(5)),
              // Title
              const Center(
                child: Text(
                  '¡Tu cuenta se ha\ncreado exitosamente!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF2B475C),
                    fontSize: 28,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
              ),
              SizedBox(height: context.responsive.hp(2.5)),
              // Subtitle
              const Center(
                child: Text(
                  'Ahora puedes empezar a ordenar tus platos\nfavoritos de Pico de Gallo cuando quieras.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF4E4D4D),
                    fontSize: 14,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w400,
                    height: 1.43,
                  ),
                ),
              ),
              const Spacer(flex: 3),
              // Order Now Button
              SizedBox(
                width: double.infinity,
                height: AppSizes.buttonHeight(context),
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushReplacementNamed(context, '/home');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF5E8A75),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Ordenar ahora',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.80,
                    ),
                  ),
                ),
              ),
              SizedBox(height: context.responsive.hp(5)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
