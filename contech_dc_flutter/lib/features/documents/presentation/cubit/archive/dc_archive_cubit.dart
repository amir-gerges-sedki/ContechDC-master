import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/document_repository.dart';
import 'dc_archive_state.dart';

class DcArchiveCubit extends Cubit<DcArchiveState> {
  final DocumentRepository repository;

  DcArchiveCubit({required this.repository}) : super(const DcArchiveState());

  Future<void> loadArchive({
    Map<String, dynamic>? newFilters,
    int? page,
  }) async {
    final filters = newFilters ?? state.filters;
    final targetPage = page ?? state.currentPage;

    emit(state.copyWith(
      status: DcArchiveStatus.loading,
      filters: filters,
      currentPage: targetPage,
      errorMessage: null,
      successMessage: null,
    ));

    final result = await repository.getDcArchive(
      filters: filters,
      page: targetPage,
      pageSize: 25,
    );

    result.fold(
      onError: (failure) {
        emit(state.copyWith(
          status: DcArchiveStatus.failure,
          errorMessage: failure.message,
        ));
      },
      onSuccess: (data) {
        emit(state.copyWith(
          status: DcArchiveStatus.success,
          items: data.items,
          summary: data.summary,
          total: data.total,
          totalPages: data.totalPages,
        ));
      },
    );
  }

  Future<void> unarchiveDocument({
    required String id,
    String collection = 'irs',
  }) async {
    emit(state.copyWith(restoringItemId: id));
    final result = await repository.unarchiveDocument(id: id, collection: collection);
    result.fold(
      onError: (failure) {
        emit(state.copyWith(restoringItemId: null, errorMessage: failure.message));
      },
      onSuccess: (_) {
        final updated = state.items.where((item) => item.id != id).toList();
        emit(state.copyWith(
          restoringItemId: null,
          items: updated,
          total: state.total > 0 ? state.total - 1 : 0,
          successMessage: 'Document unarchived and returned to active queue',
        ));
      },
    );
  }
}
