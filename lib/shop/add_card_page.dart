import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/responsive_utils.dart';
import '../widgets/custom_back_button.dart';

class AddCardPage extends StatefulWidget {
  const AddCardPage({super.key});

  @override
  State<AddCardPage> createState() => _AddCardPageState();
}

class _AddCardPageState extends State<AddCardPage> {
  final _formKey = GlobalKey<FormState>();
  final _cardNameController = TextEditingController();
  final _cardNumberController = TextEditingController();
  final _expiryDateController = TextEditingController();
  final _cvvController = TextEditingController();

  bool _isCardNameFilled = false;
  bool _isCardNumberFilled = false;
  bool _isExpiryDateFilled = false;
  bool _isCvvFilled = false;
  bool _saveForFuture = false;

  @override
  void initState() {
    super.initState();
    _cardNameController.addListener(_updateCardNameStatus);
    _cardNumberController.addListener(_updateCardNumberStatus);
    _expiryDateController.addListener(_updateExpiryDateStatus);
    _cvvController.addListener(_updateCvvStatus);
  }

  void _updateCardNameStatus() {
    setState(() {
      _isCardNameFilled = _cardNameController.text.isNotEmpty;
    });
  }

  void _updateCardNumberStatus() {
    setState(() {
      _isCardNumberFilled = _cardNumberController.text.length >= 16;
    });
  }

  void _updateExpiryDateStatus() {
    setState(() {
      _isExpiryDateFilled = _expiryDateController.text.length >= 5;
    });
  }

  void _updateCvvStatus() {
    setState(() {
      _isCvvFilled = _cvvController.text.length >= 3;
    });
  }

  bool get _allFieldsFilled =>
      _isCardNameFilled &&
      _isCardNumberFilled &&
      _isExpiryDateFilled &&
      _isCvvFilled;

  @override
  void dispose() {
    _cardNameController.dispose();
    _cardNumberController.dispose();
    _expiryDateController.dispose();
    _cvvController.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: EdgeInsets.all(context.responsive.wp(4.3)),
              child: Row(
                children: [
                  CustomBackButton(
                    backgroundColor: Colors.white.withOpacity(0.2),
                  ),
                  SizedBox(width: context.responsive.wp(4.3)),
                  Text(
                    'Agrega tu tarjeta',
                    style: TextStyle(
                      fontSize: context.responsive.sp(20),
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2D3748),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: context.responsive.wp(6.4)),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: context.responsive.hp(2)),
                      Text(
                        'Información de tarjeta',
                        style: TextStyle(
                          fontSize: context.responsive.sp(16),
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF2D3748),
                        ),
                      ),
                      SizedBox(height: context.responsive.hp(2.5)),

                      // Nombre en la tarjeta
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildInputField(
                            controller: _cardNameController,
                            hintText: 'Nombre en la tarjeta',
                            isFilled: _isCardNameFilled,
                            filledText: _cardNameController.text,
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                  RegExp(r'[a-zA-Z\s]')),
                            ],
                          ),
                          if (_isCardNameFilled)
                            Padding(
                              padding: EdgeInsets.only(left: context.responsive.wp(4.3), top: context.responsive.hp(0.5)),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.check_circle,
                                    color: const Color(0xFF5A7D6E),
                                    size: AppSizes.iconSmall(context),
                                  ),
                                  SizedBox(width: context.responsive.wp(1.6)),
                                  Text(
                                    'Listo',
                                    style: TextStyle(
                                      fontSize: context.responsive.sp(12),
                                      color: const Color(0xFF5A7D6E),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      SizedBox(height: context.responsive.hp(2)),

                      // Número de tarjeta
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildCardNumberField(),
                          if (_isCardNumberFilled)
                            const Padding(
                              padding: EdgeInsets.only(left: 16, top: 4),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.check_circle,
                                    color: Color(0xFF5A7D6E),
                                    size: 16,
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    'Listo',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF5A7D6E),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Vence el MM/YY y CVV
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildInputField(
                                  controller: _expiryDateController,
                                  hintText: 'Vence el MM/YY',
                                  isFilled: _isExpiryDateFilled,
                                  filledText: _expiryDateController.text,
                                  maxLength: 5,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    _ExpiryDateFormatter(),
                                  ],
                                ),
                                if (_isExpiryDateFilled)
                                  const Padding(
                                    padding: EdgeInsets.only(left: 16, top: 4),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.check_circle,
                                          color: Color(0xFF5A7D6E),
                                          size: 16,
                                        ),
                                        SizedBox(width: 6),
                                        Text(
                                          'Listo',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF5A7D6E),
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildCvvField(),
                                if (_isCvvFilled)
                                  const Padding(
                                    padding: EdgeInsets.only(left: 16, top: 4),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.check_circle,
                                          color: Color(0xFF5A7D6E),
                                          size: 16,
                                        ),
                                        SizedBox(width: 6),
                                        Text(
                                          'Listo',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF5A7D6E),
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      // Guardar información para pagos futuros
                      if (_allFieldsFilled) ...[
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            SizedBox(
                              width: 24,
                              height: 24,
                              child: Checkbox(
                                value: _saveForFuture,
                                onChanged: (value) {
                                  setState(() {
                                    _saveForFuture = value ?? false;
                                  });
                                },
                                activeColor: const Color(0xFF5A7D6E),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Text(
                                'Guardar información para pagos futuros',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF2D3748),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],

                      const SizedBox(height: 32),

                      // Botón Agregar tarjeta
                      SizedBox(
                        width: double.infinity,
                        height: AppSizes.buttonHeight(context),
                        child: ElevatedButton(
                          onPressed: _allFieldsFilled
                              ? () {
                                  // Guardar tarjeta y volver
                                  Navigator.pop(context, {
                                    'cardName': _cardNameController.text,
                                    'cardNumber': _cardNumberController.text,
                                    'expiryDate': _expiryDateController.text,
                                    'cvv': _cvvController.text,
                                    'saveForFuture': _saveForFuture,
                                  });
                                }
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF5A7D6E),
                            disabledBackgroundColor: const Color(0xFF5A7D6E)
                                .withOpacity(0.5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28),
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            'Agregar tarjeta',
                            style: TextStyle(
                              fontSize: context.responsive.sp(16),
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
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

  Widget _buildInputField({
    required TextEditingController controller,
    required String hintText,
    required bool isFilled,
    required String filledText,
    int? maxLength,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FAFC),
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        style: TextStyle(
          fontSize: 16,
          color: isFilled ? const Color(0xFF2D3748) : const Color(0xFF718096),
          fontWeight: isFilled ? FontWeight.w500 : FontWeight.normal,
        ),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: const TextStyle(
            fontSize: 16,
            color: Color(0xFFA0AEC0),
            fontWeight: FontWeight.normal,
          ),
          border: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.zero,
          counterText: '',
        ),
        maxLength: maxLength,
      ),
    );
  }

  Widget _buildCardNumberField() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FAFC),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextFormField(
              controller: _cardNumberController,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(16),
                _CardNumberFormatter(),
              ],
              style: TextStyle(
                fontSize: 16,
                color: _isCardNumberFilled
                    ? const Color(0xFF2D3748)
                    : const Color(0xFF718096),
                fontWeight:
                    _isCardNumberFilled ? FontWeight.w500 : FontWeight.normal,
                letterSpacing: _isCardNumberFilled ? 1.5 : 0,
              ),
              decoration: const InputDecoration(
                hintText: 'Número de tarjeta',
                hintStyle: TextStyle(
                  fontSize: 16,
                  color: Color(0xFFA0AEC0),
                  fontWeight: FontWeight.normal,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          Row(
            children: [
              Image.asset(
                'assets/map/97.png',
                width: 32,
                height: 20,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: 8),
              Image.asset(
                'assets/map/98.png',
                width: 32,
                height: 20,
                fit: BoxFit.contain,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCvvField() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FAFC),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextFormField(
              controller: _cvvController,
              keyboardType: TextInputType.number,
              obscureText: true,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(3),
              ],
              style: TextStyle(
                fontSize: 16,
                color: _isCvvFilled
                    ? const Color(0xFF2D3748)
                    : const Color(0xFF718096),
                fontWeight: _isCvvFilled ? FontWeight.w500 : FontWeight.normal,
                letterSpacing: 2,
              ),
              decoration: const InputDecoration(
                hintText: 'CVV',
                hintStyle: TextStyle(
                  fontSize: 16,
                  color: Color(0xFFA0AEC0),
                  fontWeight: FontWeight.normal,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          Image.asset(
            'assets/map/96.png',
            width: 24,
            height: 24,
            fit: BoxFit.contain,
          ),
        ],
      ),
    );
  }
}

class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String text = newValue.text.replaceAll(' ', '');
    String formatted = '';

    for (int i = 0; i < text.length; i++) {
      if (i > 0 && i % 4 == 0) {
        formatted += ' ';
      }
      formatted += text[i];
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class _ExpiryDateFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String text = newValue.text.replaceAll('/', '');

    if (text.length >= 2) {
      text = '${text.substring(0, 2)}/${text.substring(2)}';
    }

    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}