class MenuCategory {
  final String id;
  final String name;
  final String imagePath;
  final int sortOrder;

  MenuCategory({
    required this.id,
    required this.name,
    required this.imagePath,
    required this.sortOrder,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'imagePath': imagePath,
      'sortOrder': sortOrder,
    };
  }

  // Create from Firestore document
  factory MenuCategory.fromMap(Map<String, dynamic> map, String documentId) {
    return MenuCategory(
      id: documentId,
      name: map['name'] ?? '',
      imagePath: map['imagePath'] ?? '',
      sortOrder: map['sortOrder'] ?? 0,
    );
  }

  MenuCategory copyWith({
    String? id,
    String? name,
    String? imagePath,
    int? sortOrder,
  }) {
    return MenuCategory(
      id: id ?? this.id,
      name: name ?? this.name,
      imagePath: imagePath ?? this.imagePath,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}
