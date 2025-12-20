import 'order_item_model.dart';

class Order {
  final String id;
  final String userId;
  final List<OrderItem> items;
  final double subtotal;
  final double tax;
  final double deliveryFee;
  final double totalAmount;
  final String status; // 'pending', 'confirmed', 'preparing', 'ready', 'delivered', 'cancelled'
  final String orderType; // 'pickup', 'delivery', 'mesa'
  final DateTime createdAt;
  final DateTime? confirmedAt;
  final DateTime? preparingAt; // When kitchen started preparing
  final DateTime? readyAt; // When order is ready for pickup/delivery
  final DateTime? completedAt;
  final String? branchId;
  final String? tableNumber; // for mesa orders
  final String? deliveryAddress; // for delivery orders

  // Payment information
  final String? paymentStatus; // 'pending', 'processing', 'approved', 'declined', 'cancelled'
  final String? paymentTransactionId; // Wompi transaction ID
  final String? paymentMethod; // 'card', 'cash'
  final DateTime? paymentAt; // When payment was completed

  // Invoice information
  final bool requiresInvoice;
  final String? invoiceName;
  final String? invoiceDuiNit;
  final String? invoiceEmail;

  Order({
    required this.id,
    required this.userId,
    required this.items,
    required this.subtotal,
    required this.tax,
    required this.deliveryFee,
    required this.totalAmount,
    required this.status,
    required this.orderType,
    DateTime? createdAt,
    this.confirmedAt,
    this.preparingAt,
    this.readyAt,
    this.completedAt,
    this.branchId,
    this.tableNumber,
    this.deliveryAddress,
    this.paymentStatus,
    this.paymentTransactionId,
    this.paymentMethod,
    this.paymentAt,
    this.requiresInvoice = false,
    this.invoiceName,
    this.invoiceDuiNit,
    this.invoiceEmail,
  }) : createdAt = createdAt ?? DateTime.now();

  // Calculate order totals
  static Map<String, double> calculateOrderTotals(
    List<OrderItem> items,
    double taxRate,
    double deliveryFee,
  ) {
    double subtotal = items.fold(
      0.0,
      (sum, item) => sum + item.totalPrice,
    );
    double tax = subtotal * taxRate;
    double total = subtotal + tax + deliveryFee;

    return {
      'subtotal': subtotal,
      'tax': tax,
      'deliveryFee': deliveryFee,
      'total': total,
    };
  }

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'items': items.map((item) => item.toMap()).toList(),
      'subtotal': subtotal,
      'tax': tax,
      'deliveryFee': deliveryFee,
      'totalAmount': totalAmount,
      'status': status,
      'orderType': orderType,
      'createdAt': createdAt.toIso8601String(),
      'confirmedAt': confirmedAt?.toIso8601String(),
      'preparingAt': preparingAt?.toIso8601String(),
      'readyAt': readyAt?.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'branchId': branchId,
      'tableNumber': tableNumber,
      'deliveryAddress': deliveryAddress,
      // Payment fields
      'paymentStatus': paymentStatus,
      'paymentTransactionId': paymentTransactionId,
      'paymentMethod': paymentMethod,
      'paymentAt': paymentAt?.toIso8601String(),
      // Invoice fields
      'requiresInvoice': requiresInvoice,
      'invoiceName': invoiceName,
      'invoiceDuiNit': invoiceDuiNit,
      'invoiceEmail': invoiceEmail,
    };
  }

  // Create from Firestore document
  factory Order.fromMap(Map<String, dynamic> map, String documentId) {
    return Order(
      id: documentId,
      userId: map['userId'] ?? '',
      items: (map['items'] as List<dynamic>?)
              ?.map((item) => OrderItem.fromMap(item, item['id'] ?? ''))
              .toList() ??
          [],
      subtotal: (map['subtotal'] ?? 0).toDouble(),
      tax: (map['tax'] ?? 0).toDouble(),
      deliveryFee: (map['deliveryFee'] ?? 0).toDouble(),
      totalAmount: (map['totalAmount'] ?? 0).toDouble(),
      status: map['status'] ?? 'pending',
      orderType: map['orderType'] ?? 'pickup',
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
      confirmedAt: map['confirmedAt'] != null
          ? DateTime.parse(map['confirmedAt'])
          : null,
      preparingAt: map['preparingAt'] != null
          ? DateTime.parse(map['preparingAt'])
          : null,
      readyAt: map['readyAt'] != null
          ? DateTime.parse(map['readyAt'])
          : null,
      completedAt: map['completedAt'] != null
          ? DateTime.parse(map['completedAt'])
          : null,
      branchId: map['branchId'],
      tableNumber: map['tableNumber'],
      deliveryAddress: map['deliveryAddress'],
      // Payment fields
      paymentStatus: map['paymentStatus'],
      paymentTransactionId: map['paymentTransactionId'],
      paymentMethod: map['paymentMethod'],
      paymentAt: map['paymentAt'] != null
          ? DateTime.parse(map['paymentAt'])
          : null,
      // Invoice fields
      requiresInvoice: map['requiresInvoice'] ?? false,
      invoiceName: map['invoiceName'],
      invoiceDuiNit: map['invoiceDuiNit'],
      invoiceEmail: map['invoiceEmail'],
    );
  }

  Order copyWith({
    String? id,
    String? userId,
    List<OrderItem>? items,
    double? subtotal,
    double? tax,
    double? deliveryFee,
    double? totalAmount,
    String? status,
    String? orderType,
    DateTime? createdAt,
    DateTime? confirmedAt,
    DateTime? preparingAt,
    DateTime? readyAt,
    DateTime? completedAt,
    String? branchId,
    String? tableNumber,
    String? deliveryAddress,
    String? paymentStatus,
    String? paymentTransactionId,
    String? paymentMethod,
    DateTime? paymentAt,
    bool? requiresInvoice,
    String? invoiceName,
    String? invoiceDuiNit,
    String? invoiceEmail,
  }) {
    return Order(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      tax: tax ?? this.tax,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      totalAmount: totalAmount ?? this.totalAmount,
      status: status ?? this.status,
      orderType: orderType ?? this.orderType,
      createdAt: createdAt ?? this.createdAt,
      confirmedAt: confirmedAt ?? this.confirmedAt,
      preparingAt: preparingAt ?? this.preparingAt,
      readyAt: readyAt ?? this.readyAt,
      completedAt: completedAt ?? this.completedAt,
      branchId: branchId ?? this.branchId,
      tableNumber: tableNumber ?? this.tableNumber,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paymentTransactionId: paymentTransactionId ?? this.paymentTransactionId,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentAt: paymentAt ?? this.paymentAt,
      requiresInvoice: requiresInvoice ?? this.requiresInvoice,
      invoiceName: invoiceName ?? this.invoiceName,
      invoiceDuiNit: invoiceDuiNit ?? this.invoiceDuiNit,
      invoiceEmail: invoiceEmail ?? this.invoiceEmail,
    );
  }
}
