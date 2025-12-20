import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'payment_processing_page.dart';
import '../widgets/custom_back_button.dart';
import '../utils/responsive_utils.dart';
import '../models/order_item_model.dart';
import '../models/order_model.dart' as order_model;
import '../models/payment_card_model.dart';
import '../services/order_service.dart';
import '../services/wompi_payment_service.dart';
import '../services/user_service.dart';

class CardVerificationPage extends StatefulWidget {
  final String orderType;
  final List<OrderItem> cartItems;
  final double subtotal;
  final double tax;
  final double deliveryFee;
  final double totalAmount;
  final String? branchId;
  final String? tableNumber;
  final String? deliveryAddress;
  final PaymentCard? selectedCard;
  // Invoice information
  final bool requiresInvoice;
  final String? invoiceName;
  final String? invoiceDuiNit;
  final String? invoiceEmail;

  const CardVerificationPage({
    super.key,
    required this.orderType,
    required this.cartItems,
    required this.subtotal,
    this.tax = 0.0,
    required this.deliveryFee,
    required this.totalAmount,
    this.branchId,
    this.tableNumber,
    this.deliveryAddress,
    this.selectedCard,
    this.requiresInvoice = false,
    this.invoiceName,
    this.invoiceDuiNit,
    this.invoiceEmail,
  });

  @override
  State<CardVerificationPage> createState() => _CardVerificationPageState();
}

class _CardVerificationPageState extends State<CardVerificationPage> {
  final TextEditingController _cvvController = TextEditingController();
  final OrderService _orderService = OrderService();
  final WompiPaymentService _wompiService = WompiPaymentService();
  final UserService _userService = UserService();
  bool _isProcessing = false;

  @override
  void dispose() {
    _cvvController.dispose();
    super.dispose();
  }

  String _getOrderTypeForBackend() {
    switch (widget.orderType) {
      case 'PICKUP':
        return 'pickup';
      case 'EN LA MESA':
        return 'mesa';
      case 'DELIVERY':
      default:
        return 'delivery';
    }
  }

  // Parse expiry date from MM/YY format
  Map<String, int> _parseExpiryDate(String expiryDate) {
    final parts = expiryDate.split('/');
    if (parts.length != 2) {
      return {'month': 1, 'year': DateTime.now().year + 1};
    }
    int month = int.tryParse(parts[0]) ?? 1;
    int year = int.tryParse(parts[1]) ?? (DateTime.now().year % 100 + 1);
    // Convert 2-digit year to 4-digit
    if (year < 100) {
      year += 2000;
    }
    return {'month': month, 'year': year};
  }

  Future<void> _processPayment() async {
    if (_cvvController.text.length != 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor ingresa un CVV válido de 3 dígitos'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (widget.selectedCard == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No hay tarjeta de pago seleccionada'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      final userId = user?.uid ?? '';

      // Get user data for payment
      final userData = await _userService.getCurrentUserData();
      final userName = userData?.name ?? 'Customer';
      final userLastName = userData?.lastName ?? 'User';
      final userEmail = user?.email ?? userData?.email ?? 'customer@email.com';
      final userPhone = userData?.phone ?? '+503 0000 0000';

      // Use names from user data
      final firstName = userName.isNotEmpty ? userName : 'Customer';
      final lastName = userLastName.isNotEmpty ? userLastName : 'User';

      // Create the order first with pending payment status
      final order = order_model.Order(
        id: '',
        userId: userId,
        items: widget.cartItems,
        subtotal: widget.subtotal,
        tax: widget.tax,
        deliveryFee: widget.deliveryFee,
        totalAmount: widget.totalAmount,
        status: 'pending',
        orderType: _getOrderTypeForBackend(),
        branchId: widget.branchId,
        tableNumber: widget.tableNumber,
        deliveryAddress: widget.deliveryAddress,
        paymentStatus: 'processing',
        paymentMethod: 'card',
        requiresInvoice: widget.requiresInvoice,
        invoiceName: widget.invoiceName,
        invoiceDuiNit: widget.invoiceDuiNit,
        invoiceEmail: widget.invoiceEmail,
      );

      // Save order to Firestore first
      final orderId = await _orderService.createOrder(order);
      debugPrint('Order created with ID: $orderId');

      // Parse card expiry date
      final expiryParts = _parseExpiryDate(widget.selectedCard!.expiryDate);

      // Get full card number - use saved full number or fallback to test card for sandbox
      String cardNumberToUse = widget.selectedCard!.fullCardNumber ?? '4111111111111111';

      // If the card number is just last 4 digits (length < 13), use test card
      if (cardNumberToUse.replaceAll(' ', '').length < 13) {
        cardNumberToUse = '4111111111111111'; // Visa test card for Wompi sandbox
        debugPrint('Using Wompi sandbox test card');
      }

      // Process payment with Wompi
      final paymentResult = await _wompiService.createPurchaseTransaction(
        cardNumber: cardNumberToUse,
        cvv: _cvvController.text,
        expiryMonth: expiryParts['month']!,
        expiryYear: expiryParts['year']!,
        amount: widget.totalAmount,
        firstName: firstName,
        lastName: lastName,
        email: userEmail,
        phone: userPhone.replaceAll(RegExp(r'[^\d+]'), ''),
        address: widget.deliveryAddress ?? 'San Miguel, El Salvador',
        city: 'San Miguel',
        postalCode: '3301',
        redirectUrl: 'https://en.gallotexmex.com/payment-complete?orderId=$orderId',
        additionalData: {
          'orderId': orderId,
          'orderType': widget.orderType,
        },
      );

      if (paymentResult.success && paymentResult.threeDsUrl.isNotEmpty) {
        // Update order with transaction ID
        await _orderService.updatePaymentStatus(
          orderId,
          paymentStatus: 'processing',
          paymentTransactionId: paymentResult.transactionId,
        );

        if (mounted) {
          setState(() {
            _isProcessing = false;
          });

          // Navigate to payment processing page with 3DS URL
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => PaymentProcessingPage(
                threeDsUrl: paymentResult.threeDsUrl,
                orderId: orderId,
                transactionId: paymentResult.transactionId,
                orderType: widget.orderType,
                totalAmount: widget.totalAmount,
              ),
            ),
          );
        }
      } else {
        // Payment initiation failed
        await _orderService.updatePaymentStatus(
          orderId,
          paymentStatus: 'declined',
        );

        if (mounted) {
          setState(() {
            _isProcessing = false;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(paymentResult.errorMessage ?? 'Pago fallido. Por favor intenta de nuevo.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Payment error: $e');
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al procesar el pago: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final card = widget.selectedCard;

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
        title: const Text(
          'Verificacion de tu tarjeta',
          style: TextStyle(
            color: Color(0xFF2B475C),
            fontSize: 18,
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(context.responsive.wp(5.3)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Card information section
            Container(
              padding: EdgeInsets.all(context.responsive.wp(4.3)),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE0E0E0)),
              ),
              child: Row(
                children: [
                  Image.asset(
                    card?.iconPath ?? 'assets/profil/3.png',
                    width: context.responsive.wp(13.3),
                    height: context.responsive.hp(5),
                  ),
                  SizedBox(width: context.responsive.wp(4.3)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          card?.maskedNumber ?? '**** **** **** 8709',
                          style: const TextStyle(
                            color: Color(0xFF2B475C),
                            fontSize: 16,
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Nombre: ${card?.holderName ?? 'Card Holder'}',
                          style: const TextStyle(
                            color: Color(0xFF2B475C),
                            fontSize: 13,
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Exp: ${card?.expiryDate ?? '09/27'}',
                          style: const TextStyle(
                            color: Color(0xFF2B475C),
                            fontSize: 13,
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: context.responsive.hp(4)),

            // CVV Confirmation title
            Text(
              'Confirmación de CVV',
              style: TextStyle(
                color: const Color(0xFF2B475C),
                fontSize: context.responsive.sp(16),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
              ),
            ),

            SizedBox(height: context.responsive.hp(1)),

            // CVV description
            Text(
              'Ingresa el código de 3 dígitos que aparece en el reverso de tu tarjeta.',
              style: TextStyle(
                color: const Color(0xFF2B475C),
                fontSize: context.responsive.sp(13),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w400,
              ),
            ),

            SizedBox(height: context.responsive.hp(2)),

            // CVV Input field
            TextField(
              controller: _cvvController,
              keyboardType: TextInputType.number,
              maxLength: 3,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(3),
              ],
              decoration: InputDecoration(
                hintText: 'CVV',
                hintStyle: TextStyle(
                  color: const Color(0xFF9E9E9E).withValues(alpha: 0.5),
                  fontSize: 14,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w400,
                ),
                filled: true,
                fillColor: const Color(0xFFF5F5F5),
                counterText: '',
                suffixIcon: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Image.asset(
                    'assets/profil/5.png',
                    width: 40,
                    height: 24,
                    fit: BoxFit.contain,
                  ),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(
                    color: Color(0xFF5E8A75),
                    width: 1,
                  ),
                ),
              ),
            ),

            SizedBox(height: context.responsive.hp(3)),

            // Order summary
            Container(
              padding: EdgeInsets.all(context.responsive.wp(4)),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  _buildSummaryRow('Subtotal', '\$${widget.subtotal.toStringAsFixed(2)}'),
                  SizedBox(height: context.responsive.hp(1)),
                  _buildSummaryRow('IVA (13%)', '\$${widget.tax.toStringAsFixed(2)}'),
                  if (widget.deliveryFee > 0) ...[
                    SizedBox(height: context.responsive.hp(1)),
                    _buildSummaryRow('Envío', '\$${widget.deliveryFee.toStringAsFixed(2)}'),
                  ],
                  SizedBox(height: context.responsive.hp(1)),
                  const Divider(color: Color(0xFFE0E0E0)),
                  SizedBox(height: context.responsive.hp(1)),
                  _buildSummaryRow('Total', '\$${widget.totalAmount.toStringAsFixed(2)}', isBold: true),
                ],
              ),
            ),

            const Spacer(),

            // Secure payment badge
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.lock_outline,
                    size: 16,
                    color: const Color(0xFF9E9E9E),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Pago seguro con Wompi',
                    style: TextStyle(
                      color: const Color(0xFF9E9E9E),
                      fontSize: 12,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: context.responsive.hp(2)),

            // Payment button
            SizedBox(
              width: double.infinity,
              height: AppSizes.buttonHeight(context),
              child: ElevatedButton(
                onPressed: _isProcessing ? null : _processPayment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5E8A75),
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: const Color(0xFFE0E0E0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  elevation: 0,
                ),
                child: _isProcessing
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        'Pagar \$${widget.totalAmount.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: context.responsive.sp(16),
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),

            SizedBox(height: context.responsive.hp(2.5)),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: const Color(0xFF2B475C),
            fontSize: 14,
            fontFamily: 'Poppins',
            fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: const Color(0xFF2B475C),
            fontSize: 14,
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
