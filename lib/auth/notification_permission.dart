import 'package:flutter/material.dart';
import 'location_permission.dart';
import '../widgets/custom_back_button.dart';
import '../utils/responsive_utils.dart';

class NotificationPermissionPage extends StatelessWidget {
  const NotificationPermissionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: context.responsive.hp(2.5)),
              // Back button
              Align(
                alignment: Alignment.centerLeft,
                child: CustomBackButton(
                  backgroundColor: Colors.white.withOpacity(0.2),
                ),
              ),
              const Spacer(flex: 2),
              // Bell icon
              Center(
                child: Image.asset(
                  'assets/Rectangle 290.png',
                  width: 141,
                  height: 137,
                  fit: BoxFit.contain,
                ),
              ),
              SizedBox(height: context.responsive.hp(5)),
              // Title
              const Center(
                child: Text(
                  'Notificaciones',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF2B475C),
                    fontSize: 28,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              SizedBox(height: context.responsive.hp(2.5)),
              // Subtitle
              const Center(
                child: Text(
                  'Permite notificaciones y recibe actualizaciones\nde tus pedidos en tiempo real.',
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
              // Allow Button
              SizedBox(
                width: double.infinity,
                height: AppSizes.buttonHeight(context),
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LocationPermissionPage(),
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
                    'Permitir',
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
              SizedBox(height: context.responsive.hp(2)),
              // Don't Allow Button
              SizedBox(
                width: double.infinity,
                height: AppSizes.buttonHeight(context),
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LocationPermissionPage(),
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(
                      color: Color(0xFF5E8A75),
                      width: 1.5,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    backgroundColor: Colors.white,
                  ),
                  child: const Text(
                    'No permitir',
                    style: TextStyle(
                      color: Color(0xFF5E8A75),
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
    );
  }
}
