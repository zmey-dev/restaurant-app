import 'package:flutter/material.dart';
import '../../utils/responsive_utils.dart';

class PickupSuccessContent extends StatelessWidget {
  const PickupSuccessContent({super.key});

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

        // Pickup ready time title
        Text(
          'Listo para recoger en:',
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
              '45 min',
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

        SizedBox(height: context.responsive.hp(3.75)),

        // Pickup location section
        Text(
          'Retira tu pedido en:',
          style: TextStyle(
            color: const Color(0xFF2B475C),
            fontSize: context.responsive.sp(16),
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
          ),
        ),

        SizedBox(height: AppSizes.spacingMedium(context)),

        // Location card
        Container(
          margin: EdgeInsets.symmetric(horizontal: AppSizes.spacingLarge(context) - context.responsive.wp(0.5)),
          padding: EdgeInsets.all(AppSizes.spacingMedium(context)),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppSizes.radiusMedium(context)),
            border: Border.all(color: const Color(0xFFE0E0E0)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Location icon
              Container(
                width: context.responsive.wp(10.7),
                height: context.responsive.wp(10.7),
                decoration: BoxDecoration(
                  color: const Color(0xFF5E8A75).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppSizes.radiusSmall(context)),
                ),
                child: Icon(
                  Icons.location_on,
                  color: const Color(0xFF5E8A75),
                  size: AppSizes.iconLarge(context),
                ),
              ),
              SizedBox(width: context.responsive.wp(3.2)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'San Miguel Plaza Mónaco',
                      style: TextStyle(
                        color: const Color(0xFF2B475C),
                        fontSize: context.responsive.sp(14),
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: AppSizes.spacingXSmall(context)),
                    Text(
                      'Centro Comercial Plaza Mónaco.\nLocal 88, San Miguel El Salvador',
                      style: TextStyle(
                        color: const Color(0xFF9E9E9E),
                        fontSize: context.responsive.sp(12),
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w400,
                        height: 1.4,
                      ),
                    ),
                    SizedBox(height: AppSizes.spacingSmall(context)),
                    Row(
                      children: [
                        Icon(
                          Icons.navigation,
                          color: const Color(0xFF5E8A75),
                          size: AppSizes.spacingMedium(context),
                        ),
                        SizedBox(width: AppSizes.spacingXSmall(context)),
                        Text(
                          'Obtener dirección',
                          style: TextStyle(
                            color: const Color(0xFF5E8A75),
                            fontSize: context.responsive.sp(12),
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: AppSizes.spacingSmall(context)),
                    Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          color: const Color(0xFF2B475C),
                          size: AppSizes.spacingMedium(context),
                        ),
                        SizedBox(width: AppSizes.spacingXSmall(context)),
                        Text(
                          'Horarios de atención de sucursal:\nMartes a Sábados 12 pm - 8pm',
                          style: TextStyle(
                            color: const Color(0xFF2B475C),
                            fontSize: context.responsive.sp(11),
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w400,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
