import 'package:flutter/material.dart';
import '../../utils/responsive_utils.dart';

class SucursalSelectorWidget extends StatefulWidget {
  final Function(bool) onExpandChanged;

  const SucursalSelectorWidget({
    super.key,
    required this.onExpandChanged,
  });

  @override
  State<SucursalSelectorWidget> createState() => SucursalSelectorWidgetState();
}

class SucursalSelectorWidgetState extends State<SucursalSelectorWidget> {
  final GlobalKey sucursalKey = GlobalKey();

  // Selected sucursal
  String _selectedSucursalTitle = 'San Miguel Centro';

  void selectSucursal(String title) {
    setState(() {
      _selectedSucursalTitle = title;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sucursal',
          style: TextStyle(
            color: const Color(0xFF2B475C),
            fontSize: context.responsive.sp(14),
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: context.responsive.wp(3.2)),

        // San Miguel Centro
        GestureDetector(
          onTap: () => selectSucursal('San Miguel Centro'),
          child: Container(
            key: sucursalKey,
            decoration: BoxDecoration(
              color: _selectedSucursalTitle == 'San Miguel Centro'
                  ? const Color(0xFF5E8A75)
                  : Colors.white,
              borderRadius: BorderRadius.circular(AppSizes.radiusMedium(context)),
              border: Border.all(
                color: _selectedSucursalTitle == 'San Miguel Centro'
                    ? const Color(0xFF5E8A75)
                    : const Color(0xFFE0E0E0),
              ),
            ),
            padding: EdgeInsets.all(AppSizes.spacingMedium(context)),
            child: Row(
              children: [
                Image.asset(
                  'assets/map/12.png',
                  width: context.responsive.wp(10.7),
                  height: context.responsive.wp(10.7),
                ),
                SizedBox(width: context.responsive.wp(3.2)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'San Miguel Centro',
                            style: TextStyle(
                              color: _selectedSucursalTitle == 'San Miguel Centro'
                                  ? Colors.white
                                  : const Color(0xFF2B475C),
                              fontSize: context.responsive.sp(14),
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(width: AppSizes.spacingSmall(context)),
                          Image.asset(
                            'assets/map/14.png',
                            width: context.responsive.wp(3.2),
                            height: context.responsive.wp(3.2),
                            color: _selectedSucursalTitle == 'San Miguel Centro'
                                ? Colors.white
                                : null,
                          ),
                          SizedBox(width: AppSizes.spacingXSmall(context)),
                          Text(
                            '2 Km',
                            style: TextStyle(
                              color: _selectedSucursalTitle == 'San Miguel Centro'
                                  ? Colors.white
                                  : const Color(0xFF2B475C),
                              fontSize: context.responsive.sp(12),
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: AppSizes.spacingXSmall(context)),
                      Text(
                        '9a Avenida Norte Barrio, San Francisco,',
                        style: TextStyle(
                          color: _selectedSucursalTitle == 'San Miguel Centro'
                              ? Colors.white
                              : const Color(0xFF9E9E9E),
                          fontSize: context.responsive.sp(11),
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      Text(
                        'Local 507 San Miguel, El Salvador',
                        style: TextStyle(
                          color: _selectedSucursalTitle == 'San Miguel Centro'
                              ? Colors.white
                              : const Color(0xFF9E9E9E),
                          fontSize: context.responsive.sp(11),
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        SizedBox(height: context.responsive.wp(3.2)),

        // San Miguel Plaza Mónaco
        GestureDetector(
          onTap: () => selectSucursal('San Miguel Plaza Mónaco'),
          child: Container(
            decoration: BoxDecoration(
              color: _selectedSucursalTitle == 'San Miguel Plaza Mónaco'
                  ? const Color(0xFF5E8A75)
                  : Colors.white,
              borderRadius: BorderRadius.circular(AppSizes.radiusMedium(context)),
              border: Border.all(
                color: _selectedSucursalTitle == 'San Miguel Plaza Mónaco'
                    ? const Color(0xFF5E8A75)
                    : const Color(0xFFE0E0E0),
              ),
            ),
            padding: EdgeInsets.all(AppSizes.spacingMedium(context)),
            child: Row(
              children: [
                Image.asset(
                  'assets/map/11.png',
                  width: context.responsive.wp(10.7),
                  height: context.responsive.wp(10.7),
                ),
                SizedBox(width: context.responsive.wp(3.2)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'San Miguel Plaza Mónaco',
                            style: TextStyle(
                              color: _selectedSucursalTitle == 'San Miguel Plaza Mónaco'
                                  ? Colors.white
                                  : const Color(0xFF2B475C),
                              fontSize: context.responsive.sp(14),
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(width: AppSizes.spacingSmall(context)),
                          Image.asset(
                            'assets/map/13.png',
                            width: context.responsive.wp(3.2),
                            height: context.responsive.wp(3.2),
                            color: _selectedSucursalTitle == 'San Miguel Plaza Mónaco'
                                ? Colors.white
                                : null,
                          ),
                          SizedBox(width: AppSizes.spacingXSmall(context)),
                          Text(
                            '9 Km',
                            style: TextStyle(
                              color: _selectedSucursalTitle == 'San Miguel Plaza Mónaco'
                                  ? Colors.white
                                  : const Color(0xFF2B475C),
                              fontSize: context.responsive.sp(12),
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: AppSizes.spacingXSmall(context)),
                      Text(
                        'Centro Comercial Plaza Mónaco.',
                        style: TextStyle(
                          color: _selectedSucursalTitle == 'San Miguel Plaza Mónaco'
                              ? Colors.white
                              : const Color(0xFF9E9E9E),
                          fontSize: context.responsive.sp(11),
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      Text(
                        'Local B5. San Miguel El Salvador',
                        style: TextStyle(
                          color: _selectedSucursalTitle == 'San Miguel Plaza Mónaco'
                              ? Colors.white
                              : const Color(0xFF9E9E9E),
                          fontSize: context.responsive.sp(11),
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget buildDropdownOverlay() {
    // No longer needed - keeping for compatibility
    return const SizedBox.shrink();
  }

  bool get isExpanded => false;
}
