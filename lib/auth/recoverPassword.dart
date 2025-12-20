import 'package:flutter/material.dart';
import '../widgets/custom_back_button.dart';
import '../utils/responsive_utils.dart';
import '../services/password_reset_service.dart';

class RecoverPasswordPage extends StatefulWidget {
  const RecoverPasswordPage({super.key});

  @override
  State<RecoverPasswordPage> createState() => _RecoverPasswordPageState();
}

class _RecoverPasswordPageState extends State<RecoverPasswordPage> {
  final TextEditingController _emailController = TextEditingController();
  final PasswordResetService _passwordResetService = PasswordResetService();
  bool _isLoading = false;
  bool _emailSent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleSendResetEmail() async {
    final email = _emailController.text.trim();

    if (email.isEmpty) {
      _showMessage('Por favor, ingresa tu correo electrónico', isError: true);
      return;
    }

    // Basic email validation
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      _showMessage('Por favor, ingresa un correo electrónico válido', isError: true);
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final result = await _passwordResetService.sendFirebasePasswordResetEmail(email);

      setState(() {
        _isLoading = false;
      });

      if (result['success']) {
        setState(() {
          _emailSent = true;
        });
      } else {
        _showMessage(result['message'], isError: true);
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showMessage('Error al procesar la solicitud', isError: true);
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontFamily: 'Poppins'),
        ),
        backgroundColor: isError ? const Color(0xFFE57373) : const Color(0xFF5E8A75),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: _emailSent ? _buildSuccessView(context) : _buildFormView(context),
        ),
      ),
    );
  }

  Widget _buildFormView(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: context.responsive.hp(2.5)),
        // Back button
        CustomBackButton(
          backgroundColor: Colors.white.withValues(alpha: 0.2),
        ),
        SizedBox(height: context.responsive.hp(3.5)),
        // Title
        const Text(
          'Recupera tu\ncontraseña',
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
          'Escribe tu correo electrónico y te\nenviaremos un enlace para restablecer\ntu contraseña.',
          style: TextStyle(
            color: Color(0xFF4E4D4D),
            fontSize: 14,
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w400,
            height: 1.43,
          ),
        ),
        SizedBox(height: context.responsive.hp(4)),
        // Email TextField with icon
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
            keyboardType: TextInputType.emailAddress,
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
              prefixIcon: Padding(
                padding: EdgeInsets.only(left: 15, right: 10),
                child: Icon(
                  Icons.email_outlined,
                  color: Color(0xFF9D9D9D),
                  size: 22,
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
        SizedBox(height: context.responsive.hp(2.8)),
        // Send Reset Link Button
        SizedBox(
          width: double.infinity,
          height: AppSizes.buttonHeight(context),
          child: ElevatedButton(
            onPressed: _isLoading ? null : _handleSendResetEmail,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF5E8A75),
              disabledBackgroundColor: const Color(0xFF5E8A75).withValues(alpha: 0.6),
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
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Text(
                    'Enviar enlace',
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
    );
  }

  Widget _buildSuccessView(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: context.responsive.hp(2.5)),
        // Back button
        CustomBackButton(
          backgroundColor: Colors.white.withValues(alpha: 0.2),
        ),
        SizedBox(height: context.responsive.hp(6)),
        // Success icon
        Center(
          child: Container(
            width: context.responsive.wp(28),
            height: context.responsive.wp(28),
            decoration: BoxDecoration(
              color: const Color(0xFF5E8A75).withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.mark_email_read_outlined,
              size: context.responsive.wp(14),
              color: const Color(0xFF5E8A75),
            ),
          ),
        ),
        SizedBox(height: context.responsive.hp(4)),
        // Success Title
        const Center(
          child: Text(
            '¡Correo enviado!',
            style: TextStyle(
              color: Color(0xFF2B475C),
              fontSize: 28,
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        SizedBox(height: context.responsive.hp(2)),
        // Success Message
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              'Hemos enviado un enlace de recuperación a:\n${_emailController.text.trim()}\n\nRevisa tu bandeja de entrada y sigue las instrucciones para restablecer tu contraseña.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF4E4D4D),
                fontSize: 14,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w400,
                height: 1.5,
              ),
            ),
          ),
        ),
        SizedBox(height: context.responsive.hp(2)),
        // Spam note
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF8E1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.info_outline,
                  size: 18,
                  color: Color(0xFFFF9800),
                ),
                SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'Si no ves el correo, revisa tu\ncarpeta de spam.',
                    style: TextStyle(
                      color: Color(0xFF5D4037),
                      fontSize: 12,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const Spacer(),
        // Back to login button
        SizedBox(
          width: double.infinity,
          height: AppSizes.buttonHeight(context),
          child: ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF5E8A75),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
              elevation: 0,
            ),
            child: const Text(
              'Volver al inicio',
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
        // Resend button
        Center(
          child: TextButton(
            onPressed: _isLoading
                ? null
                : () {
                    setState(() {
                      _emailSent = false;
                    });
                  },
            child: const Text(
              '¿No recibiste el correo? Intentar de nuevo',
              style: TextStyle(
                color: Color(0xFF5E8A75),
                fontSize: 14,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
        SizedBox(height: context.responsive.hp(4)),
      ],
    );
  }
}
