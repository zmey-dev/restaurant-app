import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import '../services/auth_service.dart';
import '../utils/responsive_utils.dart';
import '../widgets/custom_back_button.dart';
import '../profile/legal_info_page.dart';
import 'success_login.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _birthdayController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  final AuthService _authService = AuthService();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;
  String _selectedGender = 'Género';

  @override
  void dispose() {
    _nameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _birthdayController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    // Validate inputs
    if (_nameController.text.trim().isEmpty) {
      _showErrorDialog('Por favor ingresa tu nombre');
      return;
    }

    if (_lastNameController.text.trim().isEmpty) {
      _showErrorDialog('Por favor ingresa tu apellido');
      return;
    }

    if (_emailController.text.trim().isEmpty) {
      _showErrorDialog('Por favor ingresa tu correo electrónico');
      return;
    }

    if (_phoneController.text.trim().isEmpty) {
      _showErrorDialog('Por favor ingresa tu número de celular');
      return;
    }

    if (_birthdayController.text.isEmpty) {
      _showErrorDialog('Por favor selecciona tu fecha de nacimiento');
      return;
    }

    if (_selectedGender == 'Género') {
      _showErrorDialog('Por favor selecciona tu género');
      return;
    }

    if (_passwordController.text.length < 6) {
      _showErrorDialog('La contraseña debe tener al menos 6 caracteres');
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      _showErrorDialog('Las contraseñas no coinciden');
      return;
    }

    if (!mounted) return;

    setState(() {
      _isLoading = true;
    });

    print('📝 Registering user with:');
    print('   Email: ${_emailController.text}');
    print('   Name: ${_nameController.text} ${_lastNameController.text}');

    try {
      // Call Firebase authentication with timeout
      final result = await _authService.registerWithEmailAndPassword(
        email: _emailController.text,
        password: _passwordController.text,
        name: _nameController.text,
        lastName: _lastNameController.text,
        phone: _phoneController.text,
        birthday: _birthdayController.text,
        gender: _selectedGender,
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          return {
            'success': false,
            'message': 'Tiempo de espera agotado. Por favor intenta de nuevo.',
          };
        },
      );

      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      if (result['success']) {
        print('✅ Registration successful!');

        // Navigate to success page
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const SuccessLoginPage(),
          ),
        );
      } else {
        print('❌ Registration failed: ${result['message']}');
        _showErrorDialog(result['message']);
      }
    } catch (e) {
      print('❌ Registration error: $e');
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });
      _showErrorDialog('Error al registrar. Por favor intenta de nuevo.');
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
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: context.responsive.wp(8)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: context.responsive.hp(2.5)),
                // Back button
                CustomBackButton(
                  backgroundColor: Colors.white.withOpacity(0.2),
                ),
                SizedBox(height: context.responsive.hp(2.5)),
                // Title
                const Text(
                  'Regístrate',
                  style: TextStyle(
                    color: Color(0xFF2B475C),
                    fontSize: 28,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: context.responsive.hp(1)),
                // Subtitle
                const Text(
                  'Completa tus datos y empieza a ordenar\ntus platos favoritos en segundos.',
                  style: TextStyle(
                    color: Color(0xFF4E4D4D),
                    fontSize: 14,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w400,
                    height: 1.43,
                  ),
                ),
                SizedBox(height: context.responsive.hp(3.75)),
                // Name TextField
                _buildTextField(
                  controller: _nameController,
                  hintText: 'Nombre',
                ),
                SizedBox(height: context.responsive.hp(2)),
                // Last Name TextField
                _buildTextField(
                  controller: _lastNameController,
                  hintText: 'Apellido',
                ),
                SizedBox(height: context.responsive.hp(2)),
                // Email TextField
                _buildTextField(
                  controller: _emailController,
                  hintText: 'Correo electrónico',
                  keyboardType: TextInputType.emailAddress,
                ),
                SizedBox(height: context.responsive.hp(2)),
                // Phone TextField
                _buildTextField(
                  controller: _phoneController,
                  hintText: 'Celular',
                  keyboardType: TextInputType.phone,
                ),
                SizedBox(height: context.responsive.hp(2)),
                // Birthday and Gender Row
                Row(
                  children: [
                    // Birthday TextField
                    Expanded(
                      child: Container(
                        height: AppSizes.inputHeight(context),
                        decoration: ShapeDecoration(
                          color: const Color(0xFFF6F6F6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                        child: TextField(
                          controller: _birthdayController,
                          readOnly: true,
                          decoration: InputDecoration(
                            hintText: 'Cumpleaños',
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
                            suffixIcon: Icon(
                              Icons.calendar_today,
                              color: const Color(0xFF5E8A75),
                              size: AppSizes.iconMedium(context),
                            ),
                          ),
                          style: const TextStyle(
                            color: Color(0xFF2B475C),
                            fontSize: 14,
                            fontFamily: 'Poppins',
                          ),
                          onTap: () async {
                            final DateTime? picked = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime(1900),
                              lastDate: DateTime.now(),
                            );
                            if (picked != null) {
                              setState(() {
                                _birthdayController.text =
                                    '${picked.day}/${picked.month}/${picked.year}';
                              });
                            }
                          },
                        ),
                      ),
                    ),
                    SizedBox(width: context.responsive.wp(4)),
                    // Gender Dropdown
                    Expanded(
                      child: Container(
                        height: AppSizes.inputHeight(context),
                        decoration: ShapeDecoration(
                          color: const Color(0xFFF6F6F6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                        padding: EdgeInsets.symmetric(horizontal: context.responsive.wp(5)),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedGender,
                            isExpanded: true,
                            icon: Icon(
                              Icons.arrow_drop_down,
                              color: const Color(0xFF5E8A75),
                              size: AppSizes.iconMedium(context),
                            ),
                            style: const TextStyle(
                              color: Color(0xFF9D9D9D),
                              fontSize: 14,
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w400,
                            ),
                            items: ['Género', 'Masculino', 'Femenino', 'Otro']
                                .map((String value) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: Text(value),
                              );
                            }).toList(),
                            onChanged: (String? newValue) {
                              setState(() {
                                _selectedGender = newValue!;
                              });
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: context.responsive.hp(2)),
                // Password TextField
                _buildPasswordField(
                  controller: _passwordController,
                  hintText: 'Contraseña',
                  obscureText: _obscurePassword,
                  onToggleVisibility: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                ),
                SizedBox(height: context.responsive.hp(2)),
                // Confirm Password TextField
                _buildPasswordField(
                  controller: _confirmPasswordController,
                  hintText: 'Confirmar contraseña',
                  obscureText: _obscureConfirmPassword,
                  onToggleVisibility: () {
                    setState(() {
                      _obscureConfirmPassword = !_obscureConfirmPassword;
                    });
                  },
                ),
                SizedBox(height: context.responsive.hp(3.75)),
                // Register Button
                SizedBox(
                  width: double.infinity,
                  height: AppSizes.buttonHeight(context),
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleRegister,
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
                            'Comenzar',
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
                // Terms and Conditions
                Center(
                  child: RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: const TextStyle(
                        color: Color(0xFF4E4D4D),
                        fontSize: 12,
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w400,
                      ),
                      children: [
                        const TextSpan(text: 'Al registrarte aceptas nuestros '),
                        TextSpan(
                          text: 'términos y condiciones.',
                          style: const TextStyle(
                            color: Color(0xFF5E8A75),
                            fontWeight: FontWeight.w600,
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const LegalInfoPage(),
                                ),
                              );
                            },
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: context.responsive.hp(3.75)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    TextInputType? keyboardType,
  }) {
    return Builder(
      builder: (context) => Container(
        height: AppSizes.inputHeight(context),
        decoration: ShapeDecoration(
          color: const Color(0xFFF6F6F6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
        ),
        child: TextField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hintText,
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
          ),
          style: const TextStyle(
            color: Color(0xFF2B475C),
            fontSize: 14,
            fontFamily: 'Poppins',
          ),
        ),
      ),
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String hintText,
    required bool obscureText,
    required VoidCallback onToggleVisibility,
  }) {
    return Builder(
      builder: (context) => Container(
        height: AppSizes.inputHeight(context),
        decoration: ShapeDecoration(
          color: const Color(0xFFF6F6F6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
        ),
        child: TextField(
          controller: controller,
          obscureText: obscureText,
          decoration: InputDecoration(
            hintText: hintText,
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
                obscureText ? Icons.visibility_off : Icons.visibility,
                color: const Color(0xFF9D9D9D),
                size: AppSizes.iconMedium(context),
              ),
              onPressed: onToggleVisibility,
            ),
          ),
          style: const TextStyle(
            color: Color(0xFF2B475C),
            fontSize: 14,
            fontFamily: 'Poppins',
          ),
        ),
      ),
    );
  }
}
