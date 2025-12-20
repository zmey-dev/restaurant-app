import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../utils/responsive_utils.dart';

class LandingPage extends StatefulWidget {
  @override
  _LandingPageState createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  @override
  void initState() {
    super.initState();
    _checkAuthAndNavigate();
  }

  Future<void> _checkAuthAndNavigate() async {
    // Wait for splash screen display
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    try {
      // Check if user is already logged in with timeout
      User? currentUser;
      try {
        currentUser = FirebaseAuth.instance.currentUser;
      } catch (e) {
        print('⚠️ Error checking auth state: $e');
        currentUser = null;
      }

      if (!mounted) return;

      if (currentUser != null) {
        // User is logged in, go directly to home
        print('✅ Usuario ya autenticado: ${currentUser.email}');
        Navigator.pushReplacementNamed(context, '/home');
      } else {
        // User is not logged in, go to login page
        print('🔵 No hay sesión activa, redirigiendo a login');
        Navigator.pushReplacementNamed(context, '/login');
      }
    } catch (e) {
      print('❌ Error in navigation: $e');
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/login');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // White background matching native splash
      body: Stack(
        children: [
          // Background image with error handling
          Positioned.fill(
            child: Image.asset(
              'assets/background.png',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                // If background image fails, show white color
                return Container(color: Colors.white);
              },
            ),
          ),
          // Centered logo
          Center(
            child: Image.asset(
              'assets/logo1.png',
              width: context.responsive.wp(35),
              height: context.responsive.hp(18),
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                // If logo fails, show placeholder
                return Icon(
                  Icons.restaurant,
                  size: 100,
                  color: const Color(0xFF5E8A75),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class LogInPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Log In')),
      body: Center(
        child: Text('LogIn Page'),
      ),
    );
  }
}
