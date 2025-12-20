import 'package:flutter/material.dart';
import '../../utils/responsive_utils.dart';

class MenuItemWidget extends StatelessWidget {
  final String imagePath;
  final String title;
  final bool isFeatured;
  final VoidCallback? onTap;
  final double? additionalOffsetY;

  const MenuItemWidget({
    super.key,
    required this.imagePath,
    required this.title,
    this.isFeatured = false,
    this.onTap,
    this.additionalOffsetY,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Transform.translate(
        offset: Offset(0, -5 + (additionalOffsetY ?? 0)),
        child: Builder(
          builder: (context) => Padding(
            padding: EdgeInsets.symmetric(vertical: AppSizes.spacingSmall(context)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Image - 100x80 responsive
                Container(
                  width: context.responsive.wp(26.7), // ~100px
                  height: context.responsive.wp(21.3), // ~80px
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppSizes.radiusMedium(context)),
                    image: DecorationImage(
                      image: AssetImage(imagePath),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                SizedBox(width: AppSizes.spacingMedium(context)),
                // Title and badge - centered with fixed width for alignment
                SizedBox(
                  width: context.responsive.wp(40),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isFeatured)
                        Tooltip(
                          message: 'Este es nuestro producto destacado',
                          decoration: BoxDecoration(
                            color: const Color(0xFF2B475C),
                            borderRadius: BorderRadius.circular(AppSizes.radiusSmall(context)),
                          ),
                          textStyle: TextStyle(
                            color: Colors.white,
                            fontSize: context.responsive.sp(12),
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w400,
                          ),
                          padding: EdgeInsets.symmetric(
                            horizontal: context.responsive.wp(3.2),
                            vertical: AppSizes.spacingSmall(context),
                          ),
                          child: Container(
                            margin: EdgeInsets.only(bottom: context.responsive.wp(1.6)),
                            padding: EdgeInsets.symmetric(
                              horizontal: context.responsive.wp(2.7),
                              vertical: AppSizes.spacingXSmall(context),
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2B475C),
                              borderRadius: BorderRadius.circular(AppSizes.radiusMedium(context)),
                            ),
                            child: Text(
                              'PRODUCTO ESTRELLA',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: context.responsive.sp(8),
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ),
                      Text(
                        title,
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
