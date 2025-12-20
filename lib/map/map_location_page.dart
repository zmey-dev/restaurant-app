import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'delivery_address_page.dart';
import '../utils/responsive_utils.dart';
import '../widgets/custom_back_button.dart';
import '../services/location_service.dart';

class MapLocationPage extends StatefulWidget {
  const MapLocationPage({super.key});

  @override
  State<MapLocationPage> createState() => _MapLocationPageState();
}

class _MapLocationPageState extends State<MapLocationPage> {
  final TextEditingController _searchController = TextEditingController();
  GoogleMapController? _mapController;

  // Default location (Mexico City area as fallback)
  static const LatLng _defaultLocation = LatLng(19.4326, -99.1332);
  LatLng _currentPosition = _defaultLocation;
  LatLng _selectedPosition = _defaultLocation;
  bool _isLoading = true;
  bool _isMapReady = false;

  final Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {});
    });
    _getCurrentLocation();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    try {
      final position = await LocationService.getCurrentLocation();
      if (position != null && mounted) {
        setState(() {
          _currentPosition = LatLng(position.latitude, position.longitude);
          _selectedPosition = _currentPosition;
          _isLoading = false;
          _updateMarker();
        });

        _mapController?.animateCamera(
          CameraUpdate.newLatLngZoom(_currentPosition, 16),
        );
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error getting location: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _updateMarker() {
    setState(() {
      _markers.clear();
      _markers.add(
        Marker(
          markerId: const MarkerId('selected_location'),
          position: _selectedPosition,
          draggable: true,
          onDragEnd: (newPosition) {
            setState(() {
              _selectedPosition = newPosition;
            });
          },
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        ),
      );
    });
  }

  void _onMapTap(LatLng position) {
    setState(() {
      _selectedPosition = position;
      _updateMarker();
    });
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    setState(() {
      _isMapReady = true;
    });

    // Move to current position if available
    if (_currentPosition != _defaultLocation) {
      _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(_currentPosition, 16),
      );
    }
    _updateMarker();
  }

  void _goToCurrentLocation() async {
    final position = await LocationService.getCurrentLocation();
    if (position != null && _mapController != null) {
      final latLng = LatLng(position.latitude, position.longitude);
      setState(() {
        _currentPosition = latLng;
        _selectedPosition = latLng;
        _updateMarker();
      });
      _mapController!.animateCamera(
        CameraUpdate.newLatLngZoom(latLng, 16),
      );
    }
  }

  bool get _isSearchValid => _searchController.text.trim().isNotEmpty || _isMapReady || kIsWeb;

  // Web fallback UI when Google Maps is not available
  Widget _buildWebMapFallback(BuildContext context) {
    // Mark map as ready for web
    if (!_isMapReady) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _isMapReady = true;
          });
        }
      });
    }

    return Container(
      color: const Color(0xFFF5F5F5),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Map placeholder icon
          Container(
            width: context.responsive.wp(25),
            height: context.responsive.wp(25),
            decoration: BoxDecoration(
              color: const Color(0xFF5E8A75).withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.map_outlined,
              size: context.responsive.wp(12),
              color: const Color(0xFF5E8A75),
            ),
          ),
          SizedBox(height: context.responsive.hp(3)),
          Text(
            'Web Map View',
            style: TextStyle(
              color: const Color(0xFF2B475C),
              fontSize: context.responsive.sp(18),
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: context.responsive.hp(1)),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: context.responsive.wp(10)),
            child: Text(
              'Enter your address in the search field above, or use the coordinates below.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: const Color(0xFF9E9E9E),
                fontSize: context.responsive.sp(13),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
          SizedBox(height: context.responsive.hp(3)),
          // Coordinate inputs for web
          Padding(
            padding: EdgeInsets.symmetric(horizontal: context.responsive.wp(8)),
            child: Row(
              children: [
                Expanded(
                  child: _buildCoordinateField(
                    context,
                    'Latitude',
                    _selectedPosition.latitude.toStringAsFixed(6),
                    (value) {
                      final lat = double.tryParse(value);
                      if (lat != null && lat >= -90 && lat <= 90) {
                        setState(() {
                          _selectedPosition = LatLng(lat, _selectedPosition.longitude);
                        });
                      }
                    },
                  ),
                ),
                SizedBox(width: context.responsive.wp(4)),
                Expanded(
                  child: _buildCoordinateField(
                    context,
                    'Longitude',
                    _selectedPosition.longitude.toStringAsFixed(6),
                    (value) {
                      final lng = double.tryParse(value);
                      if (lng != null && lng >= -180 && lng <= 180) {
                        setState(() {
                          _selectedPosition = LatLng(_selectedPosition.latitude, lng);
                        });
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: context.responsive.hp(2)),
          // Current coordinates display
          Container(
            margin: EdgeInsets.symmetric(horizontal: context.responsive.wp(8)),
            padding: EdgeInsets.all(context.responsive.wp(4)),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE0E0E0)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.location_on,
                  color: const Color(0xFF5E8A75),
                  size: context.responsive.wp(5),
                ),
                SizedBox(width: context.responsive.wp(2)),
                Text(
                  'Selected: ${_selectedPosition.latitude.toStringAsFixed(4)}, ${_selectedPosition.longitude.toStringAsFixed(4)}',
                  style: TextStyle(
                    color: const Color(0xFF2B475C),
                    fontSize: context.responsive.sp(12),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCoordinateField(
    BuildContext context,
    String label,
    String initialValue,
    Function(String) onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: const Color(0xFF2B475C),
            fontSize: context.responsive.sp(12),
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: context.responsive.hp(0.5)),
        TextField(
          controller: TextEditingController(text: initialValue),
          keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
          style: TextStyle(
            color: const Color(0xFF2B475C),
            fontSize: context.responsive.sp(13),
            fontFamily: 'Poppins',
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            contentPadding: EdgeInsets.symmetric(
              horizontal: context.responsive.wp(3),
              vertical: context.responsive.hp(1.5),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFF5E8A75)),
            ),
          ),
          onChanged: onChanged,
        ),
      ],
    );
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
            backgroundColor: Colors.white.withValues(alpha: 0.2),
          ),
        ),
        title: Text(
          'Ubicacion',
          style: TextStyle(
            color: const Color(0xFF2B475C),
            fontSize: context.responsive.sp(18),
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // Main content
          Column(
            children: [
              // Search bar
              Padding(
                padding: EdgeInsets.all(AppSizes.spacingMedium(context)),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppSizes.radiusSmall(context)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Buscar una direccion...',
                      hintStyle: TextStyle(
                        color: const Color(0xFF9E9E9E).withValues(alpha: 0.6),
                        fontSize: context.responsive.sp(14),
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w400,
                      ),
                      prefixIcon: Padding(
                        padding: EdgeInsets.all(context.responsive.wp(3)),
                        child: Image.asset(
                          'assets/map/93.png',
                          width: AppSizes.iconMedium(context),
                          height: AppSizes.iconMedium(context),
                        ),
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: AppSizes.spacingMedium(context),
                        vertical: context.responsive.hp(1.75),
                      ),
                    ),
                  ),
                ),
              ),

              // Map
              Expanded(
                child: Stack(
                  children: [
                    // Google Map or loading indicator
                    _isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFF5E8A75),
                            ),
                          )
                        : kIsWeb
                            ? _buildWebMapFallback(context)
                            : GoogleMap(
                                onMapCreated: _onMapCreated,
                                initialCameraPosition: CameraPosition(
                                  target: _currentPosition,
                                  zoom: 16,
                                ),
                                markers: _markers,
                                onTap: _onMapTap,
                                myLocationEnabled: true,
                                myLocationButtonEnabled: false,
                                zoomControlsEnabled: false,
                                mapToolbarEnabled: false,
                              ),

                    // Target location icon (bottom right)
                    Positioned(
                      right: AppSizes.spacingMedium(context),
                      bottom: context.responsive.hp(12.5),
                      child: GestureDetector(
                        onTap: _goToCurrentLocation,
                        child: Container(
                          width: context.responsive.wp(12.8),
                          height: context.responsive.wp(12.8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.15),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          padding: EdgeInsets.all(context.responsive.wp(3)),
                          child: Image.asset(
                            'assets/map/92.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Bottom button
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.all(AppSizes.spacingLarge(context) - context.responsive.wp(0.5)),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSearchValid ? () async {
                    // Get address from search or use coordinates
                    final address = _searchController.text.isNotEmpty
                        ? _searchController.text
                        : 'Lat: ${_selectedPosition.latitude.toStringAsFixed(4)}, Lng: ${_selectedPosition.longitude.toStringAsFixed(4)}';

                    // Navigate to delivery address page
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DeliveryAddressPage(
                          initialAddress: address,
                          latitude: _selectedPosition.latitude,
                          longitude: _selectedPosition.longitude,
                        ),
                      ),
                    );

                    // If address was saved, return it to the previous page
                    if (result != null && mounted) {
                      Navigator.pop(context, result);
                    }
                  } : null,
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
                    'Confirmar tu ubicacion',
                    style: TextStyle(
                      fontSize: context.responsive.sp(16),
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
