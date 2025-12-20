import 'package:cloud_firestore/cloud_firestore.dart';

class Reward {
  final String id;
  final String title;
  final String description;
  final int pointsRequired;
  final String imagePath;
  final bool isActive;
  final int sortOrder;
  final DateTime? createdAt;

  Reward({
    required this.id,
    required this.title,
    this.description = '',
    required this.pointsRequired,
    required this.imagePath,
    this.isActive = true,
    this.sortOrder = 0,
    this.createdAt,
  });

  factory Reward.fromMap(Map<String, dynamic> map, String documentId) {
    return Reward(
      id: documentId,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      pointsRequired: map['pointsRequired'] ?? 0,
      imagePath: map['imagePath'] ?? 'assets/shop/10.png',
      isActive: map['isActive'] ?? true,
      sortOrder: map['sortOrder'] ?? 0,
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'pointsRequired': pointsRequired,
      'imagePath': imagePath,
      'isActive': isActive,
      'sortOrder': sortOrder,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
    };
  }

  // Default rewards for initialization
  static List<Reward> getDefaultRewards() {
    return [
      Reward(
        id: 'soda',
        title: 'Free Soda',
        description: 'Any regular size soda',
        pointsRequired: 400,
        imagePath: 'assets/shop/7.png',
        sortOrder: 1,
      ),
      Reward(
        id: 'lemonade',
        title: 'Strawberry Lemonade',
        description: 'Refreshing strawberry lemonade',
        pointsRequired: 600,
        imagePath: 'assets/shop/9.png',
        sortOrder: 2,
      ),
      Reward(
        id: 'chips_queso',
        title: 'Chips & Queso',
        description: 'Crispy chips with melted queso',
        pointsRequired: 700,
        imagePath: 'assets/shop/8.png',
        sortOrder: 3,
      ),
      Reward(
        id: 'guac',
        title: 'Free Guac',
        description: 'Fresh guacamole',
        pointsRequired: 700,
        imagePath: 'assets/shop/10.png',
        sortOrder: 4,
      ),
      Reward(
        id: 'taco',
        title: 'Free Taco',
        description: 'Any taco of your choice',
        pointsRequired: 1000,
        imagePath: 'assets/shop/11.png',
        sortOrder: 5,
      ),
    ];
  }
}
