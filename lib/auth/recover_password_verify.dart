import 'package:flutter/material.dart';
import '../widgets/custom_back_button.dart';
import 'package:flutter/services.dart';
import 'recover_password_reset.dart';
import '../utils/responsive_utils.dart';
import '../services/password_reset_service.dart';

class RecoverPassword1Page extends StatefulWidget {
  final String email;

  const RecoverPassword1Page({
    super.key,
    required this.email,
  });

  @override
  State<RecoverPassword1Page> createState() => _RecoverPassword1PageState();
}

class _RecoverPassword1PageState extends State<RecoverPassword1Page> {
  final List<TextEditingController> _controllers = List.generate(
    4,
    (index) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(
    4,
    (index) => FocusNode(),
  );
  final PasswordResetService _passwordResetService = PasswordResetService();
  bool _isLoading = false;

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _onCodeChanged(String value, int index) {
    if (value.isNotEmpty && index < 3) {
      _focusNodes[index + 1].requestFocus();
    }
  }

  void _onBackspace(String value, int index) {
    if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
  }

  String _getEnteredCode() {
    return _controllers.map((controller) => controller.text).join();
  }

  Future<void> _handleVerifyCode() async {
    final code = _getEnteredCode();

    if (code.length != 4) {
      _showMessage('Por favor, ingresa el código de 4 dígitos', isError: true);
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final result = await _passwordResetService.verifyCode(widget.email, code);

      setState(() {
        _isLoading = false;
      });

      if (result['success']) {
        // Navigate to password reset page
        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => RecoverPassword2Page(email: widget.email),
            ),
          );
        }
      } else {
        _showMessage(result['message'], isError: true);
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showMessage('Error al verificar el código', isError: true);
    }
  }

  Future<void> _handleResendCode() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final result = await _passwordResetService.resendVerificationCode(widget.email);

      setState(() {
        _isLoading = false;
      });

      if (result['success']) {
        _showMessage('Código reenviado correctamente', isError: false);
        // Clear existing code inputs
        for (var controller in _controllers) {
          controller.clear();
        }
        _focusNodes[0].requestFocus();
      } else {
        _showMessage(result['message'], isError: true);
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showMessage('Error al reenviar el código', isError: true);
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : const Color(0xFF5E8A75),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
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
                'Verifica tu\nidentidad',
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
                'Hemos enviado un código de 4 dígitos a tu\ncorreo electrónico. Escríbelo aquí para\nconfirmar que esta cuenta es tuya.',
                style: TextStyle(
                  color: Color(0xFF4E4D4D),
                  fontSize: 14,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w400,
                  height: 1.43,
                ),
              ),
              SizedBox(height: context.responsive.hp(4.5)),
              // Code input boxes
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(4, (index) {
                  return Container(
                    margin: EdgeInsets.symmetric(
                      horizontal: context.responsive.wp(2),
                    ),
                    width: context.responsive.wp(13),
                    height: context.responsive.wp(18),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF6F6F6),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: TextField(
                      controller: _controllers[index],
                      focusNode: _focusNodes[index],
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      maxLength: 1,
                      style: const TextStyle(
                        color: Color(0xFF2B475C),
                        fontSize: 32,
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: const InputDecoration(
                        counterText: '',
                        border: InputBorder.none,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      onChanged: (value) {
                        _onCodeChanged(value, index);
                        if (value.isEmpty) {
                          _onBackspace(value, index);
                        }
                      },
                    ),
                  );
                }),
              ),
              SizedBox(height: context.responsive.hp(2.8)),
              // Resend code text
              Center(
                child: GestureDetector(
                  onTap: _isLoading ? null : _handleResendCode,
                  child: RichText(
                    text: TextSpan(
                      style: const TextStyle(
                        color: Color(0xFF4E4D4D),
                        fontSize: 14,
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w400,
                      ),
                      children: [
                        const TextSpan(text: '¿No recibiste el código? '),
                        TextSpan(
                          text: 'Reenviar código.',
                          style: TextStyle(
                            color: _isLoading
                                ? const Color(0xFF5E8A75).withOpacity(0.5)
                                : const Color(0xFF5E8A75),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: context.responsive.hp(3.5)),
              // Verify Button
              SizedBox(
                width: double.infinity,
                height: AppSizes.buttonHeight(context),
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleVerifyCode,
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
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text(
                          'Verificar',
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
