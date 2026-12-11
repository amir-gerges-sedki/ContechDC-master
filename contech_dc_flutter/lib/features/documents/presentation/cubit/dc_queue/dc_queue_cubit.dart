import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/document_repository.dart';
import 'dc_queue_state.dart';

class DcQueueCubit extends Cubit<DcQueueState> {
  final DocumentRepository repository;

  DcQueueCubit({required this.repository}) : super(const DcQueueState());

  Future<void> loadQueue({
    Map<String, dynamic>? newFilters,
    int? page,
  }) async {
    final filters = newFilters ?? state.filters;
    final targetPage = page ?? state.currentPage;

    emit(state.copyWith(
      status: DcQueueStatus.loading,
      filters: filters,
      currentPage: targetPage,
      errorMessage: null,
      successMessage: null,
    ));

    final result = await repository.getDcQueue(
      filters: filters,
      page: targetPage,
      pageSize: 25,
    );

    result.fold(
      onError: (failure) {
        emit(state.copyWith(
          status: DcQueueStatus.failure,
          errorMessage: failure.message,
        ));
      },
      onSuccess: (data) {
        emit(state.copyWith(
          status: DcQueueStatus.success,
          items: data.items,
          summary: data.summary,
          total: data.total,
          totalPages: data.totalPages,
        ));
      },
    );
  }

  Future<void> updateAction({
    required String id,
    required String action,
    String collection = 'irs',
  }) async {
    emit(state.copyWith(updatingItemId: id));
    final result = await repository.updateAction(id: id, action: action, collection: collection);
    result.fold(
      onError: (failure) {
        emit(state.copyWith(updatingItemId: null, errorMessage: failure.message));
      },
      onSuccess: (updated) {
        final updatedList = state.items.map((item) => item.id == id ? updated : item).toList();
        emit(state.copyWith(
          updatingItemId: null,
          items: updatedList,
          successMessage: 'Action $action assigned to ${updated.documentNumber}',
        ));
      },
    );
  }

  Future<void> markDone({
    required String id,
    String collection = 'irs',
  }) async {
    emit(state.copyWith(updatingItemId: id));
    final result = await repository.markDone(id: id, collection: collection);
    result.fold(
      onError: (failure) {
        emit(state.copyWith(updatingItemId: null, errorMessage: failure.message));
      },
      onSuccess: (updated) {
        final updatedList = state.items.map((item) => item.id == id ? updated : item).toList();
        emit(state.copyWith(
          updatingItemId: null,
          items: updatedList,
          successMessage: 'Document ${updated.documentNumber} marked completed',
        ));
      },
    );
  }

  Future<void> archiveDocument({
    required String id,
    String collection = 'irs',
  }) async {
    emit(state.copyWith(updatingItemId: id));
    final result = await repository.archiveDocument(id: id, collection: collection);
    result.fold(
      onError: (failure) {
        emit(state.copyWith(updatingItemId: null, errorMessage: failure.message));
      },
      onSuccess: (_) {
        final updatedList = state.items.where((item) => item.id != id).toList();
        emit(state.copyWith(
          updatingItemId: null,
          items: updatedList,
          total: state.total > 0 ? state.total - 1 : 0,
          successMessage: 'Document archived successfully',
        ));
      },
    );
  }
}
