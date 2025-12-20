import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/promotion_model.dart';

class PromotionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Validate and get promotion by code
  Future<Promotion?> validatePromoCode(String code, double orderTotal) async {
    try {
      final snapshot = await _firestore
          .collection('promotions')
          .where('code', isEqualTo: code.toUpperCase())
          .where('isActive', isEqualTo: true)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) {
        return null;
      }

      final promotion = Promotion.fromMap(
        snapshot.docs.first.data(),
        snapshot.docs.first.id,
      );

      if (!promotion.isValid) {
        return null;
      }

      if (promotion.minOrderAmount != null &&
          orderTotal < promotion.minOrderAmount!) {
        return null;
      }

      return promotion;
    } catch (e) {
      print('Error validating promo code: $e');
      return null;
    }
  }

  // Apply promotion (increment usage count)
  Future<void> applyPromotion(String promotionId) async {
    try {
      await _firestore.collection('promotions').doc(promotionId).update({
        'usedCount': FieldValue.increment(1),
      });
    } catch (e) {
      print('Error applying promotion: $e');
    }
  }

  // Get all active promotions
  Future<List<Promotion>> getActivePromotions() async {
    try {
      final now = DateTime.now().toIso8601String();
      final snapshot = await _firestore
          .collection('promotions')
          .where('isActive', isEqualTo: true)
          .where('endDate', isGreaterThan: now)
          .get();

      return snapshot.docs.map((doc) {
        return Promotion.fromMap(doc.data(), doc.id);
      }).where((p) => p.isValid).toList();
    } catch (e) {
      print('Error getting active promotions: $e');
      return [];
    }
  }

  // Get all promotions (for admin)
  Stream<List<Promotion>> getAllPromotionsStream() {
    return _firestore
        .collection('promotions')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Promotion.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  // Create promotion
  Future<String> createPromotion(Promotion promotion) async {
    try {
      final docRef = await _firestore.collection('promotions').add({
        ...promotion.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
      });
      return docRef.id;
    } catch (e) {
      print('Error creating promotion: $e');
      rethrow;
    }
  }

  // Update promotion
  Future<void> updatePromotion(String id, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('promotions').doc(id).update(data);
    } catch (e) {
      print('Error updating promotion: $e');
      rethrow;
    }
  }

  // Delete promotion
  Future<void> deletePromotion(String id) async {
    try {
      await _firestore.collection('promotions').doc(id).delete();
    } catch (e) {
      print('Error deleting promotion: $e');
      rethrow;
    }
  }

  // Toggle promotion active status
  Future<void> togglePromotionStatus(String id, bool isActive) async {
    try {
      await _firestore.collection('promotions').doc(id).update({
        'isActive': isActive,
      });
    } catch (e) {
      print('Error toggling promotion status: $e');
      rethrow;
    }
  }

  // Initialize default promotions
  Future<void> initializeDefaultPromotions() async {
    try {
      final snapshot = await _firestore.collection('promotions').limit(1).get();
      if (snapshot.docs.isNotEmpty) return;

      final defaultPromotions = [
        Promotion(
          id: '',
          code: 'WELCOME10',
          name: 'Bienvenida 10%',
          description: 'Descuento del 10% para nuevos usuarios',
          discountType: 'percentage',
          discountValue: 10,
          minOrderAmount: 10.0,
          maxDiscount: 5.0,
          startDate: DateTime.now(),
          endDate: DateTime.now().add(const Duration(days: 365)),
          isActive: true,
        ),
        Promotion(
          id: '',
          code: 'JUEVES5',
          name: 'Jueves \$5',
          description: 'Descuento de \$5 todos los jueves',
          discountType: 'fixed',
          discountValue: 5,
          minOrderAmount: 15.0,
          startDate: DateTime.now(),
          endDate: DateTime.now().add(const Duration(days: 365)),
          isActive: true,
        ),
        Promotion(
          id: '',
          code: 'DELIVERY0',
          name: 'Delivery Gratis',
          description: 'Delivery gratis en pedidos mayores a \$25',
          discountType: 'fixed',
          discountValue: 2.93,
          minOrderAmount: 25.0,
          startDate: DateTime.now(),
          endDate: DateTime.now().add(const Duration(days: 365)),
          isActive: true,
        ),
      ];

      for (final promo in defaultPromotions) {
        await _firestore.collection('promotions').add({
          ...promo.toMap(),
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      print('Error initializing default promotions: $e');
    }
  }
}
