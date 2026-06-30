import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole { admin, donor, recipient }

class UserModel {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String cnic;
  final UserRole role;
  final String? profilePhotoUrl;
  final bool isVerified;
  final bool isActive;
  final DateTime createdAt;

  const UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.cnic,
    required this.role,
    this.profilePhotoUrl,
    this.isVerified = false,
    this.isActive = true,
    required this.createdAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    return UserModel(
      id: id,
      fullName: map['fullName'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      cnic: map['cnic'] ?? '',
      role: UserRole.values.firstWhere(
        (r) => r.name == (map['role'] ?? 'donor'),
        orElse: () => UserRole.donor,
      ),
      profilePhotoUrl: map['profilePhotoUrl'],
      isVerified: map['isVerified'] ?? false,
      isActive: map['isActive'] ?? true,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'cnic': cnic,
      'role': role.name,
      'profilePhotoUrl': profilePhotoUrl,
      'isVerified': isVerified,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  UserModel copyWith({
    String? fullName,
    String? phone,
    String? profilePhotoUrl,
    bool? isVerified,
    bool? isActive,
  }) {
    return UserModel(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email,
      phone: phone ?? this.phone,
      cnic: cnic,
      role: role,
      profilePhotoUrl: profilePhotoUrl ?? this.profilePhotoUrl,
      isVerified: isVerified ?? this.isVerified,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
    );
  }
}
