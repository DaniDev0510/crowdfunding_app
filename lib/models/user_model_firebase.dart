import 'package:cloud_firestore/cloud_firestore.dart';

enum UserType { investor, creator }

class UserModel {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final UserType userType;
  final DateTime createdAt;
  final bool isVerified;

  UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.userType,
    required this.createdAt,
    required this.isVerified,
  });

  // Créer depuis Firestore
  factory UserModel.fromFirestore(Map<String, dynamic> data, String id) {
    return UserModel(
      id: id,
      fullName: data['fullName'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      userType: _parseUserType(data['userType']),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isVerified: data['isVerified'] ?? false,
    );
  }

  // Convertir en Map pour Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'userType': userType.toString(),
      'createdAt': Timestamp.fromDate(createdAt),
      'isVerified': isVerified,
    };
  }

  static UserType _parseUserType(dynamic value) {
    if (value == null) return UserType.investor;
    
    if (value is String) {
      if (value.contains('creator')) return UserType.creator;
      if (value.contains('investor')) return UserType.investor;
    }
    
    return UserType.investor;
  }
}
