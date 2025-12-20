import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order_item_model.dart';

class CartService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final CartService _instance = CartService._internal();
  factory CartService() => _instance;
  CartService._internal();

  // Get cart collection reference for a user
  CollectionReference _getCartCollection(String userId) {
    return _firestore.collection('users').doc(userId).collection('cart');
  }

  // Add item to cart
  Future<void> addToCart(String userId, OrderItem item) async {
    try {
      await _getCartCollection(userId).doc(item.id).set(item.toMap());
    } catch (e) {
      print('Error adding to cart: $e');
      rethrow;
    }
  }

  // Remove item from cart
  Future<void> removeFromCart(String userId, String itemId) async {
    try {
      await _getCartCollection(userId).doc(itemId).delete();
    } catch (e) {
      print('Error removing from cart: $e');
      rethrow;
    }
  }

  // Update item quantity in cart
  Future<void> updateCartItemQuantity(
    String userId,
    String itemId,
    int newQuantity,
  ) async {
    try {
      if (newQuantity <= 0) {
        await removeFromCart(userId, itemId);
        return;
      }

      final itemDoc = await _getCartCollection(userId).doc(itemId).get();
      if (itemDoc.exists) {
        final item = OrderItem.fromMap(
          itemDoc.data() as Map<String, dynamic>,
          itemDoc.id,
        );

        final updatedTotal = OrderItem.calculateTotalPrice(
          item.basePrice,
          item.selectedModifiers,
          newQuantity,
        );

        await _getCartCollection(userId).doc(itemId).update({
          'quantity': newQuantity,
          'totalPrice': updatedTotal,
        });
      }
    } catch (e) {
      print('Error updating cart item quantity: $e');
      rethrow;
    }
  }

  // Get all cart items for a user
  Stream<List<OrderItem>> getCartItems(String userId) {
    return _getCartCollection(userId)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return OrderItem.fromMap(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }).toList();
    });
  }

  // Get cart items count
  Stream<int> getCartItemsCount(String userId) {
    return _getCartCollection(userId).snapshots().map((snapshot) {
      return snapshot.docs.length;
    });
  }

  // Get cart total
  Stream<double> getCartTotal(String userId) {
    return _getCartCollection(userId).snapshots().map((snapshot) {
      return snapshot.docs.fold<double>(0.0, (total, doc) {
        final item = OrderItem.fromMap(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
        return total + item.totalPrice;
      });
    });
  }

  // Clear entire cart
  Future<void> clearCart(String userId) async {
    try {
      final cartDocs = await _getCartCollection(userId).get();
      final batch = _firestore.batch();

      for (var doc in cartDocs.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
    } catch (e) {
      print('Error clearing cart: $e');
      rethrow;
    }
  }

  // Get cart items as list (one-time read)
  Future<List<OrderItem>> getCartItemsList(String userId) async {
    try {
      final snapshot = await _getCartCollection(userId)
          .orderBy('createdAt', descending: false)
          .get();

      return snapshot.docs.map((doc) {
        return OrderItem.fromMap(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }).toList();
    } catch (e) {
      print('Error getting cart items list: $e');
      rethrow;
    }
  }

  // Add reward item to cart (free product)
  Future<void> addRewardToCart({
    required String userId,
    required String rewardId,
    required String rewardName,
    required String imagePath,
    required int pointsRequired,
  }) async {
    try {
      // Check if a reward is already in cart
      final existingReward = await _getCartCollection(userId)
          .where('isReward', isEqualTo: true)
          .get();

      if (existingReward.docs.isNotEmpty) {
        // Remove existing reward first (only 1 reward per order)
        for (var doc in existingReward.docs) {
          await doc.reference.delete();
        }
      }

      // Create reward order item with price 0
      final rewardItem = OrderItem(
        id: 'reward_$rewardId',
        menuItemId: rewardId,
        menuItemName: rewardName,
        menuItemImage: imagePath,
        categoryId: 'reward',
        basePrice: 0.0, // Free item
        quantity: 1,
        selectedModifiers: [],
        totalPrice: 0.0,
        createdAt: DateTime.now(),
        isReward: true,
        rewardPointsRequired: pointsRequired,
      );

      await _getCartCollection(userId).doc(rewardItem.id).set(rewardItem.toMap());
    } catch (e) {
      print('Error adding reward to cart: $e');
      rethrow;
    }
  }

  // Remove reward from cart
  Future<void> removeRewardFromCart(String userId) async {
    try {
      final existingReward = await _getCartCollection(userId)
          .where('isReward', isEqualTo: true)
          .get();

      for (var doc in existingReward.docs) {
        await doc.reference.delete();
      }
    } catch (e) {
      print('Error removing reward from cart: $e');
      rethrow;
    }
  }

  // Check if cart has a reward
  Future<bool> hasRewardInCart(String userId) async {
    try {
      final existingReward = await _getCartCollection(userId)
          .where('isReward', isEqualTo: true)
          .get();
      return existingReward.docs.isNotEmpty;
    } catch (e) {
      print('Error checking reward in cart: $e');
      return false;
    }
  }
}
