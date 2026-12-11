import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.username,
    required super.fullname,
    required super.role,
    required super.department,
    required super.phone,
    required super.allowedRequestTypes,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    List<String> allowed = [];
    if (json['allowedRequestTypes'] is List) {
      allowed = (json['allowedRequestTypes'] as List)
          .map((e) => e.toString().toLowerCase())
          .toList();
    } else if (json['allowed_request_types'] is List) {
      allowed = (json['allowed_request_types'] as List)
          .map((e) => e.toString().toLowerCase())
          .toList();
    }

    return UserModel(
      username: json['username']?.toString() ?? '',
      fullname: json['fullname']?.toString() ?? json['username']?.toString() ?? '',
      role: json['role']?.toString().toLowerCase() ?? 'engineer',
      department: json['department']?.toString() ?? 'N/A',
      phone: json['phone']?.toString() ?? '',
      allowedRequestTypes: allowed,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'fullname': fullname,
      'role': role,
      'department': department,
      'phone': phone,
      'allowedRequestTypes': allowedRequestTypes,
    };
  }

  factory UserModel.fromEntity(UserEntity entity) {
    return UserModel(
      username: entity.username,
      fullname: entity.fullname,
      role: entity.role,
      department: entity.department,
      phone: entity.phone,
      allowedRequestTypes: entity.allowedRequestTypes,
    );
  }
}
