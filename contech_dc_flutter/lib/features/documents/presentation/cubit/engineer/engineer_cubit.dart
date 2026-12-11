import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/document_repository.dart';
import 'engineer_state.dart';

class EngineerCubit extends Cubit<EngineerState> {
  final DocumentRepository repository;

  EngineerCubit({required this.repository}) : super(const EngineerState());

  Future<void> loadInitialData() async {
    emit(state.copyWith(status: EngineerStatus.loading, errorMessage: null));
    final projectsResult = await repository.getProjects();
    final recordsResult = await repository.getEngineerRecords(todayOnly: state.todayOnly);

    projectsResult.fold(
      onError: (failure) {
        emit(state.copyWith(status: EngineerStatus.failure, errorMessage: failure.message));
      },
      onSuccess: (projects) {
        recordsResult.fold(
          onError: (failure) {
            emit(state.copyWith(
              status: EngineerStatus.success,
              projects: projects,
              errorMessage: failure.message,
            ));
          },
          onSuccess: (records) {
            emit(state.copyWith(
              status: EngineerStatus.success,
              projects: projects,
              records: records,
            ));
          },
        );
      },
    );
  }

  Future<void> loadLocations(String project, {String? requestType}) async {
    final result = await repository.getLocations(project, requestType: requestType);
    result.fold(
      onError: (failure) {
        emit(state.copyWith(errorMessage: failure.message));
      },
      onSuccess: (locs) {
        emit(state.copyWith(locations: locs));
      },
    );
  }

  Future<void> loadDescriptions({
    required String requestType,
    required String department,
    required String project,
  }) async {
    final result = await repository.getGeneralDescriptions(
      requestType: requestType,
      department: department,
      project: project,
    );
    result.fold(
      onError: (_) {},
      onSuccess: (map) {
        emit(state.copyWith(descriptions: map));
      },
    );
  }

  Future<bool> submitInspection(Map<String, dynamic> payload) async {
    emit(state.copyWith(isSubmitting: true, errorMessage: null, submissionSuccessNumber: null));
    final result = await repository.createInspectionRequest(payload);
    return result.fold(
      onError: (failure) {
        emit(state.copyWith(isSubmitting: false, errorMessage: failure.message));
        return false;
      },
      onSuccess: (item) {
        final updated = [item, ...state.records];
        emit(state.copyWith(
          isSubmitting: false,
          submissionSuccessNumber: item.documentNumber,
          records: updated,
        ));
        return true;
      },
    );
  }

  Future<bool> submitShopDrawing(Map<String, dynamic> payload) async {
    emit(state.copyWith(isSubmitting: true, errorMessage: null, submissionSuccessNumber: null));
    final result = await repository.createShopDrawing(payload);
    return result.fold(
      onError: (failure) {
        emit(state.copyWith(isSubmitting: false, errorMessage: failure.message));
        return false;
      },
      onSuccess: (item) {
        final updated = [item, ...state.records];
        emit(state.copyWith(
          isSubmitting: false,
          submissionSuccessNumber: item.documentNumber,
          records: updated,
        ));
        return true;
      },
    );
  }

  Future<void> toggleTodayOnly(bool todayOnly) async {
    emit(state.copyWith(todayOnly: todayOnly, status: EngineerStatus.loading));
    final result = await repository.getEngineerRecords(todayOnly: todayOnly);
    result.fold(
      onError: (failure) => emit(state.copyWith(status: EngineerStatus.failure, errorMessage: failure.message)),
      onSuccess: (records) => emit(state.copyWith(status: EngineerStatus.success, records: records)),
    );
  }

  void clearSubmissionStatus() {
    emit(state.copyWith(submissionSuccessNumber: null, errorMessage: null));
  }
}
