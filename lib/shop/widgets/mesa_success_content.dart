import 'package:flutter/material.dart';
import '../../utils/responsive_utils.dart';

class MesaSuccessContent extends StatelessWidget {
  const MesaSuccessContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: context.responsive.hp(2.5)),

        // Success message
        Text(
          '¡Gracias William!',
          style: TextStyle(
            color: const Color(0xFF2B475C),
            fontSize: context.responsive.sp(20),
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w700,
          ),
        ),

        SizedBox(height: context.responsive.hp(5)),

        // Success icon - green checkmark
        Container(
          width: context.responsive.wp(26.7),
          height: context.responsive.wp(26.7),
          decoration: const BoxDecoration(
            color: Color(0xFF7DCE9F),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.check,
            color: Colors.white,
            size: context.responsive.wp(16),
          ),
        ),

        SizedBox(height: context.responsive.hp(6.25)),

        // Table delivery message
        Text(
          'Tu comida llegará a tu mesa en:',
          style: TextStyle(
            color: const Color(0xFF2B475C),
            fontSize: context.responsive.sp(15),
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w400,
          ),
        ),

        SizedBox(height: AppSizes.spacingSmall(context)),

        // Time icon and duration
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.access_time,
              color: const Color(0xFF2B475C),
              size: context.responsive.wp(4.8),
            ),
            SizedBox(width: context.responsive.wp(1.6)),
            Text(
              '15 min',
              style: TextStyle(
                color: const Color(0xFF2B475C),
                fontSize: context.responsive.sp(15),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),

        SizedBox(height: context.responsive.hp(5)),

        // Table number message
        Padding(
          padding: EdgeInsets.symmetric(horizontal: context.responsive.wp(10.7)),
          child: Column(
            children: [
              Text(
                'Por favor permanece en la mesa 4.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: const Color(0xFF2B475C),
                  fontSize: context.responsive.sp(14),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w400,
                ),
              ),
              SizedBox(height: AppSizes.spacingSmall(context)),
              Text(
                'Nuestro equipo llevará tu pedido hasta ti.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: const Color(0xFF2B475C),
                  fontSize: context.responsive.sp(14),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w400,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
