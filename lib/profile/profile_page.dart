import 'package:flutter/material.dart';
import 'comments_page.dart';
import 'legal_info_page.dart';
import 'notification_settings_page.dart';
import '../auth/logInPage.dart';
import '../utils/responsive_utils.dart';
import '../widgets/custom_back_button.dart';
import '../services/user_service.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';
import '../shop/loyalty_page.dart';
import '../shop/order_history_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final UserService _userService = UserService();
  final AuthService _authService = AuthService();
  UserModel? _userData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    setState(() => _isLoading = true);
    UserModel? userData = await _userService.getCurrentUserData();
    setState(() {
      _userData = userData;
      _isLoading = false;
    });
  }

  // Get profile avatar image based on gender
  String _getProfileImage() {
    final gender = _userData?.gender.toLowerCase() ?? '';
    if (gender == 'masculino' || gender == 'male') {
      return 'assets/shop/5.png'; // Rooster for male
    } else if (gender == 'femenino' || gender == 'female') {
      return 'assets/shop/6.png'; // Hen for female
    } else {
      return 'assets/home/17.png'; // Egg for other/unspecified
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF6B9B87),
      body: SafeArea(
        child: Column(
          children: [
            // Header section with green background
            Container(
              height: context.responsive.hp(15),
              padding: EdgeInsets.all(context.responsive.wp(5.3)),
              child: Column(
                children: [
                  // Back button and title
                  Row(
                    children: [
                      CustomBackButton(
                        backgroundColor: Colors.white.withOpacity(0.2),
                      ),
                      Expanded(
                        child: Center(
                          child: Text(
                            'Perfil',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: context.responsive.sp(24),
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 38), // Balance the back button
                    ],
                  ),
                ],
              ),
            ),
            // White content section with overlapping avatar
            Expanded(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // White container (control panel)
                  Container(
                    margin: EdgeInsets.only(top: context.responsive.hp(3.4)),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(context.responsive.wp(8)),
                        topRight: Radius.circular(context.responsive.wp(8)),
                      ),
                    ),
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: EdgeInsets.all(context.responsive.wp(5.3)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: context.responsive.hp(6.3)), // Space for avatar
                            // Greeting
                            Center(
                              child: _isLoading
                                  ? const CircularProgressIndicator(color: Color(0xFF6B9B87))
                                  : Text(
                                      '¡Hola ${_userData?.name ?? 'Usuario'}!',
                                      style: TextStyle(
                                        color: const Color(0xFF2B475C),
                                        fontSize: context.responsive.sp(22),
                                        fontFamily: 'Poppins',
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                            ),
                            SizedBox(height: context.responsive.hp(3.8)),
                        // Personal section
                        Text(
                          'Personal',
                          style: TextStyle(
                            color: const Color(0xFF2B475C),
                            fontSize: context.responsive.sp(18),
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: context.responsive.hp(1.9)),
                        _buildMenuItem(
                          icon: Icons.person_outline,
                          title: 'Información personal',
                          onTap: () async {
                            await Navigator.pushNamed(context, '/personal-information');
                            // Reload user data when returning from personal information page
                            _loadUserData();
                          },
                        ),
                        _buildMenuItem(
                          icon: Icons.location_on_outlined,
                          title: 'Mis direcciones',
                          onTap: () {
                            Navigator.pushNamed(context, '/my-addresses');
                          },
                        ),
                        SizedBox(height: context.responsive.hp(3.1)),
                        // Actividad section
                        Text(
                          'Actividad',
                          style: TextStyle(
                            color: const Color(0xFF2B475C),
                            fontSize: context.responsive.sp(18),
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: context.responsive.hp(1.9)),
                        _buildMenuItem(
                          icon: Icons.receipt_long_outlined,
                          title: 'Mis pedidos',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const OrderHistoryPage(),
                              ),
                            );
                          },
                        ),
                        _buildMenuItem(
                          icon: Icons.credit_card_outlined,
                          title: 'Mis tarjetas de pago',
                          onTap: () {
                            Navigator.pushNamed(context, '/payment-cards');
                          },
                        ),
                        _buildMenuItem(
                          icon: Icons.stars_outlined,
                          title: 'Gallos rewards',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const LoyaltyPage(),
                              ),
                            );
                          },
                        ),
                        _buildMenuItem(
                          icon: Icons.chat_bubble_outline,
                          title: '¿Tuviste algún problema?',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const CommentsPage(),
                              ),
                            );
                          },
                        ),
                        SizedBox(height: context.responsive.hp(3.1)),
                        // Cuenta section
                        Text(
                          'Cuenta',
                          style: TextStyle(
                            color: const Color(0xFF2B475C),
                            fontSize: context.responsive.sp(18),
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: context.responsive.hp(1.9)),
                        _buildMenuItem(
                          icon: Icons.notifications_outlined,
                          title: 'Notificaciones',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const NotificationSettingsPage(),
                              ),
                            );
                          },
                        ),
                        _buildMenuItem(
                          icon: Icons.info_outline,
                          title: 'Información legal',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const LegalInfoPage(),
                              ),
                            );
                          },
                        ),
                        SizedBox(height: context.responsive.hp(2.5)),
                        // Cerrar sesión button
                        InkWell(
                          onTap: () {
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const LoginPage(),
                              ),
                              (route) => false,
                            );
                          },
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: context.responsive.hp(1.5)),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.logout,
                                  color: const Color(0xFF4A9EE0),
                                  size: context.responsive.wp(6.4),
                                ),
                                SizedBox(width: context.responsive.wp(4)),
                                Text(
                                  'Cerrar sesión',
                                  style: TextStyle(
                                    color: const Color(0xFF4A9EE0),
                                    fontSize: context.responsive.sp(16),
                                    fontFamily: 'Poppins',
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: context.responsive.hp(1.3)),
                        // Eliminar cuenta button
                        InkWell(
                          onTap: () {
                            _showDeleteAccountDialog(context);
                          },
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: context.responsive.hp(1.5)),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.close,
                                  color: const Color(0xFF6B6B6B),
                                  size: context.responsive.wp(6.4),
                                ),
                                SizedBox(width: context.responsive.wp(4)),
                                Text(
                                  'Eliminar cuenta',
                                  style: TextStyle(
                                    color: const Color(0xFF6B6B6B),
                                    fontSize: context.responsive.sp(16),
                                    fontFamily: 'Poppins',
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: context.responsive.hp(1.3)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Profile avatar positioned at the top center
                  Positioned(
                    top: context.responsive.hp(-2.5),
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        width: context.responsive.wp(25),
                        height: context.responsive.wp(25),
                        decoration: const BoxDecoration(
                          color: Color(0xFFFFF0F3),
                          shape: BoxShape.circle,
                        ),
                        child: ClipOval(
                          child: Padding(
                            padding: EdgeInsets.all(context.responsive.wp(3)),
                            child: Image.asset(
                              _getProfileImage(),
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Builder(
      builder: (context) => InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: context.responsive.hp(1.5)),
          child: Row(
            children: [
              Icon(
                icon,
                color: const Color(0xFF6B6B6B),
                size: context.responsive.wp(6.4),
              ),
              SizedBox(width: context.responsive.wp(4)),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: const Color(0xFF2B475C),
                    fontSize: context.responsive.sp(16),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                color: const Color(0xFF6B6B6B),
                size: context.responsive.wp(6.4),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(context.responsive.wp(5.3)),
          ),
          child: Container(
            padding: EdgeInsets.all(context.responsive.wp(8)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Warning icon
                Image.asset(
                  'assets/profil/8.png',
                  width: context.responsive.wp(21.3),
                  height: context.responsive.wp(21.3),
                ),
                SizedBox(height: context.responsive.hp(2.5)),
                // Title
                Text(
                  '¿Seguro que quieres\neliminar tu cuenta?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: const Color(0xFF2B475C),
                    fontSize: context.responsive.sp(20),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: context.responsive.hp(1.9)),
                // Description
                Text(
                  'Al eliminar tu cuenta, perderás la experiencia de delivery Pico de Gallo y ya no podrás acumular Gallos.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: const Color(0xFF6B6B6B),
                    fontSize: context.responsive.sp(14),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w400,
                  ),
                ),
                SizedBox(height: context.responsive.hp(3.8)),
                // Confirmar button
                SizedBox(
                  width: double.infinity,
                  height: AppSizes.buttonHeight(context),
                  child: ElevatedButton(
                    onPressed: () async {
                      Navigator.of(dialogContext).pop();
                      // Show loading indicator
                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (ctx) => const Center(
                          child: CircularProgressIndicator(color: Color(0xFF6B9B87)),
                        ),
                      );
                      // Delete account
                      final result = await _authService.deleteAccount();
                      // Hide loading
                      if (mounted) Navigator.of(context).pop();

                      if (result['success'] == true) {
                        // Navigate to login page
                        if (mounted) {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(builder: (context) => const LoginPage()),
                            (route) => false,
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(result['message'] ?? 'Cuenta eliminada'),
                              backgroundColor: const Color(0xFF6B9B87),
                            ),
                          );
                        }
                      } else {
                        // Show error
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(result['message'] ?? 'Error al eliminar cuenta'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6B9B87),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(context.responsive.wp(6.7)),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'Confirmar',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: context.responsive.sp(16),
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: context.responsive.hp(1.9)),
                // Cancelar button
                SizedBox(
                  width: double.infinity,
                  height: AppSizes.buttonHeight(context),
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.of(dialogContext).pop();
                    },
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: const Color(0xFF6B9B87),
                        width: context.responsive.wp(0.5),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(context.responsive.wp(6.7)),
                      ),
                    ),
                    child: Text(
                      'Cancelar',
                      style: TextStyle(
                        color: const Color(0xFF6B9B87),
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
        );
      },
    );
  }
}
