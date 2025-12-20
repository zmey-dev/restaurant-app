import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String email;
  final String name;
  final String lastName;
  final String phone;
  final String birthday;
  final String gender;
  final int loyaltyPoints;
  final String userCode;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  UserModel({
    required this.uid,
    required this.email,
    required this.name,
    required this.lastName,
    required this.phone,
    required this.birthday,
    required this.gender,
    this.loyaltyPoints = 0,
    this.userCode = '',
    this.createdAt,
    this.updatedAt,
  });

  // Create UserModel from Firestore document
  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id,
      email: data['email'] ?? '',
      name: data['name'] ?? '',
      lastName: data['lastName'] ?? '',
      phone: data['phone'] ?? '',
      birthday: data['birthday'] ?? '',
      gender: data['gender'] ?? '',
      loyaltyPoints: data['loyaltyPoints'] ?? 0,
      userCode: data['userCode'] ?? _generateUserCode(doc.id),
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : null,
      updatedAt: data['updatedAt'] != null
          ? (data['updatedAt'] as Timestamp).toDate()
          : null,
    );
  }

  // Generate unique user code from uid (private)
  static String _generateUserCode(String uid) {
    final hash = uid.hashCode.abs();
    return hash.toString().padLeft(6, '0').substring(0, 6);
  }

  // Generate unique user code from uid (public)
  static String generateUserCodeFromUid(String uid) {
    if (uid.isEmpty) return '000000';
    final hash = uid.hashCode.abs();
    return hash.toString().padLeft(6, '0').substring(0, 6);
  }

  // Create UserModel from Map
  factory UserModel.fromMap(Map<String, dynamic> data) {
    return UserModel(
      uid: data['uid'] ?? '',
      email: data['email'] ?? '',
      name: data['name'] ?? '',
      lastName: data['lastName'] ?? '',
      phone: data['phone'] ?? '',
      birthday: data['birthday'] ?? '',
      gender: data['gender'] ?? '',
      loyaltyPoints: data['loyaltyPoints'] ?? 0,
      userCode: data['userCode'] ?? '',
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : null,
      updatedAt: data['updatedAt'] != null
          ? (data['updatedAt'] as Timestamp).toDate()
          : null,
    );
  }

  // Convert UserModel to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'lastName': lastName,
      'phone': phone,
      'birthday': birthday,
      'gender': gender,
      'loyaltyPoints': loyaltyPoints,
      'userCode': userCode,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  // Copy with method for updating specific fields
  UserModel copyWith({
    String? uid,
    String? email,
    String? name,
    String? lastName,
    String? phone,
    String? birthday,
    String? gender,
    int? loyaltyPoints,
    String? userCode,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      name: name ?? this.name,
      lastName: lastName ?? this.lastName,
      phone: phone ?? this.phone,
      birthday: birthday ?? this.birthday,
      gender: gender ?? this.gender,
      loyaltyPoints: loyaltyPoints ?? this.loyaltyPoints,
      userCode: userCode ?? this.userCode,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Get full name
  String get fullName => '$name $lastName';

  @override
  String toString() {
    return 'UserModel(uid: $uid, email: $email, name: $name, lastName: $lastName, phone: $phone, birthday: $birthday, gender: $gender, loyaltyPoints: $loyaltyPoints, userCode: $userCode)';
  }
}