import 'package:flutter/material.dart';
import '../../utils/responsive_utils.dart';

class MesaSelectorWidget extends StatefulWidget {
  final Function(bool) onExpandChanged;

  const MesaSelectorWidget({
    super.key,
    required this.onExpandChanged,
  });

  @override
  State<MesaSelectorWidget> createState() => MesaSelectorWidgetState();
}

class MesaSelectorWidgetState extends State<MesaSelectorWidget> {
  final GlobalKey mesaKey = GlobalKey();

  // Selected sucursal for mesa - null means nothing selected
  String? _selectedSucursalTitle;
  // Expanded state for each sucursal
  bool _isCentroExpanded = false;
  bool _isMonacoExpanded = false;

  // Text controllers for table numbers
  final TextEditingController _centroTableController = TextEditingController();
  final TextEditingController _monacoTableController = TextEditingController();

  @override
  void dispose() {
    _centroTableController.dispose();
    _monacoTableController.dispose();
    super.dispose();
  }

  // Getter to expose selected table number for checkout
  String? get selectedMesa {
    if (_selectedSucursalTitle == 'San Miguel Centro') {
      return _centroTableController.text.isNotEmpty ? _centroTableController.text : null;
    } else if (_selectedSucursalTitle == 'San Miguel Plaza Mónaco') {
      return _monacoTableController.text.isNotEmpty ? _monacoTableController.text : null;
    }
    return null;
  }

  // Getter to expose selected sucursal name
  String? get selectedSucursal => _selectedSucursalTitle;

  void selectSucursal(String title) {
    setState(() {
      if (_selectedSucursalTitle == title) {
        // Toggle expansion if clicking the same item
        if (title == 'San Miguel Centro') {
          _isCentroExpanded = !_isCentroExpanded;
        } else {
          _isMonacoExpanded = !_isMonacoExpanded;
        }
      } else {
        // Select new item and expand it
        _selectedSucursalTitle = title;
        _isCentroExpanded = (title == 'San Miguel Centro');
        _isMonacoExpanded = (title == 'San Miguel Plaza Mónaco');
      }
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
        Column(
          children: [
            GestureDetector(
              onTap: () => selectSucursal('San Miguel Centro'),
              child: Container(
                key: mesaKey,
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
                      _selectedSucursalTitle == 'San Miguel Centro'
                          ? 'assets/map/12.png'
                          : 'assets/map/11.png',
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
                                _selectedSucursalTitle == 'San Miguel Centro'
                                    ? 'assets/map/14.png'
                                    : 'assets/map/13.png',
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
            // Dropdown for table number
            if (_isCentroExpanded) ...[
              SizedBox(height: AppSizes.spacingMedium(context)),
              Text(
                'Número de mesa:',
                style: TextStyle(
                  color: const Color(0xFF2B475C),
                  fontSize: context.responsive.sp(14),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: context.responsive.wp(3.2)),
              TextField(
                controller: _centroTableController,
                keyboardType: TextInputType.number,
                style: TextStyle(
                  color: const Color(0xFF2B475C),
                  fontSize: context.responsive.sp(12),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w400,
                ),
                decoration: InputDecoration(
                  hintText: 'Ej.: 1, 2, 3 ...',
                  hintStyle: TextStyle(
                    color: const Color(0xFF9E9E9E).withOpacity(0.8),
                    fontSize: context.responsive.sp(12),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w400,
                  ),
                  filled: true,
                  fillColor: const Color(0xFFF5F5F5),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSizes.radiusSmall(context)),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: AppSizes.spacingMedium(context),
                    vertical: AppSizes.spacingMedium(context),
                  ),
                ),
              ),
            ],
          ],
        ),

        SizedBox(height: context.responsive.wp(3.2)),

        // San Miguel Plaza Mónaco
        Column(
          children: [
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
                      _selectedSucursalTitle == 'San Miguel Plaza Mónaco'
                          ? 'assets/map/12.png'
                          : 'assets/map/11.png',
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
                                _selectedSucursalTitle == 'San Miguel Plaza Mónaco'
                                    ? 'assets/map/14.png'
                                    : 'assets/map/13.png',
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
            // Dropdown for table number
            if (_isMonacoExpanded) ...[
              SizedBox(height: AppSizes.spacingMedium(context)),
              Text(
                'Número de mesa:',
                style: TextStyle(
                  color: const Color(0xFF2B475C),
                  fontSize: context.responsive.sp(14),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: context.responsive.wp(3.2)),
              TextField(
                controller: _monacoTableController,
                keyboardType: TextInputType.number,
                style: TextStyle(
                  color: const Color(0xFF2B475C),
                  fontSize: context.responsive.sp(12),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w400,
                ),
                decoration: InputDecoration(
                  hintText: 'Ej.: 1, 2, 3 ...',
                  hintStyle: TextStyle(
                    color: const Color(0xFF9E9E9E).withOpacity(0.8),
                    fontSize: context.responsive.sp(12),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w400,
                  ),
                  filled: true,
                  fillColor: const Color(0xFFF5F5F5),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSizes.radiusSmall(context)),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: AppSizes.spacingMedium(context),
                    vertical: AppSizes.spacingMedium(context),
                  ),
                ),
              ),
            ],
          ],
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