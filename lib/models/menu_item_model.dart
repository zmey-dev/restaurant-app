class MenuItem {
  final String id;
  final String name;
  final String description;
  final double basePrice;
  final String imagePath;
  final String categoryId;
  final int prepTime; // in minutes
  final bool isFeatured;
  final int sortOrder;

  MenuItem({
    required this.id,
    required this.name,
    required this.description,
    required this.basePrice,
    required this.imagePath,
    required this.categoryId,
    this.prepTime = 15,
    this.isFeatured = false,
    this.sortOrder = 0,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'basePrice': basePrice,
      'imagePath': imagePath,
      'categoryId': categoryId,
      'prepTime': prepTime,
      'isFeatured': isFeatured,
      'sortOrder': sortOrder,
    };
  }

  // Create from Firestore document
  factory MenuItem.fromMap(Map<String, dynamic> map, String documentId) {
    return MenuItem(
      id: documentId,
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      basePrice: (map['basePrice'] ?? 0).toDouble(),
      imagePath: map['imagePath'] ?? '',
      categoryId: map['categoryId'] ?? '',
      prepTime: map['prepTime'] ?? 15,
      isFeatured: map['isFeatured'] ?? false,
      sortOrder: map['sortOrder'] ?? 0,
    );
  }

  MenuItem copyWith({
    String? id,
    String? name,
    String? description,
    double? basePrice,
    String? imagePath,
    String? categoryId,
    int? prepTime,
    bool? isFeatured,
    int? sortOrder,
  }) {
    return MenuItem(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      basePrice: basePrice ?? this.basePrice,
      imagePath: imagePath ?? this.imagePath,
      categoryId: categoryId ?? this.categoryId,
      prepTime: prepTime ?? this.prepTime,
      isFeatured: isFeatured ?? this.isFeatured,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}
