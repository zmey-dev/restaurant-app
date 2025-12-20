import 'package:flutter/material.dart';
import 'dart:async';
import '../../models/promotion_model.dart';
import '../../services/promotion_service.dart';

class AdminPromotionsPage extends StatefulWidget {
  const AdminPromotionsPage({super.key});

  @override
  State<AdminPromotionsPage> createState() => _AdminPromotionsPageState();
}

class _AdminPromotionsPageState extends State<AdminPromotionsPage> {
  final PromotionService _promotionService = PromotionService();
  StreamSubscription? _subscription;
  List<Promotion> _promotions = [];
  bool _isLoading = true;

  bool _isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < 800;
  }

  @override
  void initState() {
    super.initState();
    _setupStream();
  }

  void _setupStream() {
    _subscription = _promotionService.getAllPromotionsStream().listen((promotions) {
      if (mounted) {
        setState(() {
          _promotions = promotions;
          _isLoading = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = _isMobile(context);

    return Column(
      children: [
        _buildHeader(isMobile),
        SizedBox(height: isMobile ? 16 : 24),
        Expanded(
          child: _isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: Color(0xFF6C63FF)),
                )
              : _promotions.isEmpty
                  ? _buildEmptyState(isMobile)
                  : _buildPromotionsList(isMobile),
        ),
      ],
    );
  }

  Widget _buildHeader(bool isMobile) {
    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6C63FF), Color(0xFF4ECDC4)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.local_offer_rounded, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Promociones',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${_promotions.length} codigos activos',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.6),
                        fontSize: 13,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _showCreatePromotionDialog(isMobile),
              icon: const Icon(Icons.add_rounded, size: 20),
              label: const Text('Nueva Promocion'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C63FF),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      );
    }

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF6C63FF), Color(0xFF4ECDC4)],
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(Icons.local_offer_rounded, color: Colors.white, size: 28),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Gestion de Promociones',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${_promotions.length} codigos promocionales activos',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontSize: 14,
                  fontFamily: 'Poppins',
                ),
              ),
            ],
          ),
        ),
        ElevatedButton.icon(
          onPressed: () => _showCreatePromotionDialog(isMobile),
          icon: const Icon(Icons.add_rounded, size: 20),
          label: const Text('Nueva Promocion'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF6C63FF),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(bool isMobile) {
    return Center(
      child: Container(
        padding: EdgeInsets.all(isMobile ? 24 : 32),
        margin: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 0),
        decoration: BoxDecoration(
          color: const Color(0xFF252836),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.local_offer_outlined,
              color: Colors.white.withValues(alpha: 0.3),
              size: isMobile ? 60 : 80,
            ),
            SizedBox(height: isMobile ? 16 : 24),
            Text(
              'No hay promociones',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: isMobile ? 16 : 18,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Crea tu primera promocion',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.5),
                fontSize: isMobile ? 12 : 14,
                fontFamily: 'Poppins',
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => _showCreatePromotionDialog(isMobile),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Crear Promocion'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C63FF),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPromotionsList(bool isMobile) {
    return ListView.builder(
      itemCount: _promotions.length,
      padding: EdgeInsets.only(bottom: isMobile ? 16 : 20),
      itemBuilder: (context, index) {
        return _buildPromotionCard(_promotions[index], isMobile);
      },
    );
  }

  Widget _buildPromotionCard(Promotion promo, bool isMobile) {
    final isExpired = DateTime.now().isAfter(promo.endDate);
    final isValid = promo.isValid;

    return Container(
      margin: EdgeInsets.only(bottom: isMobile ? 12 : 16),
      decoration: BoxDecoration(
        color: const Color(0xFF252836),
        borderRadius: BorderRadius.circular(isMobile ? 16 : 20),
        border: Border.all(
          color: isValid
              ? const Color(0xFF4CAF50).withValues(alpha: 0.3)
              : Colors.white.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: EdgeInsets.all(isMobile ? 16 : 20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF6C63FF).withValues(alpha: 0.1),
                  const Color(0xFF4ECDC4).withValues(alpha: 0.1),
                ],
              ),
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(isMobile ? 16 : 20),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 12 : 16,
                    vertical: isMobile ? 8 : 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6C63FF),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    promo.code,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isMobile ? 14 : 16,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                SizedBox(width: isMobile ? 12 : 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        promo.name,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isMobile ? 14 : 16,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        promo.description,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.6),
                          fontSize: isMobile ? 11 : 12,
                          fontFamily: 'Poppins',
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                _buildStatusBadge(isValid, isExpired, isMobile),
              ],
            ),
          ),
          // Details
          Padding(
            padding: EdgeInsets.all(isMobile ? 16 : 20),
            child: Column(
              children: [
                isMobile
                    ? Column(
                        children: [
                          _buildInfoRow(
                            Icons.discount_rounded,
                            'Descuento',
                            promo.discountType == 'percentage'
                                ? '${promo.discountValue.toStringAsFixed(0)}%'
                                : '\$${promo.discountValue.toStringAsFixed(2)}',
                            const Color(0xFF4CAF50),
                            isMobile,
                          ),
                          const SizedBox(height: 12),
                          _buildInfoRow(
                            Icons.shopping_cart_rounded,
                            'Minimo',
                            promo.minOrderAmount != null
                                ? '\$${promo.minOrderAmount!.toStringAsFixed(2)}'
                                : 'Sin minimo',
                            const Color(0xFF2196F3),
                            isMobile,
                          ),
                          const SizedBox(height: 12),
                          _buildInfoRow(
                            Icons.calendar_today_rounded,
                            'Vence',
                            '${promo.endDate.day}/${promo.endDate.month}/${promo.endDate.year}',
                            const Color(0xFFFF9800),
                            isMobile,
                          ),
                          const SizedBox(height: 12),
                          _buildInfoRow(
                            Icons.confirmation_number_rounded,
                            'Usos',
                            promo.usageLimit != null
                                ? '${promo.usedCount}/${promo.usageLimit}'
                                : '${promo.usedCount} (ilimitado)',
                            const Color(0xFF9C27B0),
                            isMobile,
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(
                            child: _buildInfoRow(
                              Icons.discount_rounded,
                              'Descuento',
                              promo.discountType == 'percentage'
                                  ? '${promo.discountValue.toStringAsFixed(0)}%'
                                  : '\$${promo.discountValue.toStringAsFixed(2)}',
                              const Color(0xFF4CAF50),
                              isMobile,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildInfoRow(
                              Icons.shopping_cart_rounded,
                              'Minimo',
                              promo.minOrderAmount != null
                                  ? '\$${promo.minOrderAmount!.toStringAsFixed(2)}'
                                  : 'Sin minimo',
                              const Color(0xFF2196F3),
                              isMobile,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildInfoRow(
                              Icons.calendar_today_rounded,
                              'Vence',
                              '${promo.endDate.day}/${promo.endDate.month}/${promo.endDate.year}',
                              const Color(0xFFFF9800),
                              isMobile,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildInfoRow(
                              Icons.confirmation_number_rounded,
                              'Usos',
                              promo.usageLimit != null
                                  ? '${promo.usedCount}/${promo.usageLimit}'
                                  : '${promo.usedCount} (ilimitado)',
                              const Color(0xFF9C27B0),
                              isMobile,
                            ),
                          ),
                        ],
                      ),
                SizedBox(height: isMobile ? 16 : 20),
                // Actions
                Row(
                  children: [
                    Expanded(
                      child: _buildActionButton(
                        promo.isActive ? 'Desactivar' : 'Activar',
                        promo.isActive ? Icons.pause_rounded : Icons.play_arrow_rounded,
                        promo.isActive ? const Color(0xFFFF9800) : const Color(0xFF4CAF50),
                        () => _togglePromoStatus(promo),
                        isMobile,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildActionButton(
                        'Eliminar',
                        Icons.delete_rounded,
                        const Color(0xFFE53935),
                        () => _deletePromotion(promo),
                        isMobile,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(bool isValid, bool isExpired, bool isMobile) {
    String text;
    Color color;

    if (isExpired) {
      text = 'Expirado';
      color = const Color(0xFF757575);
    } else if (isValid) {
      text = 'Activo';
      color = const Color(0xFF4CAF50);
    } else {
      text = 'Inactivo';
      color = const Color(0xFFFF9800);
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 10 : 14,
        vertical: isMobile ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: isMobile ? 6 : 8,
            height: isMobile ? 6 : 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: isMobile ? 6 : 8),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: isMobile ? 11 : 13,
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, Color color, bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 12 : 14),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1D29),
        borderRadius: BorderRadius.circular(isMobile ? 10 : 12),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(isMobile ? 6 : 8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: isMobile ? 16 : 18),
          ),
          SizedBox(width: isMobile ? 10 : 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: isMobile ? 10 : 11,
                    fontFamily: 'Poppins',
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isMobile ? 13 : 14,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap,
    bool isMobile,
  ) {
    return Material(
      color: color.withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(isMobile ? 10 : 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(isMobile ? 10 : 12),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: isMobile ? 12 : 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: isMobile ? 18 : 20),
              SizedBox(width: isMobile ? 8 : 10),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: isMobile ? 12 : 13,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _togglePromoStatus(Promotion promo) async {
    try {
      await _promotionService.togglePromotionStatus(promo.id, !promo.isActive);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(promo.isActive ? 'Promocion desactivada' : 'Promocion activada'),
            backgroundColor: const Color(0xFF4CAF50),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: const Color(0xFFE53935),
          ),
        );
      }
    }
  }

  Future<void> _deletePromotion(Promotion promo) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1D29),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Eliminar promocion',
          style: TextStyle(color: Colors.white, fontFamily: 'Poppins'),
        ),
        content: Text(
          'Estas seguro de eliminar "${promo.code}"?',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.7),
            fontFamily: 'Poppins',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'Cancelar',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                fontFamily: 'Poppins',
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE53935),
            ),
            child: const Text(
              'Eliminar',
              style: TextStyle(color: Colors.white, fontFamily: 'Poppins'),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _promotionService.deletePromotion(promo.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Promocion eliminada'),
              backgroundColor: Color(0xFF4CAF50),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: $e'),
              backgroundColor: const Color(0xFFE53935),
            ),
          );
        }
      }
    }
  }

  void _showCreatePromotionDialog(bool isMobile) {
    final codeController = TextEditingController();
    final nameController = TextEditingController();
    final descController = TextEditingController();
    final valueController = TextEditingController();
    final minOrderController = TextEditingController();
    final maxDiscountController = TextEditingController();
    String discountType = 'percentage';
    DateTime endDate = DateTime.now().add(const Duration(days: 30));

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF1A1D29),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF6C63FF).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.add_rounded,
                  color: Color(0xFF6C63FF),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Nueva Promocion',
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildTextField(codeController, 'Codigo', 'CODIGO10'),
                const SizedBox(height: 12),
                _buildTextField(nameController, 'Nombre', 'Descuento 10%'),
                const SizedBox(height: 12),
                _buildTextField(descController, 'Descripcion', 'Descripcion de la promo'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildDropdown(
                        discountType,
                        ['percentage', 'fixed'],
                        ['Porcentaje (%)', 'Monto fijo (\$)'],
                        (value) => setDialogState(() => discountType = value!),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildTextField(valueController, 'Valor', '10'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildTextField(minOrderController, 'Minimo (\$)', '0'),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildTextField(maxDiscountController, 'Max desc (\$)', ''),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: endDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
                    );
                    if (picked != null) {
                      setDialogState(() => endDate = picked);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF252836),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today, color: Color(0xFF6C63FF), size: 20),
                        const SizedBox(width: 12),
                        Text(
                          'Vence: ${endDate.day}/${endDate.month}/${endDate.year}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(
                'Cancelar',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontFamily: 'Poppins',
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                if (codeController.text.isEmpty || nameController.text.isEmpty) {
                  return;
                }

                final promo = Promotion(
                  id: '',
                  code: codeController.text.toUpperCase(),
                  name: nameController.text,
                  description: descController.text,
                  discountType: discountType,
                  discountValue: double.tryParse(valueController.text) ?? 0,
                  minOrderAmount: minOrderController.text.isNotEmpty
                      ? double.tryParse(minOrderController.text)
                      : null,
                  maxDiscount: maxDiscountController.text.isNotEmpty
                      ? double.tryParse(maxDiscountController.text)
                      : null,
                  startDate: DateTime.now(),
                  endDate: endDate,
                  isActive: true,
                );

                try {
                  await _promotionService.createPromotion(promo);
                  if (ctx.mounted) Navigator.pop(ctx);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Promocion creada'),
                        backgroundColor: Color(0xFF4CAF50),
                      ),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Error: $e'),
                        backgroundColor: const Color(0xFFE53935),
                      ),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C63FF),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text(
                'Crear',
                style: TextStyle(color: Colors.white, fontFamily: 'Poppins', fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, String hint) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.white, fontFamily: 'Poppins'),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontFamily: 'Poppins'),
        hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.3), fontFamily: 'Poppins'),
        filled: true,
        fillColor: const Color(0xFF252836),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  Widget _buildDropdown(
    String value,
    List<String> items,
    List<String> labels,
    Function(String?) onChanged,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF252836),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: const Color(0xFF252836),
          style: const TextStyle(color: Colors.white, fontFamily: 'Poppins'),
          items: items.asMap().entries.map((entry) {
            return DropdownMenuItem(
              value: entry.value,
              child: Text(labels[entry.key]),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
