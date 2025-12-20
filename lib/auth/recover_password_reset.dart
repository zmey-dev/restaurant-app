import 'package:flutter/material.dart';
import '../widgets/custom_back_button.dart';
import '../utils/responsive_utils.dart';

class RecoverPassword2Page extends StatefulWidget {
  final String email;

  const RecoverPassword2Page({
    super.key,
    required this.email,
  });

  @override
  State<RecoverPassword2Page> createState() => _RecoverPassword2PageState();
}

class _RecoverPassword2PageState extends State<RecoverPassword2Page> {
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _resetPassword() async {
    // Validate inputs
    final newPassword = _newPasswordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (newPassword.isEmpty || confirmPassword.isEmpty) {
      _showErrorDialog('Por favor, completa todos los campos.');
      return;
    }

    if (newPassword.length < 6) {
      _showErrorDialog('La contraseña debe tener al menos 6 caracteres.');
      return;
    }

    if (newPassword != confirmPassword) {
      _showErrorDialog('Las contraseñas no coinciden.');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      print('🔵 Attempting to reset password for: ${widget.email}');

      // TODO: Implement Cloud Functions for password reset
      // For now, show a message to the user
      setState(() {
        _isLoading = false;
      });

      _showErrorDialog(
        'La función de restablecimiento de contraseña está en desarrollo.\n\n'
        'Por favor, contacta al administrador o usa la opción de "Olvidé mi contraseña" en la pantalla de inicio de sesión.',
      );

      // Placeholder code for future implementation:
      // final result = await _passwordResetService.resetPasswordWithCloudFunction(
      //   widget.email,
      //   newPassword,
      // );
      //
      // if (result['success']) {
      //   Navigator.pushReplacement(
      //     context,
      //     MaterialPageRoute(
      //       builder: (context) => const RecoverPassword3Page(),
      //     ),
      //   );
      // }
    } catch (e) {
      print('❌ Exception during password reset: $e');
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      _showErrorDialog('Error al restablecer la contraseña. Inténtalo de nuevo.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: context.responsive.hp(2.5)),
              // Back button
              CustomBackButton(
                backgroundColor: Colors.white.withOpacity(0.2),
              ),
              SizedBox(height: context.responsive.hp(3.5)),
              // Title
              const Text(
                'Nueva\ncontraseña',
                style: TextStyle(
                  color: Color(0xFF2B475C),
                  fontSize: 32,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
              ),
              SizedBox(height: context.responsive.hp(1.8)),
              // Subtitle
              const Text(
                'Crea tu nueva contraseña y confírmala para\nrecuperar el acceso a tu cuenta.',
                style: TextStyle(
                  color: Color(0xFF4E4D4D),
                  fontSize: 14,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w400,
                  height: 1.43,
                ),
              ),
              SizedBox(height: context.responsive.hp(4)),
              // New Password TextField
              Container(
                height: AppSizes.inputHeight(context),
                decoration: ShapeDecoration(
                  color: const Color(0xFFF6F6F6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                child: TextField(
                  controller: _newPasswordController,
                  obscureText: _obscureNewPassword,
                  decoration: InputDecoration(
                    hintText: 'Nueva contraseña',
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
                    suffixIcon: Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: IconButton(
                        icon: Icon(
                          _obscureNewPassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: const Color(0xFF9D9D9D),
                          size: 22,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscureNewPassword = !_obscureNewPassword;
                          });
                        },
                      ),
                    ),
                  ),
                  style: const TextStyle(
                    color: Color(0xFF2B475C),
                    fontSize: 14,
                    fontFamily: 'Poppins',
                  ),
                ),
              ),
              SizedBox(height: context.responsive.hp(1.8)),
              // Confirm Password TextField
              Container(
                height: AppSizes.inputHeight(context),
                decoration: ShapeDecoration(
                  color: const Color(0xFFF6F6F6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                child: TextField(
                  controller: _confirmPasswordController,
                  obscureText: _obscureConfirmPassword,
                  decoration: InputDecoration(
                    hintText: 'Confirmar contraseña',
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
                    suffixIcon: Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: IconButton(
                        icon: Icon(
                          _obscureConfirmPassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: const Color(0xFF9D9D9D),
                          size: 22,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscureConfirmPassword = !_obscureConfirmPassword;
                          });
                        },
                      ),
                    ),
                  ),
                  style: const TextStyle(
                    color: Color(0xFF2B475C),
                    fontSize: 14,
                    fontFamily: 'Poppins',
                  ),
                ),
              ),
              SizedBox(height: context.responsive.hp(3.5)),
              // Reset Button
              SizedBox(
                width: double.infinity,
                height: AppSizes.buttonHeight(context),
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _resetPassword,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF5E8A75),
                    disabledBackgroundColor: const Color(0xFF5E8A75).withOpacity(0.6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    elevation: 0,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Restablecer',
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
            ],
          ),
        ),
      ),
    );
  }
}
