import 'modifier_model.dart';

class OrderItemModifier {
  final String id;
  final String name;
  final double price;
  final String modifierType;
  final String imagePath;

  OrderItemModifier({
    required this.id,
    required this.name,
    required this.price,
    required this.modifierType,
    required this.imagePath,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'modifierType': modifierType,
      'imagePath': imagePath,
    };
  }

  factory OrderItemModifier.fromMap(Map<String, dynamic> map) {
    return OrderItemModifier(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      modifierType: map['modifierType'] ?? '',
      imagePath: map['imagePath'] ?? '',
    );
  }

  factory OrderItemModifier.fromModifier(Modifier modifier) {
    return OrderItemModifier(
      id: modifier.id,
      name: modifier.name,
      price: modifier.price,
      modifierType: modifier.modifierType,
      imagePath: modifier.imagePath,
    );
  }
}

class OrderItem {
  final String id;
  final String menuItemId;
  final String menuItemName;
  final String menuItemImage;
  final String categoryId;
  final double basePrice;
  final int quantity;
  final List<OrderItemModifier> selectedModifiers;
  final double totalPrice;
  final DateTime createdAt;
  final bool isReward;
  final int rewardPointsRequired;

  OrderItem({
    required this.id,
    required this.menuItemId,
    required this.menuItemName,
    required this.menuItemImage,
    required this.categoryId,
    required this.basePrice,
    this.quantity = 1,
    required this.selectedModifiers,
    required this.totalPrice,
    DateTime? createdAt,
    this.isReward = false,
    this.rewardPointsRequired = 0,
  }) : createdAt = createdAt ?? DateTime.now();

  // Calculate total price from base + modifiers
  static double calculateTotalPrice(
    double basePrice,
    List<OrderItemModifier> modifiers,
    int quantity,
  ) {
    double modifiersTotal = modifiers.fold(
      0.0,
      (sum, modifier) => sum + modifier.price,
    );
    return (basePrice + modifiersTotal) * quantity;
  }

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'menuItemId': menuItemId,
      'menuItemName': menuItemName,
      'menuItemImage': menuItemImage,
      'categoryId': categoryId,
      'basePrice': basePrice,
      'quantity': quantity,
      'selectedModifiers':
          selectedModifiers.map((modifier) => modifier.toMap()).toList(),
      'totalPrice': totalPrice,
      'createdAt': createdAt.toIso8601String(),
      'isReward': isReward,
      'rewardPointsRequired': rewardPointsRequired,
    };
  }

  // Create from Firestore document
  factory OrderItem.fromMap(Map<String, dynamic> map, String documentId) {
    return OrderItem(
      id: documentId,
      menuItemId: map['menuItemId'] ?? '',
      menuItemName: map['menuItemName'] ?? '',
      menuItemImage: map['menuItemImage'] ?? '',
      categoryId: map['categoryId'] ?? '',
      basePrice: (map['basePrice'] ?? 0).toDouble(),
      quantity: map['quantity'] ?? 1,
      selectedModifiers: (map['selectedModifiers'] as List<dynamic>?)
              ?.map((modifier) => OrderItemModifier.fromMap(modifier))
              .toList() ??
          [],
      totalPrice: (map['totalPrice'] ?? 0).toDouble(),
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
      isReward: map['isReward'] ?? false,
      rewardPointsRequired: map['rewardPointsRequired'] ?? 0,
    );
  }

  OrderItem copyWith({
    String? id,
    String? menuItemId,
    String? menuItemName,
    String? menuItemImage,
    String? categoryId,
    double? basePrice,
    int? quantity,
    List<OrderItemModifier>? selectedModifiers,
    double? totalPrice,
    DateTime? createdAt,
    bool? isReward,
    int? rewardPointsRequired,
  }) {
    return OrderItem(
      id: id ?? this.id,
      menuItemId: menuItemId ?? this.menuItemId,
      menuItemName: menuItemName ?? this.menuItemName,
      menuItemImage: menuItemImage ?? this.menuItemImage,
      categoryId: categoryId ?? this.categoryId,
      basePrice: basePrice ?? this.basePrice,
      quantity: quantity ?? this.quantity,
      selectedModifiers: selectedModifiers ?? this.selectedModifiers,
      totalPrice: totalPrice ?? this.totalPrice,
      createdAt: createdAt ?? this.createdAt,
      isReward: isReward ?? this.isReward,
      rewardPointsRequired: rewardPointsRequired ?? this.rewardPointsRequired,
    );
  }
}
