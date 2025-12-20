import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/order_model.dart' as order_model;
import '../../models/user_model.dart';

class AdminService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final AdminService _instance = AdminService._internal();
  factory AdminService() => _instance;
  AdminService._internal();

  // Admin access code (in production, this should be stored securely)
  static const String _adminAccessCode = 'ADMIN2024';

  // Validate admin access code
  bool validateAccessCode(String code) {
    return code.trim().toUpperCase() == _adminAccessCode;
  }

  // ==================== DASHBOARD STATISTICS ====================

  // Get today's statistics
  Stream<Map<String, dynamic>> getTodayStatsStream() {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);

    return _firestore.collection('orders').snapshots().map((snapshot) {
      double todayRevenue = 0;
      int todayOrders = 0;
      int pendingOrders = 0;
      int preparingOrders = 0;
      int completedOrders = 0;
      int cancelledOrders = 0;

      for (var doc in snapshot.docs) {
        final data = doc.data();
        final createdAt = data['createdAt'] != null
            ? DateTime.parse(data['createdAt'])
            : DateTime.now();
        final status = data['status'] ?? '';
        final totalAmount = (data['totalAmount'] ?? 0).toDouble();

        // Count by status
        if (status == 'pending' || status == 'confirmed') {
          pendingOrders++;
        } else if (status == 'preparing') {
          preparingOrders++;
        } else if (status == 'ready') {
          pendingOrders++; // Ready but not delivered
        }

        // Today's orders
        if (createdAt.isAfter(startOfDay)) {
          todayOrders++;
          if (status == 'delivered') {
            todayRevenue += totalAmount;
            completedOrders++;
          } else if (status == 'cancelled') {
            cancelledOrders++;
          }
        }
      }

      return {
        'todayRevenue': todayRevenue,
        'todayOrders': todayOrders,
        'pendingOrders': pendingOrders,
        'preparingOrders': preparingOrders,
        'completedOrders': completedOrders,
        'cancelledOrders': cancelledOrders,
        'activeOrders': pendingOrders + preparingOrders,
      };
    });
  }

  // Get weekly revenue data (for charts)
  Future<List<Map<String, dynamic>>> getWeeklyRevenueData() async {
    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 7));

    try {
      final snapshot = await _firestore.collection('orders').get();

      // Group by day
      Map<String, double> dailyRevenue = {};
      Map<String, int> dailyOrders = {};

      for (int i = 0; i < 7; i++) {
        final date = now.subtract(Duration(days: i));
        final key = '${date.month}/${date.day}';
        dailyRevenue[key] = 0;
        dailyOrders[key] = 0;
      }

      for (var doc in snapshot.docs) {
        final data = doc.data();
        final createdAt = data['createdAt'] != null
            ? DateTime.parse(data['createdAt'])
            : null;
        final status = data['status'] ?? '';
        final totalAmount = (data['totalAmount'] ?? 0).toDouble();

        if (createdAt != null &&
            createdAt.isAfter(weekAgo) &&
            status == 'delivered') {
          final key = '${createdAt.month}/${createdAt.day}';
          if (dailyRevenue.containsKey(key)) {
            dailyRevenue[key] = dailyRevenue[key]! + totalAmount;
            dailyOrders[key] = dailyOrders[key]! + 1;
          }
        }
      }

      // Convert to list
      List<Map<String, dynamic>> result = [];
      for (int i = 6; i >= 0; i--) {
        final date = now.subtract(Duration(days: i));
        final key = '${date.month}/${date.day}';
        result.add({
          'date': key,
          'revenue': dailyRevenue[key] ?? 0,
          'orders': dailyOrders[key] ?? 0,
          'dayName': _getDayName(date.weekday),
        });
      }

      return result;
    } catch (e) {
      print('Error getting weekly revenue: $e');
      return [];
    }
  }

  String _getDayName(int weekday) {
    switch (weekday) {
      case 1:
        return 'Lun';
      case 2:
        return 'Mar';
      case 3:
        return 'Mié';
      case 4:
        return 'Jue';
      case 5:
        return 'Vie';
      case 6:
        return 'Sáb';
      case 7:
        return 'Dom';
      default:
        return '';
    }
  }

  // Get order type distribution
  Future<Map<String, int>> getOrderTypeDistribution() async {
    try {
      final snapshot = await _firestore.collection('orders').get();

      Map<String, int> distribution = {
        'pickup': 0,
        'delivery': 0,
        'mesa': 0,
      };

      for (var doc in snapshot.docs) {
        final orderType = doc.data()['orderType'] ?? 'pickup';
        if (distribution.containsKey(orderType)) {
          distribution[orderType] = distribution[orderType]! + 1;
        }
      }

      return distribution;
    } catch (e) {
      print('Error getting order type distribution: $e');
      return {'pickup': 0, 'delivery': 0, 'mesa': 0};
    }
  }

  // Get top selling items
  Future<List<Map<String, dynamic>>> getTopSellingItems({int limit = 5}) async {
    try {
      final snapshot = await _firestore.collection('orders').get();

      Map<String, Map<String, dynamic>> itemCounts = {};

      for (var doc in snapshot.docs) {
        final items = doc.data()['items'] as List<dynamic>? ?? [];
        for (var item in items) {
          final itemId = item['menuItemId'] ?? '';
          final itemName = item['menuItemName'] ?? '';
          final quantity = item['quantity'] ?? 1;

          if (itemId.isNotEmpty) {
            if (!itemCounts.containsKey(itemId)) {
              itemCounts[itemId] = {
                'id': itemId,
                'name': itemName,
                'count': 0,
              };
            }
            itemCounts[itemId]!['count'] += quantity;
          }
        }
      }

      final sortedItems = itemCounts.values.toList()
        ..sort((a, b) => (b['count'] as int).compareTo(a['count'] as int));

      return sortedItems.take(limit).toList();
    } catch (e) {
      print('Error getting top selling items: $e');
      return [];
    }
  }

  // ==================== ORDER MANAGEMENT ====================

  // Get all orders stream with optional filters
  Stream<List<order_model.Order>> getAllOrdersStream({
    String? status,
    String? orderType,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    Query<Map<String, dynamic>> query = _firestore.collection('orders');

    if (status != null && status.isNotEmpty) {
      query = query.where('status', isEqualTo: status);
    }

    return query.snapshots().map((snapshot) {
      List<order_model.Order> orders = snapshot.docs.map((doc) {
        return order_model.Order.fromMap(doc.data(), doc.id);
      }).toList();

      // Apply client-side filters
      if (orderType != null && orderType.isNotEmpty) {
        orders = orders.where((o) => o.orderType == orderType).toList();
      }

      if (startDate != null) {
        orders = orders.where((o) => o.createdAt.isAfter(startDate)).toList();
      }

      if (endDate != null) {
        orders = orders.where((o) => o.createdAt.isBefore(endDate)).toList();
      }

      // Sort by createdAt descending
      orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return orders;
    });
  }

  // Update order status
  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    try {
      final Map<String, dynamic> updateData = {'status': newStatus};

      switch (newStatus) {
        case 'confirmed':
          updateData['confirmedAt'] = DateTime.now().toIso8601String();
          break;
        case 'preparing':
          updateData['preparingAt'] = DateTime.now().toIso8601String();
          break;
        case 'ready':
          updateData['readyAt'] = DateTime.now().toIso8601String();
          break;
        case 'delivered':
          updateData['completedAt'] = DateTime.now().toIso8601String();
          break;
        case 'cancelled':
          updateData['completedAt'] = DateTime.now().toIso8601String();
          break;
      }

      await _firestore.collection('orders').doc(orderId).update(updateData);
    } catch (e) {
      print('Error updating order status: $e');
      rethrow;
    }
  }

  // Cancel order
  Future<void> cancelOrder(String orderId, {String? reason}) async {
    try {
      await _firestore.collection('orders').doc(orderId).update({
        'status': 'cancelled',
        'completedAt': DateTime.now().toIso8601String(),
        'cancelReason': reason,
      });
    } catch (e) {
      print('Error cancelling order: $e');
      rethrow;
    }
  }

  // ==================== USER MANAGEMENT ====================

  // Get all users stream
  Stream<List<UserModel>> getAllUsersStream() {
    return _firestore
        .collection('users')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => UserModel.fromFirestore(doc)).toList();
    });
  }

  // Get user count
  Future<int> getUserCount() async {
    try {
      final snapshot = await _firestore.collection('users').count().get();
      return snapshot.count ?? 0;
    } catch (e) {
      print('Error getting user count: $e');
      return 0;
    }
  }

  // Get user statistics
  Future<Map<String, dynamic>> getUserStats() async {
    try {
      final snapshot = await _firestore.collection('users').get();
      final now = DateTime.now();
      final startOfMonth = DateTime(now.year, now.month, 1);
      final startOfWeek = now.subtract(Duration(days: now.weekday - 1));

      int totalUsers = snapshot.docs.length;
      int newUsersThisMonth = 0;
      int newUsersThisWeek = 0;
      int totalPoints = 0;

      for (var doc in snapshot.docs) {
        final data = doc.data();
        final createdAt = data['createdAt'] != null
            ? (data['createdAt'] as Timestamp).toDate()
            : null;

        if (createdAt != null) {
          if (createdAt.isAfter(startOfMonth)) {
            newUsersThisMonth++;
          }
          if (createdAt.isAfter(startOfWeek)) {
            newUsersThisWeek++;
          }
        }

        totalPoints += (data['loyaltyPoints'] ?? 0) as int;
      }

      return {
        'totalUsers': totalUsers,
        'newUsersThisMonth': newUsersThisMonth,
        'newUsersThisWeek': newUsersThisWeek,
        'totalPointsInCirculation': totalPoints,
      };
    } catch (e) {
      print('Error getting user stats: $e');
      return {
        'totalUsers': 0,
        'newUsersThisMonth': 0,
        'newUsersThisWeek': 0,
        'totalPointsInCirculation': 0,
      };
    }
  }

  // Update user points (for QR scanning)
  Future<void> addUserPoints(String userId, int points, String reason) async {
    try {
      // Update user points
      await _firestore.collection('users').doc(userId).update({
        'loyaltyPoints': FieldValue.increment(points),
      });

      // Record the transaction
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('pointsHistory')
          .add({
        'type': 'admin_added',
        'points': points,
        'description': reason,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error adding user points: $e');
      rethrow;
    }
  }

  // Get user by code (for QR scanning)
  Future<UserModel?> getUserByCode(String userCode) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .where('userCode', isEqualTo: userCode)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return UserModel.fromFirestore(snapshot.docs.first);
      }
      return null;
    } catch (e) {
      print('Error getting user by code: $e');
      return null;
    }
  }

  // ==================== MENU MANAGEMENT ====================

  // Update menu item
  Future<void> updateMenuItem(
      String itemId, Map<String, dynamic> updates) async {
    try {
      await _firestore.collection('menuItems').doc(itemId).update(updates);
    } catch (e) {
      print('Error updating menu item: $e');
      rethrow;
    }
  }

  // Toggle menu item availability
  Future<void> toggleMenuItemAvailability(String itemId, bool isActive) async {
    try {
      await _firestore.collection('menuItems').doc(itemId).update({
        'isActive': isActive,
      });
    } catch (e) {
      print('Error toggling menu item: $e');
      rethrow;
    }
  }

  // Update menu item price
  Future<void> updateMenuItemPrice(String itemId, double newPrice) async {
    try {
      await _firestore.collection('menuItems').doc(itemId).update({
        'basePrice': newPrice,
      });
    } catch (e) {
      print('Error updating menu item price: $e');
      rethrow;
    }
  }

  // ==================== BRANCH MANAGEMENT ====================

  // Get all branches
  Stream<List<Map<String, dynamic>>> getAllBranchesStream() {
    return _firestore.collection('branches').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    });
  }

  // Update branch
  Future<void> updateBranch(
      String branchId, Map<String, dynamic> updates) async {
    try {
      await _firestore.collection('branches').doc(branchId).update(updates);
    } catch (e) {
      print('Error updating branch: $e');
      rethrow;
    }
  }

  // ==================== REPORTS ====================

  // Get monthly report
  Future<Map<String, dynamic>> getMonthlyReport(int year, int month) async {
    try {
      final startOfMonth = DateTime(year, month, 1);
      final endOfMonth = DateTime(year, month + 1, 0, 23, 59, 59);

      final snapshot = await _firestore.collection('orders').get();

      double totalRevenue = 0;
      int totalOrders = 0;
      int completedOrders = 0;
      int cancelledOrders = 0;
      Map<String, int> ordersByType = {'pickup': 0, 'delivery': 0, 'mesa': 0};
      Map<String, double> revenueByDay = {};

      for (var doc in snapshot.docs) {
        final data = doc.data();
        final createdAt = data['createdAt'] != null
            ? DateTime.parse(data['createdAt'])
            : null;

        if (createdAt != null &&
            createdAt.isAfter(startOfMonth) &&
            createdAt.isBefore(endOfMonth)) {
          totalOrders++;
          final status = data['status'] ?? '';
          final orderType = data['orderType'] ?? 'pickup';
          final totalAmount = (data['totalAmount'] ?? 0).toDouble();

          if (status == 'delivered') {
            totalRevenue += totalAmount;
            completedOrders++;
          } else if (status == 'cancelled') {
            cancelledOrders++;
          }

          if (ordersByType.containsKey(orderType)) {
            ordersByType[orderType] = ordersByType[orderType]! + 1;
          }

          final dayKey = createdAt.day.toString();
          revenueByDay[dayKey] = (revenueByDay[dayKey] ?? 0) + totalAmount;
        }
      }

      return {
        'totalRevenue': totalRevenue,
        'totalOrders': totalOrders,
        'completedOrders': completedOrders,
        'cancelledOrders': cancelledOrders,
        'ordersByType': ordersByType,
        'revenueByDay': revenueByDay,
        'averageOrderValue':
            completedOrders > 0 ? totalRevenue / completedOrders : 0,
      };
    } catch (e) {
      print('Error getting monthly report: $e');
      return {};
    }
  }

  // Get recent activity
  Stream<List<Map<String, dynamic>>> getRecentActivityStream({int limit = 10}) {
    return _firestore
        .collection('orders')
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'id': doc.id,
          'type': 'order',
          'status': data['status'],
          'orderType': data['orderType'],
          'totalAmount': data['totalAmount'],
          'createdAt': data['createdAt'],
          'userId': data['userId'],
        };
      }).toList();
    });
  }
}