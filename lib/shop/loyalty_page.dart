import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'rewards_page.dart';
import '../utils/responsive_utils.dart';
import '../widgets/custom_back_button.dart';
import '../services/user_service.dart';
import '../models/user_model.dart';

class LoyaltyPage extends StatefulWidget {
  const LoyaltyPage({super.key});

  @override
  State<LoyaltyPage> createState() => _LoyaltyPageState();
}

class _LoyaltyPageState extends State<LoyaltyPage> {
  bool _isExpanded = false;
  bool _isRedeemMode = false;
  final UserService _userService = UserService();
  UserModel? _currentUser;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final user = await _userService.getCurrentUserData();
    if (mounted) {
      setState(() {
        _currentUser = user;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header with back button
            Padding(
              padding: EdgeInsets.fromLTRB(
                context.responsive.wp(4),
                context.responsive.hp(2),
                context.responsive.wp(4),
                0,
              ),
              child: Row(
                children: [
                  CustomBackButton(
                    backgroundColor: Colors.white.withOpacity(0.2),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: context.responsive.wp(6.4)),
                  child: Column(
                    children: [
                      SizedBox(height: context.responsive.hp(1)),
                      // Lealtad logo
                      Text(
                        'Lealtad',
                        style: TextStyle(
                          color: const Color(0xFF2B475C),
                          fontSize: context.responsive.sp(28),
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                      SizedBox(height: context.responsive.hp(3)),
                      // Main title
                      Text(
                        'ESCANEA PARA ACUMULAR',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: const Color(0xFF2B475C),
                          fontSize: context.responsive.sp(20),
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.3,
                        ),
                      ),
                      SizedBox(height: context.responsive.hp(1.3)),
                      // Subtitle
                      Text(
                        'Escanea cuando el cajero lo\nindique.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: const Color(0xFF4E4D4D).withOpacity(0.7),
                          fontSize: context.responsive.sp(14),
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w400,
                          height: 1.5,
                        ),
                      ),
                      SizedBox(height: context.responsive.hp(3.5)),
                      // QR Code card / Points card with chicken icon
                      _isRedeemMode
                          ? _buildPointsCard()
                          : _buildQRCard(),
                      SizedBox(height: context.responsive.hp(3)),
                      // Accordion for points history
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _isExpanded = !_isExpanded;
                          });
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: context.responsive.wp(4.3),
                            vertical: context.responsive.hp(1.8),
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(context.responsive.wp(2.1)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Historial de puntos acumulados',
                                style: TextStyle(
                                  color: const Color(0xFF2B475C).withOpacity(0.85),
                                  fontSize: context.responsive.sp(14),
                                  fontFamily: 'Poppins',
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              SizedBox(width: context.responsive.wp(2)),
                              Icon(
                                _isExpanded
                                    ? Icons.keyboard_arrow_up
                                    : Icons.keyboard_arrow_down,
                                color: const Color(0xFF2B475C).withOpacity(0.85),
                                size: context.responsive.sp(20),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (_isExpanded)
                        _isRedeemMode
                            ? _buildTransactionHistory()
                            : Container(
                                margin: EdgeInsets.only(top: context.responsive.hp(1)),
                                padding: EdgeInsets.all(context.responsive.wp(4.3)),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF8F8F8),
                                  borderRadius: BorderRadius.circular(context.responsive.wp(2.1)),
                                ),
                                child: Text(
                                  'No hay historial de puntos disponible',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: const Color(0xFF4E4D4D),
                                    fontSize: context.responsive.sp(13),
                                    fontFamily: 'Poppins',
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ),
                      SizedBox(height: context.responsive.hp(3)),
                      // Redeem button (only show when not in redeem mode)
                      if (!_isRedeemMode)
                        Container(
                          width: double.infinity,
                          height: AppSizes.buttonHeight(context),
                          decoration: BoxDecoration(
                            color: const Color(0xFF5E8A75),
                            borderRadius: BorderRadius.circular(context.responsive.wp(7.2)),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF5E8A75).withOpacity(0.3),
                                blurRadius: context.responsive.wp(3.2),
                                offset: Offset(0, context.responsive.hp(0.5)),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () {
                                setState(() {
                                  _isRedeemMode = true;
                                });
                              },
                              borderRadius: BorderRadius.circular(context.responsive.wp(7.2)),
                              child: Center(
                                child: Text(
                                  'Redimir gallos',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: context.responsive.sp(16),
                                    fontFamily: 'Poppins',
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      SizedBox(height: context.responsive.hp(4)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQRCard() {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        Container(
          width: context.responsive.wp(80),
          height: context.responsive.wp(80),
          margin: EdgeInsets.only(top: context.responsive.hp(3.75)),
          padding: EdgeInsets.fromLTRB(
            context.responsive.wp(5.3),
            context.responsive.hp(5),
            context.responsive.wp(5.3),
            context.responsive.hp(2.5),
          ),
          decoration: BoxDecoration(
            color: const Color(0xFFF6F6F6),
            borderRadius: BorderRadius.circular(context.responsive.wp(5.3)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: context.responsive.wp(4),
                offset: Offset(-context.responsive.wp(0.8), 0),
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: context.responsive.wp(4),
                offset: Offset(context.responsive.wp(0.8), 0),
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: context.responsive.wp(4),
                offset: Offset(0, -context.responsive.wp(0.8)),
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: context.responsive.wp(4.8),
                offset: Offset(0, context.responsive.hp(0.5)),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // QR Code - Dynamic generation
              Container(
                width: context.responsive.wp(50),
                height: context.responsive.wp(50),
                padding: EdgeInsets.all(context.responsive.wp(2)),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(context.responsive.wp(2.1)),
                ),
                child: _currentUser != null
                    ? QrImageView(
                        data: _currentUser!.userCode.isNotEmpty
                            ? _currentUser!.userCode
                            : UserModel.generateUserCodeFromUid(_currentUser!.uid),
                        version: QrVersions.auto,
                        size: context.responsive.wp(46),
                        backgroundColor: Colors.white,
                        errorCorrectionLevel: QrErrorCorrectLevel.H,
                      )
                    : const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF5E8A75),
                          strokeWidth: 2,
                        ),
                      ),
              ),
              SizedBox(height: context.responsive.hp(0.75)),
              // User name
              Text(
                _currentUser?.fullName ?? 'Cargando...',
                style: TextStyle(
                  color: const Color(0xFF2B475C),
                  fontSize: context.responsive.sp(16),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: context.responsive.hp(0.25)),
              // User ID
              Text(
                _currentUser?.userCode.isNotEmpty == true
                    ? _currentUser!.userCode
                    : UserModel.generateUserCodeFromUid(_currentUser?.uid ?? ''),
                style: TextStyle(
                  color: const Color(0xFF4E4D4D).withOpacity(0.7),
                  fontSize: context.responsive.sp(13),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        // Chicken icon on top - half outside card
        Positioned(
          top: -context.responsive.hp(1.25),
          child: Image.asset(
            'assets/shop/5.png',
            width: context.responsive.wp(24),
            height: context.responsive.wp(24),
            fit: BoxFit.contain,
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionHistory() {
    // Show empty state when no transaction history
    return Container(
      margin: EdgeInsets.only(top: context.responsive.hp(1)),
      padding: EdgeInsets.all(context.responsive.wp(4.3)),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F8F8),
        borderRadius: BorderRadius.circular(context.responsive.wp(2.1)),
      ),
      child: Text(
        'No hay historial de transacciones disponible',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: const Color(0xFF4E4D4D),
          fontSize: context.responsive.sp(13),
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w400,
        ),
      ),
    );
  }

  Widget _buildPointsCard() {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        Container(
          width: context.responsive.wp(80),
          margin: EdgeInsets.only(top: context.responsive.hp(3.75)),
          padding: EdgeInsets.fromLTRB(
            context.responsive.wp(6.4),
            context.responsive.hp(6.25),
            context.responsive.wp(6.4),
            context.responsive.hp(3),
          ),
          decoration: BoxDecoration(
            color: const Color(0xFF2B475C),
            borderRadius: BorderRadius.circular(context.responsive.wp(5.3)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: context.responsive.wp(4),
                offset: Offset(-context.responsive.wp(0.8), 0),
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: context.responsive.wp(4),
                offset: Offset(context.responsive.wp(0.8), 0),
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: context.responsive.wp(4),
                offset: Offset(0, -context.responsive.wp(0.8)),
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: context.responsive.wp(4.8),
                offset: Offset(0, context.responsive.hp(0.5)),
              ),
            ],
          ),
          child: Column(
            children: [
              Text(
                'Tienes',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: context.responsive.sp(18),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: context.responsive.hp(0.5)),
              Text(
                '${_currentUser?.loyaltyPoints ?? 0}',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: context.responsive.sp(72),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700,
                  height: 1.1,
                ),
              ),
              SizedBox(height: context.responsive.hp(0.5)),
              Text(
                'Gallos acumulados',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: context.responsive.sp(15),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: context.responsive.hp(2)),
              Container(
                height: 1,
                color: Colors.white.withOpacity(0.3),
              ),
              SizedBox(height: context.responsive.hp(2)),
              Text(
                'Expiran en 1 año',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: context.responsive.sp(13),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w400,
                ),
              ),
              SizedBox(height: context.responsive.hp(2.5)),
              // Elige tu recompensa button inside card
              Container(
                width: double.infinity,
                height: context.responsive.hp(6),
                decoration: BoxDecoration(
                  color: const Color(0xFF5E8A75),
                  borderRadius: BorderRadius.circular(context.responsive.wp(6.4)),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const RewardsPage(),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(context.responsive.wp(6.4)),
                    child: Center(
                      child: Text(
                        'Elige tu recompensa',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: context.responsive.sp(15),
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        // Green chicken icon on top - half outside card
        Positioned(
          top: -context.responsive.hp(1.25),
          child: Image.asset(
            'assets/shop/6.png',
            width: context.responsive.wp(24),
            height: context.responsive.wp(24),
            fit: BoxFit.contain,
          ),
        ),
      ],
    );
  }
}
