import 'package:flutter/material.dart';
import 'privacy_policy_page.dart';
import 'terms_conditions_page.dart';
import '../utils/responsive_utils.dart';
import '../widgets/custom_back_button.dart';

class LegalInfoPage extends StatelessWidget {
  const LegalInfoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header with back button and title
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: context.responsive.wp(5.3),
                vertical: context.responsive.hp(2),
              ),
              child: Row(
                children: [
                  CustomBackButton(
                    backgroundColor: Colors.white.withOpacity(0.2),
                  ),
                  SizedBox(width: context.responsive.wp(4.3)),
                  Text(
                    'Información legal',
                    style: TextStyle(
                      color: const Color(0xFF2B475C),
                      fontSize: context.responsive.sp(20),
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            // Menu items
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(
                  horizontal: context.responsive.wp(5.3),
                  vertical: context.responsive.hp(1.3),
                ),
                children: [
                  _buildMenuItem(
                    context: context,
                    icon: Icons.info_outline,
                    title: 'Términos y condiciones',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const TermsConditionsPage(),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1, color: Color(0xFFE5E5E5)),
                  _buildMenuItem(
                    context: context,
                    icon: Icons.lock_outline,
                    title: 'Políticas de privacidad',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PrivacyPolicyPage(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: context.responsive.hp(2)),
        child: Row(
          children: [
            Icon(
              icon,
              color: const Color(0xFF6B6B6B),
              size: context.responsive.wp(6.4),
            ),
            SizedBox(width: context.responsive.wp(4.3)),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: const Color(0xFF2B475C),
                  fontSize: context.responsive.sp(16),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: const Color(0xFF6B6B6B),
              size: context.responsive.wp(5),
            ),
          ],
        ),
      ),
    );
  }
}
