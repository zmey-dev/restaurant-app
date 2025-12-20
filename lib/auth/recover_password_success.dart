import 'package:flutter/material.dart';
import '../widgets/custom_back_button.dart';
import 'notification_permission.dart';
import '../utils/responsive_utils.dart';

class RecoverPassword3Page extends StatelessWidget {
  const RecoverPassword3Page({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
              ),
              const Spacer(flex: 2),
              // Success illustration
              Center(
                child: Image.asset(
                  'assets/Rectangle 288.png',
                  width: 167,
                  height: 168,
                  fit: BoxFit.contain,
                ),
              ),
              SizedBox(height: context.responsive.hp(4.5)),
              // Title
              const Center(
                child: Text(
                  'Contraseña actualizada\ncorrectamente.',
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
              SizedBox(height: context.responsive.hp(2.3)),
              // Subtitle
              const Center(
                child: Text(
                  'Ya puedes acceder nuevamente a tu cuenta\ny continuar disfrutando de Pico de Gallo.',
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
              // Access Button
              SizedBox(
                width: double.infinity,
                height: AppSizes.buttonHeight(context),
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const NotificationPermissionPage(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF5E8A75),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Acceder',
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
              SizedBox(height: context.responsive.hp(4.5)),
            ],
          ),
        ),
      ),
    );
  }
}
