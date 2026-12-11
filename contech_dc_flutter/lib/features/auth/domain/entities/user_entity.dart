import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String username;
  final String fullname;
  final String role;
  final String department;
  final String phone;
  final List<String> allowedRequestTypes;

  const UserEntity({
    required this.username,
    required this.fullname,
    required this.role,
    required this.department,
    required this.phone,
    required this.allowedRequestTypes,
  });

  bool get isAdmin => role.toLowerCase() == 'admin';
  bool get isDc => role.toLowerCase() == 'dc';
  bool get isEngineer => role.toLowerCase() == 'engineer';
  bool get isHead => role.toLowerCase() == 'head';

  bool canCreateType(String type) {
    if (isAdmin || isDc) return true;
    return allowedRequestTypes.contains(type.toLowerCase());
  }

  @override
  List<Object?> get props => [
        username,
        fullname,
        role,
        department,
        phone,
        allowedRequestTypes,
      ];
}
