import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:convert';

class ExportService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Export orders data as CSV string
  Future<String> exportOrdersToCSV({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      Query query = _firestore.collection('orders').orderBy('createdAt', descending: true);

      if (startDate != null) {
        query = query.where('createdAt', isGreaterThanOrEqualTo: startDate.toIso8601String());
      }
      if (endDate != null) {
        query = query.where('createdAt', isLessThanOrEqualTo: endDate.toIso8601String());
      }

      final snapshot = await query.get();

      if (snapshot.docs.isEmpty) {
        return '';
      }

      // CSV Header
      final StringBuffer csv = StringBuffer();
      csv.writeln('ID,Usuario,Email,Tipo,Estado,Total,Fecha,Direccion,Items');

      for (var doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final orderId = doc.id.length > 8 ? doc.id.substring(0, 8) : doc.id;
        final userName = _escapeCsv(data['userName'] ?? '');
        final userEmail = _escapeCsv(data['userEmail'] ?? '');
        final orderType = data['orderType'] ?? '';
        final status = data['status'] ?? '';
        final total = (data['totalAmount'] ?? 0).toDouble();
        final createdAt = data['createdAt'] ?? '';
        final address = _escapeCsv(_formatAddress(data['deliveryAddress']));
        final items = _escapeCsv(_formatItems(data['items']));

        csv.writeln('$orderId,$userName,$userEmail,$orderType,$status,$total,$createdAt,$address,$items');
      }

      return csv.toString();
    } catch (e) {
      throw Exception('Error exporting orders: $e');
    }
  }

  // Export users data as CSV string
  Future<String> exportUsersToCSV() async {
    try {
      final snapshot = await _firestore.collection('users').get();

      if (snapshot.docs.isEmpty) {
        return '';
      }

      final StringBuffer csv = StringBuffer();
      csv.writeln('ID,Nombre,Email,Telefono,Fecha Registro,Puntos,Total Pedidos');

      for (var doc in snapshot.docs) {
        final data = doc.data();
        final userId = doc.id.length > 8 ? doc.id.substring(0, 8) : doc.id;
        final name = _escapeCsv(data['name'] ?? '');
        final email = _escapeCsv(data['email'] ?? '');
        final phone = data['phone'] ?? '';
        final createdAt = data['createdAt'] ?? '';
        final points = data['loyaltyPoints'] ?? 0;
        final totalOrders = data['totalOrders'] ?? 0;

        csv.writeln('$userId,$name,$email,$phone,$createdAt,$points,$totalOrders');
      }

      return csv.toString();
    } catch (e) {
      throw Exception('Error exporting users: $e');
    }
  }

  // Export menu items as CSV string
  Future<String> exportMenuToCSV() async {
    try {
      final snapshot = await _firestore.collection('menu_items').get();

      if (snapshot.docs.isEmpty) {
        return '';
      }

      final StringBuffer csv = StringBuffer();
      csv.writeln('ID,Nombre,Descripcion,Precio,Categoria,Disponible,Gallos');

      for (var doc in snapshot.docs) {
        final data = doc.data();
        final itemId = doc.id.length > 8 ? doc.id.substring(0, 8) : doc.id;
        final name = _escapeCsv(data['name'] ?? '');
        final description = _escapeCsv(data['description'] ?? '');
        final price = (data['price'] ?? 0).toDouble();
        final category = data['category'] ?? '';
        final available = data['isAvailable'] == true ? 'Si' : 'No';
        final gallos = data['gallos'] ?? 0;

        csv.writeln('$itemId,$name,$description,$price,$category,$available,$gallos');
      }

      return csv.toString();
    } catch (e) {
      throw Exception('Error exporting menu: $e');
    }
  }

  // Export promotions as CSV string
  Future<String> exportPromotionsToCSV() async {
    try {
      final snapshot = await _firestore.collection('promotions').get();

      if (snapshot.docs.isEmpty) {
        return '';
      }

      final StringBuffer csv = StringBuffer();
      csv.writeln('ID,Codigo,Tipo,Valor,Pedido Minimo,Fecha Inicio,Fecha Fin,Activo,Usos');

      for (var doc in snapshot.docs) {
        final data = doc.data();
        final promoId = doc.id.length > 8 ? doc.id.substring(0, 8) : doc.id;
        final code = data['code'] ?? '';
        final type = data['discountType'] ?? '';
        final value = (data['discountValue'] ?? 0).toDouble();
        final minOrder = (data['minOrderAmount'] ?? 0).toDouble();
        final startDate = data['startDate'] ?? '';
        final endDate = data['endDate'] ?? '';
        final active = data['isActive'] == true ? 'Si' : 'No';
        final uses = data['usedCount'] ?? 0;

        csv.writeln('$promoId,$code,$type,$value,$minOrder,$startDate,$endDate,$active,$uses');
      }

      return csv.toString();
    } catch (e) {
      throw Exception('Error exporting promotions: $e');
    }
  }

  // Export revenue report as CSV
  Future<String> exportRevenueReportToCSV({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final snapshot = await _firestore
          .collection('orders')
          .where('status', isEqualTo: 'delivered')
          .where('createdAt', isGreaterThanOrEqualTo: startDate.toIso8601String())
          .where('createdAt', isLessThanOrEqualTo: endDate.toIso8601String())
          .get();

      // Group by date
      final Map<String, double> dailyRevenue = {};
      final Map<String, int> dailyOrders = {};

      for (var doc in snapshot.docs) {
        final data = doc.data();
        final createdAt = data['createdAt'] as String?;
        if (createdAt != null) {
          final date = createdAt.split('T')[0];
          final amount = (data['totalAmount'] ?? 0).toDouble();

          dailyRevenue[date] = (dailyRevenue[date] ?? 0) + amount;
          dailyOrders[date] = (dailyOrders[date] ?? 0) + 1;
        }
      }

      final StringBuffer csv = StringBuffer();
      csv.writeln('Fecha,Ingresos,Pedidos');

      final sortedDates = dailyRevenue.keys.toList()..sort();
      for (var date in sortedDates) {
        csv.writeln('$date,${dailyRevenue[date]?.toStringAsFixed(2)},${dailyOrders[date]}');
      }

      return csv.toString();
    } catch (e) {
      throw Exception('Error exporting revenue report: $e');
    }
  }

  // Get export data as JSON for download
  Future<Map<String, dynamic>> getFullExportData() async {
    try {
      final ordersSnapshot = await _firestore.collection('orders').get();
      final usersSnapshot = await _firestore.collection('users').get();
      final menuSnapshot = await _firestore.collection('menu_items').get();
      final promotionsSnapshot = await _firestore.collection('promotions').get();

      return {
        'exportDate': DateTime.now().toIso8601String(),
        'orders': ordersSnapshot.docs.map((d) => {'id': d.id, ...d.data()}).toList(),
        'users': usersSnapshot.docs.map((d) => {'id': d.id, ...d.data()}).toList(),
        'menuItems': menuSnapshot.docs.map((d) => {'id': d.id, ...d.data()}).toList(),
        'promotions': promotionsSnapshot.docs.map((d) => {'id': d.id, ...d.data()}).toList(),
      };
    } catch (e) {
      throw Exception('Error getting full export data: $e');
    }
  }

  String getFullExportAsJson(Map<String, dynamic> data) {
    return const JsonEncoder.withIndent('  ').convert(data);
  }

  // Helper to escape CSV values
  String _escapeCsv(String value) {
    if (value.contains(',') || value.contains('"') || value.contains('\n')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }

  String _formatAddress(dynamic address) {
    if (address == null) return '';
    if (address is String) return address;
    if (address is Map) {
      return '${address['street'] ?? ''} ${address['city'] ?? ''}'.trim();
    }
    return '';
  }

  String _formatItems(dynamic items) {
    if (items == null) return '';
    if (items is List) {
      return items.map((item) {
        if (item is Map) {
          return '${item['name'] ?? ''} x${item['quantity'] ?? 1}';
        }
        return '';
      }).where((s) => s.isNotEmpty).join('; ');
    }
    return '';
  }
}
