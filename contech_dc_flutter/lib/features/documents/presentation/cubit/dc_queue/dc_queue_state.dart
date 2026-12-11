import 'package:equatable/equatable.dart';
import '../../../domain/entities/document_item_entity.dart';
import '../../../domain/entities/document_summary_entity.dart';

enum DcQueueStatus { initial, loading, success, failure }

class DcQueueState extends Equatable {
  final DcQueueStatus status;
  final List<DocumentItemEntity> items;
  final DocumentSummaryEntity summary;
  final int total;
  final int totalPages;
  final int currentPage;
  final Map<String, dynamic> filters;
  final String? errorMessage;
  final String? successMessage;
  final String? updatingItemId;

  const DcQueueState({
    this.status = DcQueueStatus.initial,
    this.items = const [],
    this.summary = const DocumentSummaryEntity(total: 0, pending: 0, completed: 0),
    this.total = 0,
    this.totalPages = 1,
    this.currentPage = 1,
    this.filters = const {},
    this.errorMessage,
    this.successMessage,
    this.updatingItemId,
  });

  DcQueueState copyWith({
    DcQueueStatus? status,
    List<DocumentItemEntity>? items,
    DocumentSummaryEntity? summary,
    int? total,
    int? totalPages,
    int? currentPage,
    Map<String, dynamic>? filters,
    String? errorMessage,
    String? successMessage,
    String? updatingItemId,
  }) {
    return DcQueueState(
      status: status ?? this.status,
      items: items ?? this.items,
      summary: summary ?? this.summary,
      total: total ?? this.total,
      totalPages: totalPages ?? this.totalPages,
      currentPage: currentPage ?? this.currentPage,
      filters: filters ?? this.filters,
      errorMessage: errorMessage,
      successMessage: successMessage,
      updatingItemId: updatingItemId,
    );
  }

  @override
  List<Object?> get props => [
        status,
        items,
        summary,
        total,
        totalPages,
        currentPage,
        filters,
        errorMessage,
        successMessage,
        updatingItemId,
      ];
}
