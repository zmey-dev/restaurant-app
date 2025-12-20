import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LoyaltyService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  static final LoyaltyService _instance = LoyaltyService._internal();
  factory LoyaltyService() => _instance;
  LoyaltyService._internal();

  // Points calculation: 1 point per dollar spent
  static const double pointsPerDollar = 1.0;

  // Get current user ID
  String? get currentUserId => _auth.currentUser?.uid;

  // Get user's current loyalty points
  Future<int> getUserPoints() async {
    try {
      final uid = currentUserId;
      if (uid == null) return 0;

      final doc = await _firestore.collection('users').doc(uid).get();
      if (!doc.exists) return 0;

      return doc.data()?['loyaltyPoints'] ?? 0;
    } catch (e) {
      print('Error getting user points: $e');
      return 0;
    }
  }

  // Stream of user's loyalty points
  Stream<int> getUserPointsStream() {
    final uid = currentUserId;
    if (uid == null) return Stream.value(0);

    return _firestore.collection('users').doc(uid).snapshots().map((doc) {
      if (!doc.exists) return 0;
      return doc.data()?['loyaltyPoints'] ?? 0;
    });
  }

  // Add points after order completion
  Future<Map<String, dynamic>> addPointsFromOrder({
    required String orderId,
    required double orderTotal,
  }) async {
    try {
      final uid = currentUserId;
      if (uid == null) {
        return {'success': false, 'message': 'User not authenticated'};
      }

      // Calculate points (1 point per dollar)
      final pointsToAdd = (orderTotal * pointsPerDollar).round();

      // Update user's points
      await _firestore.collection('users').doc(uid).update({
        'loyaltyPoints': FieldValue.increment(pointsToAdd),
      });

      // Record the transaction
      await _firestore
          .collection('users')
          .doc(uid)
          .collection('pointsHistory')
          .add({
        'type': 'earned',
        'points': pointsToAdd,
        'orderId': orderId,
        'orderTotal': orderTotal,
        'description': 'Points earned from order',
        'createdAt': FieldValue.serverTimestamp(),
      });

      return {
        'success': true,
        'pointsAdded': pointsToAdd,
        'message': 'Added $pointsToAdd points',
      };
    } catch (e) {
      print('Error adding points: $e');
      return {'success': false, 'message': 'Error adding points: $e'};
    }
  }

  // Redeem points for a reward
  Future<Map<String, dynamic>> redeemPoints({
    required String rewardId,
    required String rewardName,
    required int pointsRequired,
  }) async {
    try {
      final uid = currentUserId;
      if (uid == null) {
        return {'success': false, 'message': 'User not authenticated'};
      }

      // Check if user has enough points
      final currentPoints = await getUserPoints();
      if (currentPoints < pointsRequired) {
        return {
          'success': false,
          'message': 'Not enough points. You have $currentPoints points but need $pointsRequired.',
        };
      }

      // Deduct points
      await _firestore.collection('users').doc(uid).update({
        'loyaltyPoints': FieldValue.increment(-pointsRequired),
      });

      // Record the redemption
      final redemptionRef = await _firestore
          .collection('users')
          .doc(uid)
          .collection('pointsHistory')
          .add({
        'type': 'redeemed',
        'points': -pointsRequired,
        'rewardId': rewardId,
        'rewardName': rewardName,
        'description': 'Redeemed for $rewardName',
        'status': 'pending', // Can be 'pending', 'used', 'expired'
        'createdAt': FieldValue.serverTimestamp(),
        'expiresAt': DateTime.now().add(const Duration(days: 365)).toIso8601String(), // Points expire after 1 year
      });

      return {
        'success': true,
        'redemptionId': redemptionRef.id,
        'message': 'Successfully redeemed $rewardName',
      };
    } catch (e) {
      print('Error redeeming points: $e');
      return {'success': false, 'message': 'Error redeeming points: $e'};
    }
  }

  // Get points history
  Stream<List<Map<String, dynamic>>> getPointsHistory() {
    final uid = currentUserId;
    if (uid == null) return Stream.value([]);

    return _firestore
        .collection('users')
        .doc(uid)
        .collection('pointsHistory')
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    });
  }

  // Get pending redemptions (rewards that haven't been used yet)
  Stream<List<Map<String, dynamic>>> getPendingRedemptions() {
    final uid = currentUserId;
    if (uid == null) return Stream.value([]);

    return _firestore
        .collection('users')
        .doc(uid)
        .collection('pointsHistory')
        .where('type', isEqualTo: 'redeemed')
        .where('status', isEqualTo: 'pending')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    });
  }

  // Mark a redemption as used
  Future<Map<String, dynamic>> markRedemptionAsUsed(String redemptionId) async {
    try {
      final uid = currentUserId;
      if (uid == null) {
        return {'success': false, 'message': 'User not authenticated'};
      }

      await _firestore
          .collection('users')
          .doc(uid)
          .collection('pointsHistory')
          .doc(redemptionId)
          .update({
        'status': 'used',
        'usedAt': FieldValue.serverTimestamp(),
      });

      return {'success': true, 'message': 'Redemption marked as used'};
    } catch (e) {
      print('Error marking redemption as used: $e');
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // Get total points earned (lifetime)
  Future<int> getTotalPointsEarned() async {
    try {
      final uid = currentUserId;
      if (uid == null) return 0;

      final snapshot = await _firestore
          .collection('users')
          .doc(uid)
          .collection('pointsHistory')
          .where('type', isEqualTo: 'earned')
          .get();

      int total = 0;
      for (var doc in snapshot.docs) {
        total += (doc.data()['points'] as int?) ?? 0;
      }
      return total;
    } catch (e) {
      print('Error getting total points earned: $e');
      return 0;
    }
  }

  // Get total points redeemed (lifetime)
  Future<int> getTotalPointsRedeemed() async {
    try {
      final uid = currentUserId;
      if (uid == null) return 0;

      final snapshot = await _firestore
          .collection('users')
          .doc(uid)
          .collection('pointsHistory')
          .where('type', isEqualTo: 'redeemed')
          .get();

      int total = 0;
      for (var doc in snapshot.docs) {
        total += ((doc.data()['points'] as int?) ?? 0).abs();
      }
      return total;
    } catch (e) {
      print('Error getting total points redeemed: $e');
      return 0;
    }
  }

  // Deduct points for reward items in an order (called at checkout completion)
  Future<Map<String, dynamic>> deductPointsForRewardItems({
    required String orderId,
    required String rewardName,
    required int pointsRequired,
  }) async {
    try {
      final uid = currentUserId;
      if (uid == null) {
        return {'success': false, 'message': 'User not authenticated'};
      }

      // Check if user has enough points
      final currentPoints = await getUserPoints();
      if (currentPoints < pointsRequired) {
        return {
          'success': false,
          'message': 'No tienes suficientes gallos. Tienes $currentPoints pero necesitas $pointsRequired.',
        };
      }

      // Deduct points
      await _firestore.collection('users').doc(uid).update({
        'loyaltyPoints': FieldValue.increment(-pointsRequired),
      });

      // Record the redemption with the order
      await _firestore
          .collection('users')
          .doc(uid)
          .collection('pointsHistory')
          .add({
        'type': 'redeemed',
        'points': -pointsRequired,
        'orderId': orderId,
        'rewardName': rewardName,
        'description': 'Canjeado por $rewardName en pedido',
        'status': 'used',
        'createdAt': FieldValue.serverTimestamp(),
      });

      return {
        'success': true,
        'pointsDeducted': pointsRequired,
        'message': 'Se han descontado $pointsRequired gallos por $rewardName',
      };
    } catch (e) {
      print('Error deducting points for reward: $e');
      return {'success': false, 'message': 'Error al descontar puntos: $e'};
    }
  }
}
