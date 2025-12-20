import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order_model.dart' as order_model;

class OrderService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final OrderService _instance = OrderService._internal();
  factory OrderService() => _instance;
  OrderService._internal();

  // Create a new order
  Future<String> createOrder(order_model.Order order) async {
    try {
      final docRef = await _firestore.collection('orders').add(order.toMap());
      return docRef.id;
    } catch (e) {
      print('Error creating order: $e');
      rethrow;
    }
  }

  // Get order by ID
  Future<order_model.Order?> getOrderById(String orderId) async {
    try {
      final doc = await _firestore.collection('orders').doc(orderId).get();

      if (doc.exists) {
        return order_model.Order.fromMap(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }
      return null;
    } catch (e) {
      print('Error getting order: $e');
      rethrow;
    }
  }

  // Get all orders for a user
  Future<List<order_model.Order>> getUserOrders(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('orders')
          .where('userId', isEqualTo: userId)
          .get();

      // Convert to list and sort by createdAt on client side
      final orders = snapshot.docs.map((doc) {
        return order_model.Order.fromMap(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }).toList();

      // Sort by createdAt descending (most recent first)
      orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return orders;
    } catch (e) {
      print('Error getting user orders: $e');
      rethrow;
    }
  }

  // Get orders stream for a user
  Stream<List<order_model.Order>> getUserOrdersStream(String userId) {
    return _firestore
        .collection('orders')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      final orders = snapshot.docs.map((doc) {
        return order_model.Order.fromMap(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }).toList();

      // Sort by createdAt descending (most recent first)
      orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return orders;
    });
  }

  // Update order status
  Future<void> updateOrderStatus(
    String orderId,
    String newStatus, {
    DateTime? confirmedAt,
    DateTime? completedAt,
  }) async {
    try {
      final Map<String, dynamic> updateData = {'status': newStatus};

      if (confirmedAt != null) {
        updateData['confirmedAt'] = confirmedAt.toIso8601String();
      }

      if (completedAt != null) {
        updateData['completedAt'] = completedAt.toIso8601String();
      }

      await _firestore.collection('orders').doc(orderId).update(updateData);
    } catch (e) {
      print('Error updating order status: $e');
      rethrow;
    }
  }

  // Cancel order with reason
  Future<void> cancelOrder(String orderId, {String? reason, String? cancelledBy}) async {
    try {
      final Map<String, dynamic> updateData = {
        'status': 'cancelled',
        'completedAt': DateTime.now().toIso8601String(),
        'cancelledAt': DateTime.now().toIso8601String(),
      };

      if (reason != null) {
        updateData['cancellationReason'] = reason;
      }
      if (cancelledBy != null) {
        updateData['cancelledBy'] = cancelledBy; // 'user', 'admin', 'kitchen'
      }

      await _firestore.collection('orders').doc(orderId).update(updateData);
    } catch (e) {
      print('Error cancelling order: $e');
      rethrow;
    }
  }

  // Check if order can be cancelled (only pending or confirmed orders)
  Future<bool> canCancelOrder(String orderId) async {
    try {
      final order = await getOrderById(orderId);
      if (order == null) return false;
      return order.status == 'pending' || order.status == 'confirmed';
    } catch (e) {
      print('Error checking if order can be cancelled: $e');
      return false;
    }
  }

  // Get orders by status
  Future<List<order_model.Order>> getOrdersByStatus(
    String userId,
    String status,
  ) async {
    try {
      final snapshot = await _firestore
          .collection('orders')
          .where('userId', isEqualTo: userId)
          .where('status', isEqualTo: status)
          .get();

      final orders = snapshot.docs.map((doc) {
        return order_model.Order.fromMap(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }).toList();

      // Sort by createdAt descending (most recent first)
      orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return orders;
    } catch (e) {
      print('Error getting orders by status: $e');
      rethrow;
    }
  }

  // Get active orders (pending, confirmed, preparing, ready)
  Future<List<order_model.Order>> getActiveOrders(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('orders')
          .where('userId', isEqualTo: userId)
          .where('status', whereIn: ['pending', 'confirmed', 'preparing', 'ready'])
          .get();

      final orders = snapshot.docs.map((doc) {
        return order_model.Order.fromMap(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }).toList();

      // Sort by createdAt descending (most recent first)
      orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return orders;
    } catch (e) {
      print('Error getting active orders: $e');
      rethrow;
    }
  }

  // Get completed orders
  Future<List<order_model.Order>> getCompletedOrders(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('orders')
          .where('userId', isEqualTo: userId)
          .where('status', isEqualTo: 'delivered')
          .get();

      final orders = snapshot.docs.map((doc) {
        return order_model.Order.fromMap(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }).toList();

      // Sort by createdAt descending (most recent first)
      orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return orders;
    } catch (e) {
      print('Error getting completed orders: $e');
      rethrow;
    }
  }

  // Delete order (admin only)
  Future<void> deleteOrder(String orderId) async {
    try {
      await _firestore.collection('orders').doc(orderId).delete();
    } catch (e) {
      print('Error deleting order: $e');
      rethrow;
    }
  }

  // Reorder - create a new order from an existing one
  Future<String> reorder(String orderId, String userId) async {
    try {
      final existingOrder = await getOrderById(orderId);
      if (existingOrder == null) {
        throw Exception('Order not found');
      }

      // Create new order with same items
      final newOrder = order_model.Order(
        id: '', // Firestore will generate new ID
        userId: userId,
        items: existingOrder.items,
        subtotal: existingOrder.subtotal,
        tax: existingOrder.tax,
        deliveryFee: existingOrder.deliveryFee,
        totalAmount: existingOrder.totalAmount,
        status: 'pending',
        orderType: existingOrder.orderType,
        branchId: existingOrder.branchId,
        tableNumber: existingOrder.tableNumber,
        deliveryAddress: existingOrder.deliveryAddress,
      );

      return await createOrder(newOrder);
    } catch (e) {
      print('Error reordering: $e');
      rethrow;
    }
  }

  // Get order statistics for a user
  Future<Map<String, dynamic>> getUserOrderStats(String userId) async {
    try {
      final orders = await getUserOrders(userId);

      int totalOrders = orders.length;
      int completedOrders = orders.where((o) => o.status == 'delivered').length;
      int cancelledOrders = orders.where((o) => o.status == 'cancelled').length;
      double totalSpent = orders
          .where((o) => o.status == 'delivered')
          .fold(0.0, (sum, order) => sum + order.totalAmount);

      return {
        'totalOrders': totalOrders,
        'completedOrders': completedOrders,
        'cancelledOrders': cancelledOrders,
        'totalSpent': totalSpent,
      };
    } catch (e) {
      print('Error getting user order stats: $e');
      rethrow;
    }
  }

  // Update payment status for an order
  Future<void> updatePaymentStatus(
    String orderId, {
    required String paymentStatus,
    String? paymentTransactionId,
    DateTime? paymentAt,
  }) async {
    try {
      final Map<String, dynamic> updateData = {
        'paymentStatus': paymentStatus,
      };

      if (paymentTransactionId != null) {
        updateData['paymentTransactionId'] = paymentTransactionId;
      }

      if (paymentAt != null) {
        updateData['paymentAt'] = paymentAt.toIso8601String();
      }

      // If payment is approved, also update order status to confirmed
      if (paymentStatus == 'approved') {
        updateData['status'] = 'confirmed';
        updateData['confirmedAt'] = DateTime.now().toIso8601String();
      }

      await _firestore.collection('orders').doc(orderId).update(updateData);
    } catch (e) {
      print('Error updating payment status: $e');
      rethrow;
    }
  }

  // Get order by payment transaction ID (for webhook handling)
  Future<order_model.Order?> getOrderByPaymentTransactionId(String transactionId) async {
    try {
      final snapshot = await _firestore
          .collection('orders')
          .where('paymentTransactionId', isEqualTo: transactionId)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return order_model.Order.fromMap(
          snapshot.docs.first.data(),
          snapshot.docs.first.id,
        );
      }
      return null;
    } catch (e) {
      print('Error getting order by transaction ID: $e');
      rethrow;
    }
  }
}
