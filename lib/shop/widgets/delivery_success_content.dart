import 'package:flutter/material.dart';
import '../../utils/responsive_utils.dart';

class DeliverySuccessContent extends StatelessWidget {
  const DeliverySuccessContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: context.responsive.hp(5)),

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

        // Success icon
        Image.asset(
          'assets/map/6.png',
          width: AppSizes.imageLarge(context),
          height: AppSizes.imageLarge(context),
          fit: BoxFit.contain,
        ),

        SizedBox(height: context.responsive.hp(6.25)),

        // Estimated delivery time title
        Text(
          'Tiempo estimado de entrega',
          style: TextStyle(
            color: const Color(0xFF2B475C),
            fontSize: context.responsive.sp(16),
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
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
              size: AppSizes.iconMedium(context),
            ),
            SizedBox(width: AppSizes.spacingSmall(context)),
            Text(
              '30 min',
              style: TextStyle(
                color: const Color(0xFF2B475C),
                fontSize: context.responsive.sp(16),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),

        SizedBox(height: context.responsive.hp(3.75)),

        // Preparation message
        Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSizes.spacingLarge(context) - context.responsive.wp(0.5)),
          child: Text(
            'Estamos preparando tu orden con todo el sabor de Pico de Gallo.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: const Color(0xFF2B475C),
              fontSize: context.responsive.sp(14),
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w400,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}
