import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../../utils/responsive_utils.dart';
import '../../models/branch_model.dart';
import '../../services/location_service.dart';
import '../../services/branch_service.dart';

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
  final BranchService _branchService = BranchService();

  // Branches
  List<Branch> _branches = [];
  Branch? _selectedBranch;
  Position? _userPosition;

  @override
  void initState() {
    super.initState();
    _initializeBranches();
  }

  Future<void> _initializeBranches() async {
    // Try to load from Firestore first
    _branchService.getBranches().listen((branches) {
      if (mounted) {
        setState(() {
          if (branches.isEmpty) {
            _branches = Branch.getDefaultBranches();
          } else {
            _branches = branches;
          }
          _selectedBranch = _branches.isNotEmpty ? _branches[0] : null;
        });
      }
    }, onError: (e) {
      // Fallback to default branches
      if (mounted) {
        setState(() {
          _branches = Branch.getDefaultBranches();
          _selectedBranch = _branches.isNotEmpty ? _branches[0] : null;
        });
      }
    });

    // Get user location
    final position = await LocationService.getCurrentLocation();
    if (mounted) {
      setState(() {
        _userPosition = position;
      });
    }
  }

  // Getter to expose selected branch for checkout
  Branch? get selectedBranchData => _selectedBranch;

  double? _getDistanceToBranch(Branch branch) {
    if (_userPosition == null) return null;
    return LocationService.calculateDistance(
      _userPosition!.latitude,
      _userPosition!.longitude,
      branch.latitude,
      branch.longitude,
    );
  }

  void selectSucursal(Branch branch) {
    setState(() {
      _selectedBranch = branch;
    });
  }

  Widget _buildBranchCard(Branch branch) {
    final isSelected = _selectedBranch?.id == branch.id;
    final distance = _getDistanceToBranch(branch);
    final distanceText = distance != null
        ? LocationService.formatDistance(distance)
        : '--';
    final isOpen = branch.isOpen();

    // Determine opacity based on business hours
    final opacity = isOpen ? 1.0 : 0.5;

    return Opacity(
      opacity: opacity,
      child: GestureDetector(
        onTap: isOpen ? () => selectSucursal(branch) : null,
        child: Container(
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF5E8A75) : Colors.white,
            borderRadius: BorderRadius.circular(AppSizes.radiusMedium(context)),
            border: Border.all(
              color: isSelected ? const Color(0xFF5E8A75) : const Color(0xFFE0E0E0),
            ),
          ),
          padding: EdgeInsets.all(AppSizes.spacingMedium(context)),
          child: Row(
            children: [
              Image.asset(
                isSelected ? branch.iconSelected : branch.iconUnselected,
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
                        Flexible(
                          child: Text(
                            branch.name,
                            style: TextStyle(
                              color: isSelected ? Colors.white : const Color(0xFF2B475C),
                              fontSize: context.responsive.sp(14),
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        SizedBox(width: AppSizes.spacingSmall(context)),
                        Image.asset(
                          'assets/map/14.png',
                          width: context.responsive.wp(3.2),
                          height: context.responsive.wp(3.2),
                          color: isSelected ? Colors.white : null,
                        ),
                        SizedBox(width: AppSizes.spacingXSmall(context)),
                        Text(
                          distanceText,
                          style: TextStyle(
                            color: isSelected ? Colors.white : const Color(0xFF2B475C),
                            fontSize: context.responsive.sp(12),
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: AppSizes.spacingXSmall(context)),
                    Text(
                      branch.address,
                      style: TextStyle(
                        color: isSelected ? Colors.white : const Color(0xFF9E9E9E),
                        fontSize: context.responsive.sp(11),
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    Text(
                      branch.address2,
                      style: TextStyle(
                        color: isSelected ? Colors.white : const Color(0xFF9E9E9E),
                        fontSize: context.responsive.sp(11),
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    if (!isOpen) ...[
                      SizedBox(height: AppSizes.spacingXSmall(context)),
                      Text(
                        'Cerrado',
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: context.responsive.sp(10),
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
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

        // Build branch cards dynamically
        ...List.generate(_branches.length, (index) {
          return Column(
            children: [
              Container(
                key: index == 0 ? sucursalKey : null,
                child: _buildBranchCard(_branches[index]),
              ),
              if (index < _branches.length - 1) SizedBox(height: context.responsive.wp(3.2)),
            ],
          );
        }),
      ],
    );
  }

  Widget buildDropdownOverlay() {
    // No longer needed - keeping for compatibility
    return const SizedBox.shrink();
  }

  bool get isExpanded => false;
}
