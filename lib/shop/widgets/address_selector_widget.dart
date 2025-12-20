import 'package:flutter/material.dart';
import '../../utils/responsive_utils.dart';
import '../../models/address_model.dart';
import '../../map/map_location_page.dart';

class AddressSelectorWidget extends StatefulWidget {
  final Function(bool) onExpandChanged;
  final Function(bool)? onAddressSelected; // Callback when address is selected

  const AddressSelectorWidget({
    super.key,
    required this.onExpandChanged,
    this.onAddressSelected,
  });

  @override
  State<AddressSelectorWidget> createState() => AddressSelectorWidgetState();
}

class AddressSelectorWidgetState extends State<AddressSelectorWidget> {
  bool _isAddressExpanded = false;
  final GlobalKey addressKey = GlobalKey();

  // Addresses
  List<Address> _addresses = [];
  Address? _selectedAddress;

  @override
  void initState() {
    super.initState();
    _addresses = Address.getDefaultAddresses();
    // Don't auto-select an address - let user choose
  }

  void selectAddress(Address address) {
    setState(() {
      _selectedAddress = address;
      _isAddressExpanded = false;
    });
    widget.onExpandChanged(false);
    widget.onAddressSelected?.call(true); // Notify that an address was selected
  }

  void _openMapForNewAddress() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const MapLocationPage(),
      ),
    );

    if (result != null && mounted) {
      // Handle the new address from map
      // For now, just close the expansion
      setState(() {
        _isAddressExpanded = false;
      });
      widget.onExpandChanged(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Dirección de envío',
          style: TextStyle(
            color: const Color(0xFF2B475C),
            fontSize: context.responsive.sp(14),
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: context.responsive.wp(3.2)),
        // Show add address button or dropdown based on state
        if (_addresses.isEmpty || _selectedAddress == null)
          InkWell(
            onTap: _addresses.isEmpty ? _openMapForNewAddress : () {
              setState(() {
                _isAddressExpanded = !_isAddressExpanded;
              });
              widget.onExpandChanged(_isAddressExpanded);
            },
            child: Container(
              padding: EdgeInsets.all(AppSizes.spacingMedium(context)),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppSizes.radiusMedium(context)),
                border: Border.all(color: const Color(0xFFE0E0E0)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(AppSizes.spacingXSmall(context)),
                    child: Image.asset(
                      'assets/map/44.png',
                      width: AppSizes.iconLarge(context),
                      height: AppSizes.iconLarge(context),
                    ),
                  ),
                  SizedBox(width: context.responsive.wp(3.2)),
                  Expanded(
                    child: Text(
                      '+ Agregar dirección',
                      style: TextStyle(
                        color: const Color(0xFF2B475C),
                        fontSize: context.responsive.sp(14),
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          _buildAddressDropdown(),
      ],
    );
  }

  Widget _buildAddressDropdown() {
    return Container(
      key: addressKey,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSizes.radiusMedium(context)),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: InkWell(
        onTap: () {
          setState(() {
            _isAddressExpanded = !_isAddressExpanded;
          });
          widget.onExpandChanged(_isAddressExpanded);
        },
        child: Padding(
          padding: EdgeInsets.all(AppSizes.spacingMedium(context)),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(AppSizes.spacingXSmall(context)),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white, width: 2),
                  borderRadius: BorderRadius.circular(AppSizes.radiusSmall(context)),
                ),
                child: Image.asset(
                  _selectedAddress?.iconPath ?? 'assets/map/44.png',
                  width: AppSizes.iconLarge(context),
                  height: AppSizes.iconLarge(context),
                ),
              ),
              SizedBox(width: context.responsive.wp(3.2)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _selectedAddress?.title ?? 'Seleccionar dirección',
                      style: TextStyle(
                        color: const Color(0xFF2B475C),
                        fontSize: context.responsive.sp(14),
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (_selectedAddress != null) ...[
                      SizedBox(height: context.responsive.wp(0.5)),
                      Text(
                        _selectedAddress!.street,
                        style: TextStyle(
                          color: const Color(0xFF9E9E9E),
                          fontSize: context.responsive.sp(12),
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                _isAddressExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                color: const Color(0xFF2B475C),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildDropdownOverlay() {
    return Material(
      elevation: 4,
      borderRadius: BorderRadius.circular(AppSizes.radiusMedium(context)),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppSizes.radiusMedium(context)),
          border: Border.all(color: const Color(0xFFE0E0E0)),
        ),
        child: Column(
          children: [
            // Existing addresses
            ...List.generate(_addresses.length, (index) {
              final address = _addresses[index];
              final isFirst = index == 0;
              final isLast = index == _addresses.length - 1;
              final isSelected = _selectedAddress?.id == address.id;

              return InkWell(
                onTap: () => selectAddress(address),
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF5E8A75) : Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: isFirst ? Radius.circular(AppSizes.radiusMedium(context)) : Radius.zero,
                      topRight: isFirst ? Radius.circular(AppSizes.radiusMedium(context)) : Radius.zero,
                      bottomLeft: isLast ? Radius.circular(AppSizes.radiusMedium(context)) : Radius.zero,
                      bottomRight: isLast ? Radius.circular(AppSizes.radiusMedium(context)) : Radius.zero,
                    ),
                  ),
                  padding: EdgeInsets.all(AppSizes.spacingMedium(context)),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(AppSizes.spacingXSmall(context)),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(
                            color: isSelected ? Colors.white : Colors.transparent,
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(AppSizes.radiusSmall(context)),
                        ),
                        child: Image.asset(
                          address.iconPath,
                          width: AppSizes.iconLarge(context),
                          height: AppSizes.iconLarge(context),
                        ),
                      ),
                      SizedBox(width: context.responsive.wp(3.2)),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              address.title,
                              style: TextStyle(
                                color: isSelected ? Colors.white : const Color(0xFF2B475C),
                                fontSize: context.responsive.sp(14),
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: context.responsive.wp(0.5)),
                            Text(
                              address.street,
                              style: TextStyle(
                                color: isSelected ? Colors.white : const Color(0xFF9E9E9E),
                                fontSize: context.responsive.sp(12),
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
              );
            }),
            // Add new address button
            InkWell(
              onTap: _openMapForNewAddress,
              child: Container(
                padding: EdgeInsets.all(AppSizes.spacingMedium(context)),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(AppSizes.radiusMedium(context)),
                    bottomRight: Radius.circular(AppSizes.radiusMedium(context)),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add,
                      color: const Color(0xFF5E8A75),
                      size: AppSizes.iconMedium(context),
                    ),
                    SizedBox(width: context.responsive.wp(2)),
                    Text(
                      'Agregar dirección',
                      style: TextStyle(
                        color: const Color(0xFF5E8A75),
                        fontSize: context.responsive.sp(14),
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool get isExpanded => _isAddressExpanded;

  // Getter to expose selected address for checkout
  String? get selectedAddress => _selectedAddress?.street;
  Address? get selectedAddressObject => _selectedAddress;
}
