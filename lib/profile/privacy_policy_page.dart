import 'package:flutter/material.dart';
import '../utils/responsive_utils.dart';
import '../widgets/custom_back_button.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE5E5E5),
      body: SafeArea(
        child: Column(
          children: [
            // Header with back button and title
            Container(
              color: Colors.white,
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
                    'Política de privacidad',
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
            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(context.responsive.wp(5.3)),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(context.responsive.wp(4.3)),
                  ),
                  padding: EdgeInsets.all(context.responsive.wp(6.4)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title and date
                      Text(
                        'Última actualización',
                        style: TextStyle(
                          color: const Color(0xFF2B475C),
                          fontSize: context.responsive.sp(16),
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: context.responsive.hp(0.5)),
                      Text(
                        '28 Agosto, 2025',
                        style: TextStyle(
                          color: const Color(0xFF6B6B6B),
                          fontSize: context.responsive.sp(14),
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      SizedBox(height: context.responsive.hp(3)),
                      // Logo
                      Image.asset(
                        'assets/logo.png',
                        width: context.responsive.wp(21.3),
                        height: context.responsive.wp(21.3),
                        fit: BoxFit.contain,
                      ),
                      SizedBox(height: context.responsive.hp(3)),
                      // Content text
                      RichText(
                        text: TextSpan(
                          style: TextStyle(
                            color: const Color(0xFF2B475C),
                            fontSize: context.responsive.sp(14),
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w400,
                            height: 1.5,
                          ),
                          children: const [
                            TextSpan(
                              text: 'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s, when an unknown printer took a galley of type and scrambled it to make a type specimen book. It has survived not only five centuries, ',
                            ),
                            TextSpan(
                              text: 'but also the leap into electronic',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            TextSpan(
                              text: ' typesetting, remaining essentially unchanged. It was popularised in the 1960s with the release of Letraset sheets containing Lorem Ipsum passages, and more recently with desktop publishing software like Aldus PageMaker including versions of Lorem Ipsum.',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
