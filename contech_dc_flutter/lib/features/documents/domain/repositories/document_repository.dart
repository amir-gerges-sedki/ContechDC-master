import '../../../../core/utils/result.dart';
import '../entities/document_item_entity.dart';
import '../entities/document_summary_entity.dart';
import '../entities/project_entity.dart';

abstract class DocumentRepository {
  Future<Result<List<ProjectEntity>>> getProjects();

  Future<Result<List<String>>> getLocations(String project, {String? requestType});

  Future<Result<Map<String, List<String>>>> getGeneralDescriptions({
    required String requestType,
    required String department,
    required String project,
  });

  Future<Result<List<DocumentItemEntity>>> getEngineerRecords({
    bool todayOnly = false,
    int page = 1,
    int pageSize = 50,
  });

  Future<Result<DocumentItemEntity>> createInspectionRequest(Map<String, dynamic> payload);

  Future<Result<DocumentItemEntity>> createShopDrawing(Map<String, dynamic> payload);

  Future<Result<DocumentItemEntity>> createRevision(Map<String, dynamic> payload);

  Future<Result<({List<DocumentItemEntity> items, DocumentSummaryEntity summary, int total, int totalPages})>> getDcQueue({
    Map<String, dynamic>? filters,
    int page = 1,
    int pageSize = 25,
  });

  Future<Result<({List<DocumentItemEntity> items, DocumentSummaryEntity summary, int total, int totalPages})>> getDcArchive({
    Map<String, dynamic>? filters,
    int page = 1,
    int pageSize = 25,
  });

  Future<Result<DocumentItemEntity>> updateAction({
    required String id,
    required String action,
    String collection = 'irs',
  });

  Future<Result<DocumentItemEntity>> markDone({
    required String id,
    String collection = 'irs',
  });

  Future<Result<void>> archiveDocument({
    required String id,
    String collection = 'irs',
  });

  Future<Result<void>> unarchiveDocument({
    required String id,
    String collection = 'irs',
  });

  Future<Result<Map<String, dynamic>>> getReportsSummary({Map<String, dynamic>? query});
}
