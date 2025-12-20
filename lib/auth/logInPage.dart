import 'package:flutter/material.dart';
import 'register.dart';
import 'recoverPassword.dart';
import '../services/auth_service.dart';
import '../utils/responsive_utils.dart';

void main() {
  runApp(const FigmaToCodeApp());
}

class FigmaToCodeApp extends StatelessWidget {
  const FigmaToCodeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color.fromARGB(255, 18, 32, 47),
      ),
      home: const LoginPage(),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final AuthService _authService = AuthService();
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    // Validate inputs
    if (_emailController.text.trim().isEmpty) {
      _showErrorDialog('Por favor ingresa tu correo electrónico');
      return;
    }

    if (_passwordController.text.isEmpty) {
      _showErrorDialog('Por favor ingresa tu contraseña');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // Call Firebase authentication
    final result = await _authService.signInWithEmailAndPassword(
      email: _emailController.text,
      password: _passwordController.text,
    );

    setState(() {
      _isLoading = false;
    });

    if (result['success']) {
      // Navigate directly to home page
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/home');
      }
    } else {
      // Show error message
      _showErrorDialog(result['message']);
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'Error',
          style: TextStyle(
            color: Color(0xFF2B475C),
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          message,
          style: const TextStyle(
            color: Color(0xFF4E4D4D),
            fontFamily: 'Poppins',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Aceptar',
              style: TextStyle(
                color: Color(0xFF5E8A75),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(height: context.responsive.hp(8)),
                  // Logo
                  Container(
                    width: context.responsive.wp(29),
                    height: context.responsive.wp(29),
                    decoration: const BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage("assets/logo.png"),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  SizedBox(height: context.responsive.hp(6)),
                  // Title
                  const Text(
                    '¡Bienvenido a Pico de Gallo!',
                    style: TextStyle(
                      color: Color(0xFF2B475C),
                      fontSize: 24,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w700,
                      letterSpacing: -1.44,
                    ),
                  ),
                  SizedBox(height: context.responsive.hp(1.5)),
                  // Subtitle
                  const Text(
                    'Tus burritos, bowls y tacos favoritos,\nahora listos como te gusta, fácil y rápido.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF4E4D4D),
                      fontSize: 14,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w400,
                      height: 1.43,
                    ),
                  ),
                  SizedBox(height: context.responsive.hp(4.5)),
                  // Email TextField
                  Container(
                    height: AppSizes.inputHeight(context),
                    decoration: ShapeDecoration(
                      color: const Color(0xFFF6F6F6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    child: TextField(
                      controller: _emailController,
                      decoration: const InputDecoration(
                        hintText: 'Correo electrónico',
                        hintStyle: TextStyle(
                          color: Color(0xFF9D9D9D),
                          fontSize: 14,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w400,
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 19,
                          vertical: 15,
                        ),
                      ),
                      style: const TextStyle(
                        color: Color(0xFF2B475C),
                        fontSize: 14,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),
                  SizedBox(height: context.responsive.hp(2)),
                  // Password TextField
                  Container(
                    height: AppSizes.inputHeight(context),
                    decoration: ShapeDecoration(
                      color: const Color(0xFFF6F6F6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    child: TextField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        hintText: 'Contraseña',
                        hintStyle: const TextStyle(
                          color: Color(0xFF9D9D9D),
                          fontSize: 14,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w400,
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 19,
                          vertical: 15,
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword ? Icons.visibility_off : Icons.visibility,
                            color: const Color(0xFF9D9D9D),
                            size: AppSizes.iconLarge(context),
                          ),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                      ),
                      style: const TextStyle(
                        color: Color(0xFF2B475C),
                        fontSize: 14,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),
                  SizedBox(height: context.responsive.hp(2.5)),
                  // Login Button
                  SizedBox(
                    width: double.infinity,
                    height: AppSizes.buttonHeight(context),
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _handleLogin,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF5E8A75),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                        elevation: 0,
                      ),
                      child: _isLoading
                          ? SizedBox(
                              width: AppSizes.iconMedium(context),
                              height: AppSizes.iconMedium(context),
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Text(
                              'Acceder',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w600,
                                letterSpacing: -0.80,
                              ),
                            ),
                    ),
                  ),
                  SizedBox(height: context.responsive.hp(2)),
                  // Forgot Password
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const RecoverPasswordPage(),
                        ),
                      );
                    },
                    child: const Text(
                      '¿Olvidaste tu contraseña?',
                      style: TextStyle(
                        color: Color(0xFF2B475C),
                        fontSize: 14,
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  SizedBox(height: context.responsive.hp(2.5)),
                  // Divider line
                  Container(
                    height: 3,
                    color: const Color(0xFFE0E0E0),
                    margin: const EdgeInsets.only(top: 17, bottom: 20),
                  ),
                  // Register Button
                  SizedBox(
                    width: double.infinity,
                    height: AppSizes.buttonHeight(context),
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const RegisterPage(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2B475C),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Regístrate',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.80,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: context.responsive.hp(3)),
                  // Kitchen Staff Access
                  TextButton.icon(
                    onPressed: () {
                      Navigator.pushNamed(context, '/kitchen-login');
                    },
                    icon: const Icon(
                      Icons.restaurant,
                      size: 18,
                      color: Color(0xFF9D9D9D),
                    ),
                    label: const Text(
                      'Kitchen Staff Access',
                      style: TextStyle(
                        color: Color(0xFF9D9D9D),
                        fontSize: 13,
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  SizedBox(height: context.responsive.hp(1)),
                  // Admin Access
                  TextButton.icon(
                    onPressed: () {
                      Navigator.pushNamed(context, '/admin-login');
                    },
                    icon: const Icon(
                      Icons.admin_panel_settings,
                      size: 18,
                      color: Color(0xFF9D9D9D),
                    ),
                    label: const Text(
                      'Admin Access',
                      style: TextStyle(
                        color: Color(0xFF9D9D9D),
                        fontSize: 13,
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  SizedBox(height: context.responsive.hp(3)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
