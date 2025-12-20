import 'package:flutter/material.dart';
import '../utils/responsive_utils.dart';
import '../widgets/custom_back_button.dart';
import '../services/user_service.dart';

class DeliveryAddressPage extends StatefulWidget {
  final String? initialAddress;
  final double? latitude;
  final double? longitude;

  const DeliveryAddressPage({
    super.key,
    this.initialAddress,
    this.latitude,
    this.longitude,
  });

  @override
  State<DeliveryAddressPage> createState() => _DeliveryAddressPageState();
}

class _DeliveryAddressPageState extends State<DeliveryAddressPage> {
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _apartmentController = TextEditingController();
  final TextEditingController _referencesController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _customLabelController = TextEditingController();

  String _selectedCountryCode = '+503';
  String _selectedAddressType = 'CASA';
  int _characterCount = 0;

  @override
  void initState() {
    super.initState();
    if (widget.initialAddress != null) {
      _addressController.text = widget.initialAddress!;
    }

    _referencesController.addListener(() {
      setState(() {
        _characterCount = _referencesController.text.length;
      });
    });
  }

  @override
  void dispose() {
    _addressController.dispose();
    _apartmentController.dispose();
    _referencesController.dispose();
    _phoneController.dispose();
    _customLabelController.dispose();
    super.dispose();
  }

  final UserService _userService = UserService();

  Future<void> _saveAddress() async {
    if (_addressController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor ingresa una dirección'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const Center(
          child: CircularProgressIndicator(color: Color(0xFF5E8A75)),
        );
      },
    );

    try {
      // Build full address with apartment/floor
      String fullAddress = _addressController.text;
      if (_apartmentController.text.isNotEmpty) {
        fullAddress += ', ${_apartmentController.text}';
      }

      // Get icon type based on address type
      String iconType;
      switch (_selectedAddressType) {
        case 'TRABAJO':
          iconType = 'work';
          break;
        case 'OTRO':
          iconType = 'other';
          break;
        default:
          iconType = 'home';
      }

      // Use custom label if OTRO is selected and a custom name is provided
      String addressTitle = _selectedAddressType;
      if (_selectedAddressType == 'OTRO' && _customLabelController.text.trim().isNotEmpty) {
        addressTitle = _customLabelController.text.trim();
      }

      // Save to Firestore
      await _userService.addAddress(
        title: addressTitle,
        address: fullAddress,
        iconType: iconType,
      );

      // Close loading dialog
      if (mounted) Navigator.pop(context);

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Dirección guardada exitosamente'),
            backgroundColor: Color(0xFF5E8A75),
          ),
        );

        // Return the address data to the previous page
        Navigator.pop(context, {
          'address': fullAddress,
          'type': addressTitle,
          'latitude': widget.latitude,
          'longitude': widget.longitude,
        });
      }
    } catch (e) {
      // Close loading dialog
      if (mounted) Navigator.pop(context);

      // Show error message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al guardar dirección: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leadingWidth: 56,
        leading: Padding(
          padding: const EdgeInsets.only(left: 8.0),
          child: CustomBackButton(
            backgroundColor: Colors.white.withOpacity(0.2),
          ),
        ),
        title: Text(
          'Dirección de entrega',
          style: TextStyle(
            color: const Color(0xFF2B475C),
            fontSize: context.responsive.sp(18),
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(AppSizes.spacingLarge(context)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Dirección label
              Text(
                'Dirección',
                style: TextStyle(
                  color: const Color(0xFF2B475C),
                  fontSize: context.responsive.sp(14),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: AppSizes.spacingSmall(context)),

              // Address field
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(AppSizes.radiusSmall(context)),
                ),
                child: TextField(
                  controller: _addressController,
                  style: TextStyle(
                    color: const Color(0xFF2B475C),
                    fontSize: context.responsive.sp(14),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w400,
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.all(AppSizes.spacingMedium(context)),
                  ),
                ),
              ),
              SizedBox(height: AppSizes.spacingMedium(context)),

              // Apartment/House number field
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(AppSizes.radiusSmall(context)),
                ),
                child: TextField(
                  controller: _apartmentController,
                  style: TextStyle(
                    color: const Color(0xFF9E9E9E),
                    fontSize: context.responsive.sp(14),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w400,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Número de piso / Apartamento / Casa',
                    hintStyle: TextStyle(
                      color: const Color(0xFFBDBDBD),
                      fontSize: context.responsive.sp(14),
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w400,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.all(AppSizes.spacingMedium(context)),
                  ),
                ),
              ),
              SizedBox(height: AppSizes.spacingLarge(context)),

              // Indicaciones para la entrega label
              Text(
                'Indicaciones para la entrega',
                style: TextStyle(
                  color: const Color(0xFF2B475C),
                  fontSize: context.responsive.sp(14),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: AppSizes.spacingSmall(context)),

              // References field with character counter
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(AppSizes.radiusSmall(context)),
                ),
                child: Column(
                  children: [
                    TextField(
                      controller: _referencesController,
                      maxLength: 100,
                      maxLines: 3,
                      style: TextStyle(
                        color: const Color(0xFF2B475C),
                        fontSize: context.responsive.sp(14),
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w400,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Referencias / Indicaciones*',
                        hintStyle: TextStyle(
                          color: const Color(0xFFBDBDBD),
                          fontSize: context.responsive.sp(14),
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w400,
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.all(AppSizes.spacingMedium(context)),
                        counterText: '',
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: AppSizes.spacingSmall(context)),

              // Example text and character counter
              Row(
                children: [
                  Text(
                    'Ej: Casa blanca con puerta azul.',
                    style: TextStyle(
                      color: const Color(0xFF757575),
                      fontSize: context.responsive.sp(12),
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '$_characterCount / 100',
                    style: TextStyle(
                      color: const Color(0xFF757575),
                      fontSize: context.responsive.sp(12),
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppSizes.spacingLarge(context)),

              // Datos de contacto label
              Text(
                'Datos de contacto',
                style: TextStyle(
                  color: const Color(0xFF2B475C),
                  fontSize: context.responsive.sp(14),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: AppSizes.spacingXSmall(context)),
              Text(
                'Número de teléfono',
                style: TextStyle(
                  color: const Color(0xFF757575),
                  fontSize: context.responsive.sp(12),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w400,
                ),
              ),
              SizedBox(height: AppSizes.spacingSmall(context)),

              // Phone number field with country code
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(AppSizes.radiusSmall(context)),
                ),
                child: Row(
                  children: [
                    // Country code dropdown
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: context.responsive.wp(3.2)),
                      child: Row(
                        children: [
                          Image.asset(
                            'assets/map/94.png',
                            width: AppSizes.iconLarge(context),
                            height: AppSizes.iconLarge(context),
                          ),
                          SizedBox(width: AppSizes.spacingSmall(context)),
                          DropdownButton<String>(
                            value: _selectedCountryCode,
                            underline: const SizedBox(),
                            icon: Icon(
                              Icons.keyboard_arrow_down,
                              color: const Color(0xFF2B475C),
                              size: AppSizes.iconMedium(context),
                            ),
                            style: TextStyle(
                              color: const Color(0xFF2B475C),
                              fontSize: context.responsive.sp(14),
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w400,
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: '+1',
                                child: Text('+1'),
                              ),
                              DropdownMenuItem(
                                value: '+503',
                                child: Text('+503'),
                              ),
                              DropdownMenuItem(
                                value: '+502',
                                child: Text('+502'),
                              ),
                              DropdownMenuItem(
                                value: '+504',
                                child: Text('+504'),
                              ),
                            ],
                            onChanged: (value) {
                              setState(() {
                                _selectedCountryCode = value!;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                    // Phone number input
                    Expanded(
                      child: TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        style: TextStyle(
                          color: const Color(0xFF2B475C),
                          fontSize: context.responsive.sp(14),
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w400,
                        ),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: AppSizes.spacingMedium(context),
                            vertical: AppSizes.spacingMedium(context),
                          ),
                        ),
                        onChanged: (value) {
                          setState(() {});
                        },
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: AppSizes.spacingLarge(context)),

              // Address type label
              Text(
                '¿Qué nombre le damos a esta dirección?',
                style: TextStyle(
                  color: const Color(0xFF2B475C),
                  fontSize: context.responsive.sp(14),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: context.responsive.wp(3.2)),

              // Address type selection
              Row(
                children: [
                  _buildAddressTypeButton('CASA'),
                  SizedBox(width: context.responsive.wp(3.2)),
                  _buildAddressTypeButton('TRABAJO'),
                  SizedBox(width: context.responsive.wp(3.2)),
                  _buildAddressTypeButton('OTRO'),
                ],
              ),

              // Custom label field when OTRO is selected
              if (_selectedAddressType == 'OTRO') ...[
                SizedBox(height: AppSizes.spacingMedium(context)),
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(AppSizes.radiusSmall(context)),
                  ),
                  child: TextField(
                    controller: _customLabelController,
                    style: TextStyle(
                      color: const Color(0xFF2B475C),
                      fontSize: context.responsive.sp(14),
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w400,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Nombre personalizado (ej: Gym, Casa de mamá)',
                      hintStyle: TextStyle(
                        color: const Color(0xFFBDBDBD),
                        fontSize: context.responsive.sp(14),
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w400,
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.all(AppSizes.spacingMedium(context)),
                    ),
                  ),
                ),
              ],
              SizedBox(height: AppSizes.spacingXLarge(context)),

              // Save button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveAddress,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF5E8A75),
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: const Color(0xFFE0E0E0),
                    disabledForegroundColor: const Color(0xFF9E9E9E),
                    padding: EdgeInsets.symmetric(vertical: AppSizes.spacingMedium(context)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Guardar dirección',
                    style: TextStyle(
                      fontSize: context.responsive.sp(16),
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAddressTypeButton(String type) {
    final bool isSelected = _selectedAddressType == type;
    final bool isOtro = type == 'OTRO';

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedAddressType = type;
          });
        },
        child: Container(
          padding: EdgeInsets.symmetric(
            vertical: context.responsive.wp(3.2),
            horizontal: AppSizes.spacingMedium(context),
          ),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF5E8A75) : Colors.white,
            borderRadius: BorderRadius.circular(AppSizes.radiusSmall(context)),
            border: Border.all(
              color: isSelected ? const Color(0xFF5E8A75) : const Color(0xFFE0E0E0),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                type,
                style: TextStyle(
                  color: isSelected ? Colors.white : const Color(0xFF2B475C),
                  fontSize: context.responsive.sp(14),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (isOtro) ...[
                SizedBox(width: AppSizes.spacingXSmall(context)),
                Image.asset(
                  'assets/map/95.png',
                  width: AppSizes.spacingMedium(context),
                  height: AppSizes.spacingMedium(context),
                  color: isSelected ? Colors.white : const Color(0xFF2B475C),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}