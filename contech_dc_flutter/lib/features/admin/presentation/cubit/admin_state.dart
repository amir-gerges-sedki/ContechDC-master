import 'package:equatable/equatable.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../documents/domain/entities/project_entity.dart';

enum AdminStatus { initial, loading, success, failure }

class AdminState extends Equatable {
  final AdminStatus status;
  final List<UserEntity> users;
  final List<ProjectEntity> projects;
  final Map<String, dynamic> systemInfo;
  final bool isSaving;
  final String? successMessage;
  final String? errorMessage;

  const AdminState({
    this.status = AdminStatus.initial,
    this.users = const [],
    this.projects = const [],
    this.systemInfo = const {},
    this.isSaving = false,
    this.successMessage,
    this.errorMessage,
  });

  AdminState copyWith({
    AdminStatus? status,
    List<UserEntity>? users,
    List<ProjectEntity>? projects,
    Map<String, dynamic>? systemInfo,
    bool? isSaving,
    String? successMessage,
    String? errorMessage,
  }) {
    return AdminState(
      status: status ?? this.status,
      users: users ?? this.users,
      projects: projects ?? this.projects,
      systemInfo: systemInfo ?? this.systemInfo,
      isSaving: isSaving ?? this.isSaving,
      successMessage: successMessage,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        users,
        projects,
        systemInfo,
        isSaving,
        successMessage,
        errorMessage,
      ];
}
