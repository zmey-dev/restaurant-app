import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../widgets/custom_back_button.dart';
import 'card_verification_page.dart';
import 'add_card_page.dart';
import 'widgets/address_selector_widget.dart';
import 'widgets/sucursal_selector_widget.dart';
import 'widgets/pickup_schedule_widget.dart';
import 'widgets/mesa_selector_widget.dart';
import '../utils/responsive_utils.dart';
import '../models/payment_card_model.dart';
import '../models/order_item_model.dart';
import '../models/promotion_model.dart';
import '../services/cart_service.dart';
import '../services/user_service.dart';
import '../services/promotion_service.dart';
import '../profile/payment_cards_page.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  String _selectedOrderType = 'DELIVERY';
  bool _deseoFactura = false;
  bool _isAddressExpanded = false;
  bool _isSucursalExpanded = false;
  bool _isMesaExpanded = false;
  bool _hasSelectedAddress = false;
  final GlobalKey<AddressSelectorWidgetState> _addressSelectorKey = GlobalKey<AddressSelectorWidgetState>();
  final GlobalKey<SucursalSelectorWidgetState> _sucursalSelectorKey = GlobalKey<SucursalSelectorWidgetState>();
  final GlobalKey<MesaSelectorWidgetState> _mesaSelectorKey = GlobalKey<MesaSelectorWidgetState>();

  // Invoice form controllers
  final TextEditingController _invoiceNameController = TextEditingController();
  final TextEditingController _invoiceDuiNitController = TextEditingController();
  final TextEditingController _invoiceEmailController = TextEditingController();

  // Services
  final CartService _cartService = CartService();
  final UserService _userService = UserService();
  final PromotionService _promotionService = PromotionService();
  final String _userId = FirebaseAuth.instance.currentUser?.uid ?? '';

  // Promotion code
  final TextEditingController _promoCodeController = TextEditingController();
  Promotion? _appliedPromotion;
  bool _isValidatingPromo = false;
  String? _promoError;

  // Cart data
  List<OrderItem> _cartItems = [];
  double _subtotal = 0.0;
  final double _deliveryFee = 2.93;
  // IVA is already included in product prices, no separate tax calculation needed
  bool _isLoading = true;

  // Selected address for delivery
  String? _selectedAddress;

  // Payment cards
  List<PaymentCard> _paymentCards = [];
  PaymentCard? _selectedCard;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _invoiceNameController.dispose();
    _invoiceDuiNitController.dispose();
    _invoiceEmailController.dispose();
    _promoCodeController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    await _loadCartItems();
    await _loadPaymentCards();
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadCartItems() async {
    try {
      final items = await _cartService.getCartItemsList(_userId);
      if (mounted) {
        setState(() {
          _cartItems = items;
          _subtotal = items.fold(0.0, (sum, item) => sum + item.totalPrice);
        });
      }
    } catch (e) {
      debugPrint('Error loading cart items: $e');
    }
  }

  Future<void> _loadPaymentCards() async {
    // Load from Firestore
    _userService.getUserPaymentCards().listen((cards) {
      if (mounted) {
        final paymentCards = cards.map((cardData) {
          // Decode full card number if available
          String? fullCardNumber;
          if (cardData['cardNumberEncoded'] != null) {
            fullCardNumber = _userService.decodeCardNumber(cardData['cardNumberEncoded']);
          }

          return PaymentCard(
            id: cardData['id'] ?? '',
            cardNumber: cardData['lastFourDigits'] ?? '0000',
            fullCardNumber: fullCardNumber,
            holderName: cardData['holderName'] ?? '',
            expiryDate: cardData['expiryDate'] ?? '',
            type: _parseCardType(cardData['cardType']),
            isDefault: cardData['isDefault'] ?? false,
          );
        }).toList();

        setState(() {
          _paymentCards = paymentCards;
          // Auto-select default card if available
          if (_selectedCard == null && paymentCards.isNotEmpty) {
            _selectedCard = paymentCards.firstWhere(
              (card) => card.isDefault,
              orElse: () => paymentCards.first,
            );
          }
        });
      }
    });
  }

  CardType _parseCardType(String? cardType) {
    switch (cardType?.toLowerCase()) {
      case 'visa':
        return CardType.visa;
      case 'mastercard':
        return CardType.mastercard;
      case 'amex':
        return CardType.amex;
      default:
        return CardType.other;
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
        title: const Text(
          'Checkout',
          style: TextStyle(
            color: Color(0xFF2B475C),
            fontSize: 18,
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.all(context.responsive.wp(5.3)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tipo de orden
                  Text(
                    'Tipo de orden',
                    style: TextStyle(
                      color: const Color(0xFF2B475C),
                      fontSize: context.responsive.sp(14),
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: context.responsive.hp(1.5)),
                  Row(
                    children: [
                      Expanded(
                        child: _buildOrderTypeButton('PICKUP'),
                      ),
                      SizedBox(width: context.responsive.wp(2)),
                      Expanded(
                        child: _buildOrderTypeButton('DELIVERY'),
                      ),
                      SizedBox(width: context.responsive.wp(2)),
                      Expanded(
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            _buildOrderTypeButton('EN LA MESA'),
                            if (_selectedOrderType == 'EN LA MESA')
                              Positioned(
                                top: -12,
                                left: 0,
                                right: 0,
                                child: Center(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF2B475C),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Text(
                                      '*Solo en restaurante',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 8,
                                        fontFamily: 'Poppins',
                                        fontWeight: FontWeight.w500,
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
                  SizedBox(height: context.responsive.hp(3)),

                  // Dirección de envío or Sucursal or Mesa
                  if (_selectedOrderType == 'PICKUP') ...[
                    SucursalSelectorWidget(
                      key: _sucursalSelectorKey,
                      onExpandChanged: (isExpanded) {
                        setState(() {
                          _isSucursalExpanded = isExpanded;
                        });
                      },
                    ),
                    SizedBox(height: context.responsive.hp(3)),
                    const PickupScheduleWidget(),
                    SizedBox(height: context.responsive.hp(3)),
                  ] else if (_selectedOrderType == 'EN LA MESA') ...[
                    MesaSelectorWidget(
                      key: _mesaSelectorKey,
                      onExpandChanged: (isExpanded) {
                        setState(() {
                          _isMesaExpanded = isExpanded;
                        });
                      },
                    ),
                    SizedBox(height: context.responsive.hp(3)),
                  ] else if (_selectedOrderType == 'DELIVERY') ...[
                    // Address selector for DELIVERY
                    AddressSelectorWidget(
                      key: _addressSelectorKey,
                      onExpandChanged: (isExpanded) {
                        setState(() {
                          _isAddressExpanded = isExpanded;
                        });
                      },
                      onAddressSelected: (selected) {
                        setState(() {
                          _hasSelectedAddress = selected;
                        });
                      },
                    ),
                    SizedBox(height: context.responsive.hp(3)),
                  ],

                  // Método de pago section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Método de pago',
                        style: TextStyle(
                          color: Color(0xFF2B475C),
                          fontSize: 14,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (_paymentCards.isNotEmpty)
                        GestureDetector(
                          onTap: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const AddCardPage(),
                              ),
                            );
                            if (result != null && mounted) {
                              // Cards will auto-reload via stream
                            }
                          },
                          child: const Text(
                            '+ Añadir tarjeta',
                            style: TextStyle(
                              color: Color(0xFF5E8A75),
                              fontSize: 12,
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Show cards or empty state
                  if (_paymentCards.isEmpty)
                    // No cards registered - show prompt to add card
                    _buildNoCardsWidget()
                  else
                    // Show all registered cards
                    ...List.generate(_paymentCards.length, (index) {
                      return Column(
                        children: [
                          _buildPaymentCardFromModel(_paymentCards[index]),
                          if (index < _paymentCards.length - 1) const SizedBox(height: 12),
                        ],
                      );
                    }),

                  const SizedBox(height: 24),

                  // Deseo factura
                  Row(
                    children: [
                      const Text(
                        'Deseo factura',
                        style: TextStyle(
                          color: Color(0xFF2B475C),
                          fontSize: 14,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: Checkbox(
                          value: _deseoFactura,
                          onChanged: (value) {
                            setState(() {
                              _deseoFactura = value ?? false;
                            });
                          },
                          activeColor: const Color(0xFF5E8A75),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ],
                  ),

                  if (_deseoFactura) ...[
                    const SizedBox(height: 12),
                    _buildInvoiceInput('Nombre en factura', _invoiceNameController),
                    const SizedBox(height: 12),
                    _buildInvoiceInput('Número de DUI o NIT', _invoiceDuiNitController),
                    const SizedBox(height: 12),
                    _buildInvoiceInput('Correo electrónico para factura', _invoiceEmailController, keyboardType: TextInputType.emailAddress),
                  ],

                  const SizedBox(height: 24),

                  // Código promocional section
                  _buildPromoCodeSection(),

                  const SizedBox(height: 24),

                  // Resumen de la orden
                  const Text(
                    'Resumen de la orden',
                    style: TextStyle(
                      color: Color(0xFF2B475C),
                      fontSize: 14,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Show cart items from Firestore
                  if (_isLoading)
                    const Center(child: CircularProgressIndicator())
                  else if (_cartItems.isEmpty)
                    const Text(
                      'No items in cart',
                      style: TextStyle(
                        color: Color(0xFF9E9E9E),
                        fontSize: 14,
                        fontFamily: 'Poppins',
                      ),
                    )
                  else
                    ..._cartItems.map((item) => Column(
                      children: [
                        _buildOrderSummaryItem(
                          '${item.menuItemName} x${item.quantity}',
                          '\$${item.totalPrice.toStringAsFixed(2)}',
                        ),
                        const SizedBox(height: 12),
                      ],
                    )),
                  // IVA is already included in product prices, so we don't show it separately
                  // Show delivery cost only for DELIVERY orders
                  if (_selectedOrderType == 'DELIVERY') ...[
                    _buildOrderSummaryItem('Envío', '\$${_deliveryFee.toStringAsFixed(2)}'),
                    const SizedBox(height: 12),
                  ],
                  // Show discount if promo applied
                  if (_appliedPromotion != null) ...[
                    _buildOrderSummaryItem(
                      'Descuento (${_appliedPromotion!.code})',
                      '-\$${_calculateDiscount().toStringAsFixed(2)}',
                      isDiscount: true,
                    ),
                    const SizedBox(height: 12),
                  ],
                  // Show total
                  const Divider(color: Color(0xFFE0E0E0)),
                  const SizedBox(height: 12),
                  _buildOrderSummaryItem(
                    'Total',
                    '\$${_calculateTotal().toStringAsFixed(2)}',
                    isBold: true,
                  ),

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),

          // Dropdown overlay - positioned absolutely below the selector button
          if (_selectedOrderType == 'PICKUP' && _isSucursalExpanded && _sucursalSelectorKey.currentState != null)
            Positioned(
              top: _getDropdownPosition(),
              left: 20,
              right: 20,
              child: _sucursalSelectorKey.currentState!.buildDropdownOverlay(),
            )
          else if (_selectedOrderType == 'EN LA MESA' && _isMesaExpanded && _mesaSelectorKey.currentState != null)
            Positioned(
              top: _getDropdownPosition(),
              left: 20,
              right: 20,
              child: _mesaSelectorKey.currentState!.buildDropdownOverlay(),
            )
          else if (_selectedOrderType == 'DELIVERY' && _isAddressExpanded && _addressSelectorKey.currentState != null)
            Positioned(
              top: _getDropdownPosition(),
              left: 20,
              right: 20,
              child: _addressSelectorKey.currentState!.buildDropdownOverlay(),
            ),

          // Bottom button
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.all(context.responsive.wp(5.3)),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SizedBox(
                width: double.infinity,
                height: AppSizes.buttonHeight(context),
                child: ElevatedButton(
                  onPressed: (_selectedOrderType == 'DELIVERY' && !_hasSelectedAddress) || _cartItems.isEmpty
                      ? null
                      : () {
                          // Check if user has a card selected
                          if (_selectedCard == null || _paymentCards.isEmpty) {
                            _showNoCardAlert();
                            return;
                          }

                          // Get selected branch/table/address info
                          String? branchId;
                          String? tableNumber;
                          String? deliveryAddress = _selectedAddress;

                          if (_selectedOrderType == 'PICKUP' && _sucursalSelectorKey.currentState != null) {
                            // Get branch from sucursal selector
                            final selectedBranch = _sucursalSelectorKey.currentState!.selectedBranchData;
                            branchId = selectedBranch?.id ?? '1';
                          } else if (_selectedOrderType == 'EN LA MESA' && _mesaSelectorKey.currentState != null) {
                            tableNumber = _mesaSelectorKey.currentState!.selectedMesa ?? '1';
                            branchId = '1'; // Default branch for mesa orders
                          } else if (_selectedOrderType == 'DELIVERY' && _addressSelectorKey.currentState != null) {
                            deliveryAddress = _addressSelectorKey.currentState!.selectedAddress;
                          }

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CardVerificationPage(
                                orderType: _selectedOrderType,
                                cartItems: _cartItems,
                                subtotal: _subtotal,
                                tax: 0.0, // IVA is already included in product prices
                                deliveryFee: _selectedOrderType == 'DELIVERY' ? _deliveryFee : 0.0,
                                totalAmount: _calculateTotal(),
                                branchId: branchId,
                                tableNumber: tableNumber,
                                deliveryAddress: deliveryAddress,
                                selectedCard: _selectedCard,
                                // Invoice information
                                requiresInvoice: _deseoFactura,
                                invoiceName: _deseoFactura ? _invoiceNameController.text.trim() : null,
                                invoiceDuiNit: _deseoFactura ? _invoiceDuiNitController.text.trim() : null,
                                invoiceEmail: _deseoFactura ? _invoiceEmailController.text.trim() : null,
                              ),
                            ),
                          );
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF5E8A75),
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: const Color(0xFFE0E0E0),
                    disabledForegroundColor: const Color(0xFF9E9E9E),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Pagar \$${_calculateTotal().toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: context.responsive.sp(16),
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  double _getDropdownPosition() {
    // Position exactly below the selector button to avoid cutting off the first item
    // 20 (top padding) + 14 (Tipo text) + 12 (spacing) + 40 (buttons) + 24 (spacing)
    // + 14 (Dirección text) + 12 (spacing) + 60 (selector button) + 60 (one item height) - 5 = 250
    // The dropdown should start one item height below the selector button, adjusted 5px up
    return 250.0;
  }

  double _calculateDiscount() {
    if (_appliedPromotion == null) return 0.0;
    return _appliedPromotion!.calculateDiscount(_subtotal);
  }

  double _calculateTotal() {
    // IVA is already included in product prices
    double total = _subtotal;
    if (_selectedOrderType == 'DELIVERY') {
      total += _deliveryFee;
    }
    // Apply discount
    total -= _calculateDiscount();
    return total > 0 ? total : 0;
  }

  Widget _buildOrderTypeButton(String type) {
    final isSelected = _selectedOrderType == type;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedOrderType = type;
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(vertical: context.responsive.hp(1.2)),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF5E8A75) : const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFF5E8A75) : const Color(0xFFE0E0E0),
            width: 1,
          ),
        ),
        child: Center(
          child: Text(
            type,
            style: TextStyle(
              color: isSelected ? Colors.white : const Color(0xFF2B475C),
              fontSize: context.responsive.sp(11),
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentCardFromModel(PaymentCard card) {
    final isSelected = _selectedCard?.id == card.id;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCard = card;
        });
      },
      child: Stack(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? const Color(0xFF5E8A75) : const Color(0xFFE0E0E0),
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                Image.asset(
                  card.iconPath,
                  width: 40,
                  height: 30,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        card.maskedNumber,
                        style: const TextStyle(
                          color: Color(0xFF2B475C),
                          fontSize: 14,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Nombre: ${card.holderName}',
                        style: const TextStyle(
                          color: Color(0xFF9E9E9E),
                          fontSize: 12,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Exp: ${card.expiryDate}',
                        style: const TextStyle(
                          color: Color(0xFF9E9E9E),
                          fontSize: 12,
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
          if (isSelected)
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                width: 24,
                height: 24,
                decoration: const BoxDecoration(
                  color: Color(0xFF5E8A75),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check,
                  color: Colors.white,
                  size: 16,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInvoiceInput(String placeholder, TextEditingController controller, {TextInputType keyboardType = TextInputType.text}) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        style: const TextStyle(
          color: Color(0xFF2B475C),
          fontSize: 14,
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w400,
        ),
        decoration: InputDecoration(
          hintText: placeholder,
          hintStyle: TextStyle(
            color: const Color(0xFF9E9E9E).withValues(alpha: 0.8),
            fontSize: 12,
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w400,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }

  Widget _buildPromoCodeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Código promocional',
          style: TextStyle(
            color: Color(0xFF2B475C),
            fontSize: 14,
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        if (_appliedPromotion != null)
          // Show applied promotion
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF4CAF50)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4CAF50).withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.local_offer_rounded,
                    color: Color(0xFF4CAF50),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _appliedPromotion!.code,
                        style: const TextStyle(
                          color: Color(0xFF2B475C),
                          fontSize: 14,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        _appliedPromotion!.discountType == 'percentage'
                            ? '${_appliedPromotion!.discountValue.toInt()}% de descuento'
                            : '\$${_appliedPromotion!.discountValue.toStringAsFixed(2)} de descuento',
                        style: TextStyle(
                          color: const Color(0xFF4CAF50).withValues(alpha: 0.8),
                          fontSize: 12,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () {
                    setState(() {
                      _appliedPromotion = null;
                      _promoCodeController.clear();
                    });
                  },
                  icon: const Icon(
                    Icons.close,
                    color: Color(0xFF4CAF50),
                    size: 20,
                  ),
                ),
              ],
            ),
          )
        else
          // Show promo code input
          Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(12),
                    border: _promoError != null
                        ? Border.all(color: Colors.red)
                        : null,
                  ),
                  child: TextField(
                    controller: _promoCodeController,
                    textCapitalization: TextCapitalization.characters,
                    style: const TextStyle(
                      color: Color(0xFF2B475C),
                      fontSize: 14,
                      fontFamily: 'Poppins',
                    ),
                    decoration: InputDecoration(
                      hintText: 'Ingresa tu código',
                      hintStyle: TextStyle(
                        color: const Color(0xFF9E9E9E).withValues(alpha: 0.8),
                        fontSize: 14,
                        fontFamily: 'Poppins',
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      prefixIcon: const Icon(
                        Icons.local_offer_outlined,
                        color: Color(0xFF9E9E9E),
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: _isValidatingPromo ? null : _validatePromoCode,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF5E8A75),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: _isValidatingPromo
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Aplicar',
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ],
          ),
        if (_promoError != null) ...[
          const SizedBox(height: 8),
          Text(
            _promoError!,
            style: const TextStyle(
              color: Colors.red,
              fontSize: 12,
              fontFamily: 'Poppins',
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _validatePromoCode() async {
    final code = _promoCodeController.text.trim().toUpperCase();
    if (code.isEmpty) {
      setState(() {
        _promoError = 'Ingresa un código promocional';
      });
      return;
    }

    setState(() {
      _isValidatingPromo = true;
      _promoError = null;
    });

    try {
      final promotion = await _promotionService.validatePromoCode(code, _subtotal);

      if (mounted) {
        if (promotion != null) {
          setState(() {
            _appliedPromotion = promotion;
            _promoError = null;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('¡Código aplicado exitosamente!'),
              backgroundColor: Color(0xFF4CAF50),
            ),
          );
        } else {
          setState(() {
            _promoError = 'Código inválido o expirado';
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _promoError = 'Error al validar el código';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isValidatingPromo = false;
        });
      }
    }
  }

  Widget _buildOrderSummaryItem(String title, String price, {bool isBold = false, bool isDiscount = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              color: isDiscount ? const Color(0xFF4CAF50) : const Color(0xFF2B475C),
              fontSize: 14,
              fontFamily: 'Poppins',
              fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
        Text(
          price,
          style: TextStyle(
            color: isDiscount ? const Color(0xFF4CAF50) : const Color(0xFF2B475C),
            fontSize: 14,
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildNoCardsWidget() {
    return GestureDetector(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const PaymentCardsPage(),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF9E6),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFFFE082)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFFE082).withValues(alpha: 0.3),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.credit_card_off_outlined,
                color: Color(0xFFFF9800),
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'No tienes tarjetas registradas',
                    style: TextStyle(
                      color: Color(0xFF2B475C),
                      fontSize: 14,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Toca aquí para agregar una tarjeta',
                    style: TextStyle(
                      color: const Color(0xFF2B475C).withValues(alpha: 0.7),
                      fontSize: 12,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              color: Color(0xFFFF9800),
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  void _showNoCardAlert() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Row(
            children: [
              Icon(Icons.credit_card_off, color: Color(0xFFFF9800)),
              SizedBox(width: 12),
              Text(
                'Tarjeta requerida',
                style: TextStyle(
                  color: Color(0xFF2B475C),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          content: const Text(
            'Necesitas registrar una tarjeta de pago para continuar con tu pedido.',
            style: TextStyle(
              color: Color(0xFF4E4D4D),
              fontFamily: 'Poppins',
              fontSize: 14,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Cancelar',
                style: TextStyle(
                  color: Color(0xFF4E4D4D),
                  fontFamily: 'Poppins',
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                await Navigator.push(
                  this.context,
                  MaterialPageRoute(
                    builder: (context) => const PaymentCardsPage(),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5E8A75),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: const Text(
                'Agregar tarjeta',
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
