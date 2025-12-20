import 'package:flutter/material.dart';
import '../utils/responsive_utils.dart';

import '../widgets/custom_back_button.dart';
class NoInternetPage extends StatelessWidget {
  const NoInternetPage({super.key});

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
      ),
      body: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: context.responsive.wp(10.7)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // WiFi off icon
              Image.asset(
                'assets/map/86.png',
                width: AppSizes.imageLarge(context),
                height: AppSizes.imageLarge(context),
              ),
              SizedBox(height: context.responsive.hp(5)),

              // Error title
              Text(
                'Oops!, no hay\nconexión a internet',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: const Color(0xFF2B475C),
                  fontSize: context.responsive.sp(24),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
              ),
              SizedBox(height: AppSizes.spacingMedium(context)),

              // Error message
              Text(
                'Comprueba tu conexión y vuelve a intentarlo.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: const Color(0xFF757575),
                  fontSize: context.responsive.sp(14),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w400,
                  height: 1.5,
                ),
              ),
              SizedBox(height: context.responsive.hp(5)),

              // Retry button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    // Retry logic - for now just go back
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF5E8A75),
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: AppSizes.spacingMedium(context)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Inténtalo de nuevo',
                    style: TextStyle(
                      fontSize: context.responsive.sp(16),
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}