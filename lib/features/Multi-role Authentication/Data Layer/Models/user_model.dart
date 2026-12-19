// ignore_for_file: unused_label

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../Domain Layer/Entities/user.dart';

class UserModel extends AppUser {
  const UserModel({
    required super.id,
    required super.fullName,
    required super.email,
    required super.phoneNumber,
    required super.role,
    required super.gender,
    required super.dateofbirth,
    super.qualification,
    super.specialization,
    super.isEmailVerified = false,
    super.createdAt,
    super.profilePicture,
  });

  // Convert Firestore data into UserModel
  factory UserModel.fromMap(Map<String, dynamic> map, {required String id}) {
    final roleName = map['role'] as String?;
    profilePicture:
    map['profilePicture'] as String?;
    final userRole = UserRole.values.firstWhere(
      (role) => role.name == roleName,
      orElse: () => throw FormatException('Invalid user role: $roleName'),
    );

    final createdAtValue = map['createdAt'];

    DateTime? createdAt;

    if (createdAtValue is Timestamp) {
      createdAt = createdAtValue.toDate();
    } else if (createdAtValue is DateTime) {
      createdAt = createdAtValue;
    }

    return UserModel(
      id: id,
      fullName: map['fullName'] as String,
      email: map['email'] as String,
      phoneNumber: map['phoneNumber'] as String,
      gender: map['gender'] as String,
      dateofbirth: (map['dateofbirth'] as Timestamp).toDate(),
      role: userRole,
      profilePicture: map['profilePicture'] as String?,
      qualification: map['qualification'] as String?,
      specialization: map['specialization'] as String?,
      isEmailVerified: map['isEmailVerified'] as bool? ?? false,
      createdAt: createdAt,
    );
  }

  // Convert UserModel into Firestore data
  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'email': email,
      'phoneNumber': phoneNumber,
      'gender': gender,
      'dateofbirth': Timestamp.fromDate(dateofbirth),
      'role': role.name,
      if (profilePicture != null) 'profilePicture': profilePicture,
      if (qualification != null) 'qualification': qualification,
      if (specialization != null) 'specialization': specialization,
      'isEmailVerified': isEmailVerified,
      'createdAt': createdAt == null
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt!),
    };
  }
}
