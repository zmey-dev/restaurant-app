import 'package:flutter/material.dart';
import '../widgets/custom_back_button.dart';
import 'add_payment_card_page.dart';
import '../utils/responsive_utils.dart';
import '../services/user_service.dart';

class PaymentCardsPage extends StatefulWidget {
  const PaymentCardsPage({super.key});

  @override
  State<PaymentCardsPage> createState() => _PaymentCardsPageState();
}

class _PaymentCardsPageState extends State<PaymentCardsPage> {
  final UserService _userService = UserService();

  void _showDeleteConfirmation(String cardId, String lastDigits) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Eliminar tarjeta',
            style: TextStyle(
              color: Color(0xFF2B475C),
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Text(
            '¿Estás seguro de que deseas eliminar la tarjeta terminada en $lastDigits?',
            style: const TextStyle(
              color: Color(0xFF4E4D4D),
              fontFamily: 'Poppins',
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
                final result = await _userService.deletePaymentCard(cardId);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(result['message'] ?? ''),
                      backgroundColor: result['success'] == true
                          ? const Color(0xFF6B9B87)
                          : Colors.red,
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE85D4F),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: const Text(
                'Eliminar',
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
            backgroundColor: Colors.white.withOpacity(0.2),
          ),
        ),
        title: Text(
          'Mis tarjetas de pago',
          style: TextStyle(
            color: const Color(0xFF2B475C),
            fontSize: context.responsive.sp(24),
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: _userService.getUserPaymentCards(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: Color(0xFF6B9B87)),
                  );
                }

                final cards = snapshot.data ?? [];

                if (cards.isEmpty) {
                  // Empty state UI
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.credit_card_off_outlined,
                          size: context.responsive.wp(20),
                          color: const Color(0xFFBDBDBD),
                        ),
                        SizedBox(height: context.responsive.hp(3)),
                        Text(
                          'No tienes tarjetas',
                          style: TextStyle(
                            color: const Color(0xFF2B475C),
                            fontSize: context.responsive.sp(18),
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          'agregadas',
                          style: TextStyle(
                            color: const Color(0xFF2B475C),
                            fontSize: context.responsive.sp(18),
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: context.responsive.hp(1)),
                        Text(
                          'Agrega una tarjeta para realizar pagos',
                          style: TextStyle(
                            color: const Color(0xFF4E4D4D).withOpacity(0.7),
                            fontSize: context.responsive.sp(13),
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: EdgeInsets.all(context.responsive.wp(5.3)),
                  itemCount: cards.length,
                  itemBuilder: (context, index) {
                    final card = cards[index];
                    return Padding(
                      padding: EdgeInsets.only(bottom: context.responsive.hp(1.9)),
                      child: _buildCardItem(
                        context: context,
                        cardType: card['cardType'] ?? 'visa',
                        lastFourDigits: card['lastFourDigits'] ?? '****',
                        holderName: card['holderName'] ?? '',
                        expiryDate: card['expiryDate'] ?? '',
                        onDelete: () => _showDeleteConfirmation(
                          card['id'],
                          card['lastFourDigits'] ?? '****',
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          // Add new card button
          Padding(
            padding: EdgeInsets.all(context.responsive.wp(5.3)),
            child: SizedBox(
              width: double.infinity,
              height: AppSizes.buttonHeight(context),
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AddPaymentCardPage(),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6B9B87),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(context.responsive.wp(8)),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Agregar tarjeta',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: context.responsive.sp(16),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardItem({
    required BuildContext context,
    required String cardType,
    required String lastFourDigits,
    required String holderName,
    required String expiryDate,
    required VoidCallback onDelete,
  }) {
    // Determine card logo based on card type
    String? cardLogo;
    final lowerCardType = cardType.toLowerCase();
    if (lowerCardType == 'mastercard') {
      cardLogo = 'assets/profil/3.png';
    } else if (lowerCardType == 'visa') {
      cardLogo = 'assets/profil/4.png';
    }
    // For AMEX and other types, cardLogo will be null and we'll show a styled container

    return Container(
      padding: EdgeInsets.all(context.responsive.wp(4.3)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(context.responsive.wp(3.2)),
        border: Border.all(
          color: const Color(0xFFE5E5E5),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Card logo
          if (cardLogo != null)
            Image.asset(
              cardLogo,
              width: context.responsive.wp(13.3),
              height: context.responsive.wp(13.3),
              errorBuilder: (context, error, stackTrace) {
                return Icon(
                  Icons.credit_card,
                  size: context.responsive.wp(13.3),
                  color: const Color(0xFF6B6B6B),
                );
              },
            )
          else
            // AMEX or other card types - show styled container
            Container(
              width: context.responsive.wp(13.3),
              height: context.responsive.wp(13.3),
              decoration: BoxDecoration(
                color: lowerCardType == 'amex'
                    ? const Color(0xFF006FCF) // AMEX blue
                    : const Color(0xFF6B6B6B),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  lowerCardType == 'amex' ? 'AMEX' : cardType.toUpperCase(),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: context.responsive.sp(10),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          SizedBox(width: context.responsive.wp(4)),
          // Card info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '•••••••••••• $lastFourDigits',
                  style: TextStyle(
                    color: const Color(0xFF2B475C),
                    fontSize: context.responsive.sp(16),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: context.responsive.hp(0.5)),
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: 'Nombre: ',
                        style: TextStyle(
                          color: const Color(0xFF6B6B6B),
                          fontSize: context.responsive.sp(14),
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextSpan(
                        text: holderName,
                        style: TextStyle(
                          color: const Color(0xFF6B6B6B),
                          fontSize: context.responsive.sp(14),
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: context.responsive.hp(0.25)),
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: 'Exp: ',
                        style: TextStyle(
                          color: const Color(0xFF6B6B6B),
                          fontSize: context.responsive.sp(14),
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextSpan(
                        text: expiryDate,
                        style: TextStyle(
                          color: const Color(0xFF6B6B6B),
                          fontSize: context.responsive.sp(14),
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
          // Delete button
          IconButton(
            icon: Icon(
              Icons.delete_outline,
              color: const Color(0xFFE85D4F),
              size: context.responsive.wp(6.4),
            ),
            onPressed: onDelete,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }
}
