import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../utils/responsive_utils.dart';
import '../widgets/custom_back_button.dart';
import '../services/user_service.dart';
import '../services/rewards_service.dart';
import '../services/cart_service.dart';
import '../models/user_model.dart';
import '../models/reward_model.dart';

class RewardsPage extends StatefulWidget {
  const RewardsPage({super.key});

  @override
  State<RewardsPage> createState() => _RewardsPageState();
}

class _RewardsPageState extends State<RewardsPage> {
  final UserService _userService = UserService();
  final RewardsService _rewardsService = RewardsService();
  final CartService _cartService = CartService();
  final String _userId = FirebaseAuth.instance.currentUser?.uid ?? '';
  UserModel? _currentUser;
  List<Reward> _rewards = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await _loadUserData();
    _loadRewards();
  }

  Future<void> _loadUserData() async {
    final user = await _userService.getCurrentUserData();
    if (mounted) {
      setState(() {
        _currentUser = user;
      });
    }
  }

  void _loadRewards() {
    // First try to load from Firestore
    _rewardsService.getRewards().listen((rewards) {
      if (mounted) {
        setState(() {
          if (rewards.isEmpty) {
            // Use default rewards if Firestore is empty
            _rewards = Reward.getDefaultRewards();
          } else {
            _rewards = rewards;
          }
          _isLoading = false;
        });
      }
    }, onError: (e) {
      // Fallback to default rewards on error
      if (mounted) {
        setState(() {
          _rewards = Reward.getDefaultRewards();
          _isLoading = false;
        });
      }
    });
  }

  void _showRedeemConfirmation(BuildContext context, Reward reward) {
    final userPoints = _currentUser?.loyaltyPoints ?? 0;

    if (userPoints < reward.pointsRequired) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'No tienes suficientes gallos. Necesitas ${reward.pointsRequired} gallos.',
            style: const TextStyle(fontFamily: 'Poppins'),
          ),
          backgroundColor: const Color(0xFFE85D4F),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Canjear premio',
            style: TextStyle(
              color: Color(0xFF2B475C),
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Text(
            'Vas a canjear "${reward.title}" por ${reward.pointsRequired} gallos.\n\n¿Deseas continuar?',
            style: const TextStyle(
              color: Color(0xFF4E4D4D),
              fontFamily: 'Poppins',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Cancelar',
                style: TextStyle(
                  color: Color(0xFF4E4D4D),
                  fontFamily: 'Poppins',
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                _redeemReward(reward);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5E8A75),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: const Text(
                'Confirmar',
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

  Future<void> _redeemReward(Reward reward) async {
    if (_userId.isEmpty) {
      _showErrorMessage('Error: Usuario no autenticado');
      return;
    }

    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const Center(
          child: CircularProgressIndicator(color: Color(0xFF5E8A75)),
        );
      },
    );

    try {
      // Add reward to cart (points will be deducted at checkout)
      await _cartService.addRewardToCart(
        userId: _userId,
        rewardId: reward.id,
        rewardName: reward.title,
        imagePath: reward.imagePath,
        pointsRequired: reward.pointsRequired,
      );

      // Close loading dialog
      if (mounted) Navigator.pop(context);

      // Show success and offer to go to cart
      _showRewardAddedDialog(reward.title);
    } catch (e) {
      // Close loading dialog
      if (mounted) Navigator.pop(context);
      _showErrorMessage('Error al agregar premio: $e');
    }
  }

  void _showRewardAddedDialog(String rewardTitle) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              const Icon(
                Icons.check_circle,
                color: Color(0xFF5E8A75),
                size: 28,
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  '¡Premio agregado!',
                  style: TextStyle(
                    color: Color(0xFF2B475C),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            '"$rewardTitle" ha sido agregado a tu bolsa.\n\nLos gallos se descontarán cuando completes tu pedido.',
            style: const TextStyle(
              color: Color(0xFF4E4D4D),
              fontFamily: 'Poppins',
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Seguir viendo',
                style: TextStyle(
                  color: Color(0xFF4E4D4D),
                  fontFamily: 'Poppins',
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                Navigator.pop(context); // Go back to previous screen (likely shop)
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5E8A75),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: const Text(
                'Ir a mi bolsa',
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

  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontFamily: 'Poppins'),
        ),
        backgroundColor: const Color(0xFFE85D4F),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userPoints = _currentUser?.loyaltyPoints ?? 0;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header with back button
            Padding(
              padding: EdgeInsets.fromLTRB(
                context.responsive.wp(4.3),
                context.responsive.hp(2),
                context.responsive.wp(4.3),
                0,
              ),
              child: Row(
                children: [
                  CustomBackButton(
                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: Color(0xFF5E8A75)),
                    )
                  : SingleChildScrollView(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: context.responsive.wp(6.4)),
                        child: Column(
                          children: [
                            SizedBox(height: context.responsive.hp(1)),
                            // Title
                            Text(
                              'Mis premios',
                              style: TextStyle(
                                color: const Color(0xFF2B475C),
                                fontSize: context.responsive.sp(28),
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                              ),
                            ),
                            SizedBox(height: context.responsive.hp(2)),
                            // User points display
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: context.responsive.wp(4),
                                vertical: context.responsive.hp(1),
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF5E8A75).withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Image.asset(
                                    'assets/shop/5.png',
                                    width: context.responsive.wp(8),
                                    height: context.responsive.wp(8),
                                  ),
                                  SizedBox(width: context.responsive.wp(2)),
                                  Text(
                                    '$userPoints gallos',
                                    style: TextStyle(
                                      color: const Color(0xFF5E8A75),
                                      fontSize: context.responsive.sp(16),
                                      fontFamily: 'Poppins',
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: context.responsive.hp(2)),
                            // Description
                            Text(
                              'Explora tus premios. Los productos que puedas canjear se verán activos.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: const Color(0xFF4E4D4D).withValues(alpha: 0.8),
                                fontSize: context.responsive.sp(14),
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w400,
                                height: 1.5,
                              ),
                            ),
                            SizedBox(height: context.responsive.hp(1)),
                            // Limit text
                            Text(
                              'Límite: 1 recompensa por orden.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: const Color(0xFF4E4D4D).withValues(alpha: 0.6),
                                fontSize: context.responsive.sp(12),
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            SizedBox(height: context.responsive.hp(3)),
                            // Reward items
                            ..._rewards.map((reward) {
                              final isActive = userPoints >= reward.pointsRequired;
                              return Padding(
                                padding: EdgeInsets.only(
                                    bottom: context.responsive.hp(2)),
                                child: _buildRewardItem(
                                  context,
                                  reward: reward,
                                  isActive: isActive,
                                  userPoints: userPoints,
                                ),
                              );
                            }),
                            SizedBox(height: context.responsive.hp(2)),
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

  Widget _buildRewardItem(
    BuildContext context, {
    required Reward reward,
    required bool isActive,
    required int userPoints,
  }) {
    final pointsNeeded = reward.pointsRequired - userPoints;

    return Container(
      padding: EdgeInsets.all(context.responsive.wp(4)),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFFF8F8F8) : const Color(0xFFF0F0F0),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Product image
          Container(
            width: context.responsive.wp(20),
            height: context.responsive.wp(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            padding: EdgeInsets.all(context.responsive.wp(1.6)),
            child: Opacity(
              opacity: isActive ? 1.0 : 0.5,
              child: Image.asset(
                reward.imagePath,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(
                    Icons.fastfood,
                    size: context.responsive.wp(10),
                    color: isActive
                        ? const Color(0xFF5E8A75)
                        : const Color(0xFFBDBDBD),
                  );
                },
              ),
            ),
          ),
          SizedBox(width: context.responsive.wp(4)),
          // Product info and button
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(
                  reward.title,
                  style: TextStyle(
                    color: isActive
                        ? const Color(0xFF2B475C)
                        : const Color(0xFF2B475C).withValues(alpha: 0.4),
                    fontSize: context.responsive.sp(16),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: context.responsive.hp(0.5)),
                // Points required
                Text(
                  '${reward.pointsRequired} gallos',
                  style: TextStyle(
                    color: isActive
                        ? const Color(0xFF5E8A75)
                        : const Color(0xFF4E4D4D).withValues(alpha: 0.35),
                    fontSize: context.responsive.sp(14),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (!isActive) ...[
                  SizedBox(height: context.responsive.hp(0.25)),
                  Text(
                    'Te faltan $pointsNeeded gallos',
                    style: TextStyle(
                      color: const Color(0xFFE85D4F).withValues(alpha: 0.7),
                      fontSize: context.responsive.sp(11),
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
                SizedBox(height: context.responsive.hp(1.5)),
                // Button
                GestureDetector(
                  onTap: isActive
                      ? () => _showRedeemConfirmation(context, reward)
                      : null,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.responsive.wp(5),
                      vertical: context.responsive.hp(1.2),
                    ),
                    decoration: BoxDecoration(
                      color: isActive
                          ? const Color(0xFF5E8A75)
                          : const Color(0xFFBDBDBD),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Center(
                      child: Text(
                        'Obtener premio',
                        style: TextStyle(
                          color: isActive
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.7),
                          fontSize: context.responsive.sp(12),
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w600,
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
    );
  }
}
