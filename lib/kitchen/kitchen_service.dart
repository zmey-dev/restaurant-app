import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order_model.dart' as order_model;

class KitchenService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final KitchenService _instance = KitchenService._internal();
  factory KitchenService() => _instance;
  KitchenService._internal();

  // Get active orders stream for kitchen (pending, confirmed, preparing)
  Stream<List<order_model.Order>> getActiveOrdersStream() {
    return _firestore
        .collection('orders')
        .where('status', whereIn: ['pending', 'confirmed', 'preparing'])
        .snapshots()
        .map((snapshot) {
      final orders = snapshot.docs.map((doc) {
        return order_model.Order.fromMap(
          doc.data(),
          doc.id,
        );
      }).toList();

      // Sort by createdAt ascending (oldest first - FIFO)
      orders.sort((a, b) => a.createdAt.compareTo(b.createdAt));

      return orders;
    });
  }

  // Get orders by status stream
  Stream<List<order_model.Order>> getOrdersByStatusStream(String status) {
    return _firestore
        .collection('orders')
        .where('status', isEqualTo: status)
        .snapshots()
        .map((snapshot) {
      final orders = snapshot.docs.map((doc) {
        return order_model.Order.fromMap(
          doc.data(),
          doc.id,
        );
      }).toList();

      orders.sort((a, b) => a.createdAt.compareTo(b.createdAt));

      return orders;
    });
  }

  // Get all kitchen orders (including ready) for statistics
  Stream<List<order_model.Order>> getAllKitchenOrdersStream() {
    return _firestore
        .collection('orders')
        .where('status', whereIn: ['pending', 'confirmed', 'preparing', 'ready'])
        .snapshots()
        .map((snapshot) {
      final orders = snapshot.docs.map((doc) {
        return order_model.Order.fromMap(
          doc.data(),
          doc.id,
        );
      }).toList();

      orders.sort((a, b) => a.createdAt.compareTo(b.createdAt));

      return orders;
    });
  }

  // Update order status to 'preparing'
  Future<void> startPreparing(String orderId) async {
    try {
      await _firestore.collection('orders').doc(orderId).update({
        'status': 'preparing',
        'preparingAt': DateTime.now().toIso8601String(),
      });
      print('Order $orderId status updated to preparing');
    } catch (e) {
      print('Error starting order preparation: $e');
      rethrow;
    }
  }

  // Update order status to 'ready'
  Future<void> markAsReady(String orderId) async {
    try {
      await _firestore.collection('orders').doc(orderId).update({
        'status': 'ready',
        'readyAt': DateTime.now().toIso8601String(),
      });
      print('Order $orderId status updated to ready');
    } catch (e) {
      print('Error marking order as ready: $e');
      rethrow;
    }
  }

  // Update order status to 'delivered' (completed)
  Future<void> markAsDelivered(String orderId) async {
    try {
      await _firestore.collection('orders').doc(orderId).update({
        'status': 'delivered',
        'completedAt': DateTime.now().toIso8601String(),
      });
      print('Order $orderId status updated to delivered');
    } catch (e) {
      print('Error marking order as delivered: $e');
      rethrow;
    }
  }

  // Get order count by status
  Stream<Map<String, int>> getOrderCountsStream() {
    return _firestore
        .collection('orders')
        .where('status', whereIn: ['pending', 'confirmed', 'preparing', 'ready'])
        .snapshots()
        .map((snapshot) {
      Map<String, int> counts = {
        'pending': 0,
        'confirmed': 0,
        'preparing': 0,
        'ready': 0,
        'total': 0,
      };

      for (var doc in snapshot.docs) {
        final status = doc.data()['status'] as String?;
        if (status != null && counts.containsKey(status)) {
          counts[status] = counts[status]! + 1;
        }
        counts['total'] = counts['total']! + 1;
      }

      return counts;
    });
  }

  // Get today's completed orders count
  Stream<int> getTodayCompletedOrdersStream() {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);

    return _firestore
        .collection('orders')
        .where('status', isEqualTo: 'delivered')
        .snapshots()
        .map((snapshot) {
      int count = 0;
      for (var doc in snapshot.docs) {
        final completedAt = doc.data()['completedAt'];
        if (completedAt != null) {
          final completedDate = DateTime.parse(completedAt);
          if (completedDate.isAfter(startOfDay)) {
            count++;
          }
        }
      }
      return count;
    });
  }

  // Calculate estimated preparation time based on items
  int calculateEstimatedTime(order_model.Order order) {
    int totalTime = 0;
    for (var item in order.items) {
      // Base time per item: 5 minutes
      totalTime += 5 * item.quantity;
      // Add 1 minute per modifier
      totalTime += item.selectedModifiers.length;
    }
    // Minimum 5 minutes, maximum 45 minutes
    return totalTime.clamp(5, 45);
  }

  // Get time elapsed since order creation
  Duration getTimeElapsed(order_model.Order order) {
    return DateTime.now().difference(order.createdAt);
  }

  // Check if order is urgent (more than 15 minutes)
  bool isOrderUrgent(order_model.Order order) {
    final elapsed = getTimeElapsed(order);
    return elapsed.inMinutes >= 15;
  }

  // Check if order is critical (more than 25 minutes)
  bool isOrderCritical(order_model.Order order) {
    final elapsed = getTimeElapsed(order);
    return elapsed.inMinutes >= 25;
  }
}
