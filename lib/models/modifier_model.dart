class Modifier {
  final String id;
  final String name;
  final String imagePath;
  final double price;
  final String modifierType; // 'proteinas', 'arroz', 'frijoles', 'vegetales', 'salsas', 'extras'
  final int sortOrder;

  Modifier({
    required this.id,
    required this.name,
    required this.imagePath,
    required this.price,
    required this.modifierType,
    this.sortOrder = 0,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'imagePath': imagePath,
      'price': price,
      'modifierType': modifierType,
      'sortOrder': sortOrder,
    };
  }

  // Create from Firestore document
  factory Modifier.fromMap(Map<String, dynamic> map, String documentId) {
    return Modifier(
      id: documentId,
      name: map['name'] ?? '',
      imagePath: map['imagePath'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      modifierType: map['modifierType'] ?? '',
      sortOrder: map['sortOrder'] ?? 0,
    );
  }

  Modifier copyWith({
    String? id,
    String? name,
    String? imagePath,
    double? price,
    String? modifierType,
    int? sortOrder,
  }) {
    return Modifier(
      id: id ?? this.id,
      name: name ?? this.name,
      imagePath: imagePath ?? this.imagePath,
      price: price ?? this.price,
      modifierType: modifierType ?? this.modifierType,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}
