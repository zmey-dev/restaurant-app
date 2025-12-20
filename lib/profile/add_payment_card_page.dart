import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../widgets/custom_back_button.dart';
import '../utils/responsive_utils.dart';
import '../services/user_service.dart';

class AddPaymentCardPage extends StatefulWidget {
  const AddPaymentCardPage({super.key});

  @override
  State<AddPaymentCardPage> createState() => _AddPaymentCardPageState();
}

class _AddPaymentCardPageState extends State<AddPaymentCardPage> {
  final TextEditingController _cardNumberController = TextEditingController();
  final TextEditingController _holderNameController = TextEditingController();
  final TextEditingController _expiryController = TextEditingController();
  final TextEditingController _cvvController = TextEditingController();
  final UserService _userService = UserService();

  bool _isLoading = false;
  String _cardType = 'visa';
  bool _setAsDefault = false;

  @override
  void dispose() {
    _cardNumberController.dispose();
    _holderNameController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  String _detectCardType(String cardNumber) {
    final cleanNumber = cardNumber.replaceAll(' ', '');
    if (cleanNumber.startsWith('4')) {
      return 'visa';
    } else if (cleanNumber.startsWith('5') || cleanNumber.startsWith('2')) {
      return 'mastercard';
    } else if (cleanNumber.startsWith('34') || cleanNumber.startsWith('37')) {
      return 'amex';
    } else if (cleanNumber.startsWith('3')) {
      // Other cards starting with 3 (like Diners Club, JCB)
      return 'visa'; // Default to visa for unsupported types
    }
    return 'visa';
  }

  String _formatCardNumber(String value) {
    final cleanValue = value.replaceAll(' ', '');
    final buffer = StringBuffer();
    for (int i = 0; i < cleanValue.length; i++) {
      if (i > 0 && i % 4 == 0) {
        buffer.write(' ');
      }
      buffer.write(cleanValue[i]);
    }
    return buffer.toString();
  }

  String _formatExpiry(String value) {
    final cleanValue = value.replaceAll('/', '');
    if (cleanValue.length >= 2) {
      return '${cleanValue.substring(0, 2)}/${cleanValue.substring(2)}';
    }
    return cleanValue;
  }

  bool _validateInputs() {
    final cardNumber = _cardNumberController.text.replaceAll(' ', '');
    final holderName = _holderNameController.text.trim();
    final expiry = _expiryController.text;
    final cvv = _cvvController.text;

    if (cardNumber.length < 15 || cardNumber.length > 16) {
      _showError('Por favor ingresa un número de tarjeta válido');
      return false;
    }

    if (holderName.isEmpty) {
      _showError('Por favor ingresa el nombre del titular');
      return false;
    }

    if (expiry.length != 5 || !expiry.contains('/')) {
      _showError('Por favor ingresa una fecha de expiración válida (MM/YY)');
      return false;
    }

    // Validate expiry date
    final parts = expiry.split('/');
    final month = int.tryParse(parts[0]) ?? 0;
    final year = int.tryParse(parts[1]) ?? 0;
    if (month < 1 || month > 12) {
      _showError('Mes inválido en la fecha de expiración');
      return false;
    }
    final currentYear = DateTime.now().year % 100;
    final currentMonth = DateTime.now().month;
    if (year < currentYear || (year == currentYear && month < currentMonth)) {
      _showError('La tarjeta ha expirado');
      return false;
    }

    if (cvv.length < 3 || cvv.length > 4) {
      _showError('Por favor ingresa un CVV válido');
      return false;
    }

    return true;
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  Future<void> _saveCard() async {
    if (!_validateInputs()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final cardNumber = _cardNumberController.text.replaceAll(' ', '');

      await _userService.addPaymentCard(
        cardNumber: cardNumber,
        holderName: _holderNameController.text.trim(),
        expiryDate: _expiryController.text,
        cardType: _cardType,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tarjeta agregada exitosamente'),
            backgroundColor: Color(0xFF5E8A75),
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        _showError('Error al guardar la tarjeta: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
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
          'Agregar tarjeta',
          style: TextStyle(
            color: const Color(0xFF2B475C),
            fontSize: context.responsive.sp(20),
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(context.responsive.wp(5.3)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Card Preview
              Container(
                width: double.infinity,
                height: context.responsive.hp(22),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: _cardType == 'visa'
                        ? [const Color(0xFF1A1F71), const Color(0xFF5E8A75)]
                        : _cardType == 'mastercard'
                            ? [const Color(0xFFEB001B), const Color(0xFFF79E1B)]
                            : [const Color(0xFF006FCF), const Color(0xFF00A1E0)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                padding: EdgeInsets.all(context.responsive.wp(5)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Card type logo
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _cardType.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Icon(
                          Icons.credit_card,
                          color: Colors.white,
                          size: 32,
                        ),
                      ],
                    ),
                    // Card number
                    Text(
                      _cardNumberController.text.isEmpty
                          ? '**** **** **** ****'
                          : _cardNumberController.text,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w500,
                        letterSpacing: 2,
                      ),
                    ),
                    // Holder name and expiry
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'TITULAR',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.7),
                                fontSize: 10,
                                fontFamily: 'Poppins',
                              ),
                            ),
                            Text(
                              _holderNameController.text.isEmpty
                                  ? 'NOMBRE COMPLETO'
                                  : _holderNameController.text.toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'EXPIRA',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.7),
                                fontSize: 10,
                                fontFamily: 'Poppins',
                              ),
                            ),
                            Text(
                              _expiryController.text.isEmpty
                                  ? 'MM/YY'
                                  : _expiryController.text,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              SizedBox(height: context.responsive.hp(4)),

              // Card Number Field
              Text(
                'Número de tarjeta',
                style: TextStyle(
                  color: const Color(0xFF2B475C),
                  fontSize: context.responsive.sp(14),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: context.responsive.hp(1)),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TextField(
                  controller: _cardNumberController,
                  keyboardType: TextInputType.number,
                  maxLength: 19,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(16),
                  ],
                  onChanged: (value) {
                    final formatted = _formatCardNumber(value);
                    if (formatted != _cardNumberController.text) {
                      _cardNumberController.value = TextEditingValue(
                        text: formatted,
                        selection: TextSelection.collapsed(offset: formatted.length),
                      );
                    }
                    setState(() {
                      _cardType = _detectCardType(value);
                    });
                  },
                  style: TextStyle(
                    color: const Color(0xFF2B475C),
                    fontSize: context.responsive.sp(16),
                    fontFamily: 'Poppins',
                    letterSpacing: 2,
                  ),
                  decoration: InputDecoration(
                    hintText: '0000 0000 0000 0000',
                    hintStyle: TextStyle(
                      color: const Color(0xFFBDBDBD),
                      fontSize: context.responsive.sp(16),
                      fontFamily: 'Poppins',
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.all(context.responsive.wp(4)),
                    counterText: '',
                    suffixIcon: Icon(
                      Icons.credit_card,
                      color: const Color(0xFF5E8A75),
                      size: context.responsive.wp(6),
                    ),
                  ),
                ),
              ),

              SizedBox(height: context.responsive.hp(2.5)),

              // Cardholder Name
              Text(
                'Nombre del titular',
                style: TextStyle(
                  color: const Color(0xFF2B475C),
                  fontSize: context.responsive.sp(14),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: context.responsive.hp(1)),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TextField(
                  controller: _holderNameController,
                  textCapitalization: TextCapitalization.characters,
                  onChanged: (_) => setState(() {}),
                  style: TextStyle(
                    color: const Color(0xFF2B475C),
                    fontSize: context.responsive.sp(16),
                    fontFamily: 'Poppins',
                  ),
                  decoration: InputDecoration(
                    hintText: 'NOMBRE COMO APARECE EN LA TARJETA',
                    hintStyle: TextStyle(
                      color: const Color(0xFFBDBDBD),
                      fontSize: context.responsive.sp(14),
                      fontFamily: 'Poppins',
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.all(context.responsive.wp(4)),
                  ),
                ),
              ),

              SizedBox(height: context.responsive.hp(2.5)),

              // Expiry and CVV Row
              Row(
                children: [
                  // Expiry Date
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Fecha de expiración',
                          style: TextStyle(
                            color: const Color(0xFF2B475C),
                            fontSize: context.responsive.sp(14),
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: context.responsive.hp(1)),
                        Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F5F5),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: TextField(
                            controller: _expiryController,
                            keyboardType: TextInputType.number,
                            maxLength: 5,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(4),
                            ],
                            onChanged: (value) {
                              final formatted = _formatExpiry(value);
                              if (formatted != _expiryController.text) {
                                _expiryController.value = TextEditingValue(
                                  text: formatted,
                                  selection: TextSelection.collapsed(offset: formatted.length),
                                );
                              }
                              setState(() {});
                            },
                            style: TextStyle(
                              color: const Color(0xFF2B475C),
                              fontSize: context.responsive.sp(16),
                              fontFamily: 'Poppins',
                            ),
                            decoration: InputDecoration(
                              hintText: 'MM/YY',
                              hintStyle: TextStyle(
                                color: const Color(0xFFBDBDBD),
                                fontSize: context.responsive.sp(16),
                                fontFamily: 'Poppins',
                              ),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.all(context.responsive.wp(4)),
                              counterText: '',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: context.responsive.wp(4)),
                  // CVV
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CVV',
                          style: TextStyle(
                            color: const Color(0xFF2B475C),
                            fontSize: context.responsive.sp(14),
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: context.responsive.hp(1)),
                        Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F5F5),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: TextField(
                            controller: _cvvController,
                            keyboardType: TextInputType.number,
                            obscureText: true,
                            maxLength: 4,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(4),
                            ],
                            style: TextStyle(
                              color: const Color(0xFF2B475C),
                              fontSize: context.responsive.sp(16),
                              fontFamily: 'Poppins',
                            ),
                            decoration: InputDecoration(
                              hintText: '***',
                              hintStyle: TextStyle(
                                color: const Color(0xFFBDBDBD),
                                fontSize: context.responsive.sp(16),
                                fontFamily: 'Poppins',
                              ),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.all(context.responsive.wp(4)),
                              counterText: '',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              SizedBox(height: context.responsive.hp(2.5)),

              // Set as default checkbox
              Row(
                children: [
                  Checkbox(
                    value: _setAsDefault,
                    onChanged: (value) {
                      setState(() {
                        _setAsDefault = value ?? false;
                      });
                    },
                    activeColor: const Color(0xFF5E8A75),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  Text(
                    'Establecer como tarjeta predeterminada',
                    style: TextStyle(
                      color: const Color(0xFF2B475C),
                      fontSize: context.responsive.sp(14),
                      fontFamily: 'Poppins',
                    ),
                  ),
                ],
              ),

              SizedBox(height: context.responsive.hp(4)),

              // Save Button
              SizedBox(
                width: double.infinity,
                height: AppSizes.buttonHeight(context),
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveCard,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF5E8A75),
                    disabledBackgroundColor: const Color(0xFFE0E0E0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 0,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          'Guardar tarjeta',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: context.responsive.sp(16),
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),

              SizedBox(height: context.responsive.hp(2)),

              // Security note
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.lock_outline,
                    color: const Color(0xFF757575),
                    size: context.responsive.wp(4),
                  ),
                  SizedBox(width: context.responsive.wp(2)),
                  Text(
                    'Tus datos están protegidos',
                    style: TextStyle(
                      color: const Color(0xFF757575),
                      fontSize: context.responsive.sp(12),
                      fontFamily: 'Poppins',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
