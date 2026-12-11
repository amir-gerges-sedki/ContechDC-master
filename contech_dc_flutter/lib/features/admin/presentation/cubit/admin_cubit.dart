import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/admin_repository.dart';
import 'admin_state.dart';

class AdminCubit extends Cubit<AdminState> {
  final AdminRepository repository;

  AdminCubit({required this.repository}) : super(const AdminState());

  Future<void> loadAdminData() async {
    emit(state.copyWith(status: AdminStatus.loading, errorMessage: null, successMessage: null));
    final usersRes = await repository.getUsers();
    final projectsRes = await repository.getProjects();
    final infoRes = await repository.getSystemInfo();

    usersRes.fold(
      onError: (failure) => emit(state.copyWith(status: AdminStatus.failure, errorMessage: failure.message)),
      onSuccess: (users) {
        projectsRes.fold(
          onError: (_) => emit(state.copyWith(status: AdminStatus.success, users: users)),
          onSuccess: (projects) {
            infoRes.fold(
              onError: (_) => emit(state.copyWith(status: AdminStatus.success, users: users, projects: projects)),
              onSuccess: (info) => emit(state.copyWith(
                status: AdminStatus.success,
                users: users,
                projects: projects,
                systemInfo: info,
              )),
            );
          },
        );
      },
    );
  }

  Future<bool> saveUser(Map<String, dynamic> userData) async {
    emit(state.copyWith(isSaving: true, errorMessage: null, successMessage: null));
    final result = await repository.saveUser(userData);
    return result.fold(
      onError: (failure) {
        emit(state.copyWith(isSaving: false, errorMessage: failure.message));
        return false;
      },
      onSuccess: (saved) {
        final existingIdx = state.users.indexWhere((u) => u.username == saved.username);
        final List updated = [...state.users];
        if (existingIdx >= 0) {
          updated[existingIdx] = saved;
        } else {
          updated.add(saved);
        }
        emit(state.copyWith(
          isSaving: false,
          users: updated.cast(),
          successMessage: 'User ${saved.username} saved successfully',
        ));
        return true;
      },
    );
  }

  Future<void> deleteUser(String username) async {
    final result = await repository.deleteUser(username);
    result.fold(
      onError: (failure) => emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (_) {
        final updated = state.users.where((u) => u.username != username).toList();
        emit(state.copyWith(
          users: updated,
          successMessage: 'User $username removed',
        ));
      },
    );
  }

  Future<bool> saveProject(Map<String, dynamic> projectData) async {
    emit(state.copyWith(isSaving: true, errorMessage: null, successMessage: null));
    final result = await repository.saveProject(projectData);
    return result.fold(
      onError: (failure) {
        emit(state.copyWith(isSaving: false, errorMessage: failure.message));
        return false;
      },
      onSuccess: (saved) {
        final existingIdx = state.projects.indexWhere((p) => p.name == saved.name);
        final List updated = [...state.projects];
        if (existingIdx >= 0) {
          updated[existingIdx] = saved;
        } else {
          updated.add(saved);
        }
        emit(state.copyWith(
          isSaving: false,
          projects: updated.cast(),
          successMessage: 'Project ${saved.name} saved successfully',
        ));
        return true;
      },
    );
  }

  Future<void> deleteProject(String projectName) async {
    final result = await repository.deleteProject(projectName);
    result.fold(
      onError: (failure) => emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (_) {
        final updated = state.projects.where((p) => p.name != projectName).toList();
        emit(state.copyWith(
          projects: updated,
          successMessage: 'Project $projectName removed',
        ));
      },
    );
  }
}
