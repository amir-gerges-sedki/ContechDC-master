import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/document_item_entity.dart';
import '../../domain/entities/document_summary_entity.dart';
import '../../domain/entities/project_entity.dart';
import '../../domain/repositories/document_repository.dart';
import '../datasources/document_remote_data_source.dart';

class DocumentRepositoryImpl implements DocumentRepository {
  final DocumentRemoteDataSource remoteDataSource;

  DocumentRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Result<List<ProjectEntity>>> getProjects() async {
    try {
      final list = await remoteDataSource.getProjects();
      return Result.success(list);
    } on ServerException catch (e) {
      return Result.error(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Result.error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<String>>> getLocations(String project, {String? requestType}) async {
    try {
      final list = await remoteDataSource.getLocations(project, requestType: requestType);
      return Result.success(list);
    } on ServerException catch (e) {
      return Result.error(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Result.error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Map<String, List<String>>>> getGeneralDescriptions({
    required String requestType,
    required String department,
    required String project,
  }) async {
    try {
      final map = await remoteDataSource.getGeneralDescriptions(
        requestType: requestType,
        department: department,
        project: project,
      );
      return Result.success(map);
    } on ServerException catch (e) {
      return Result.error(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Result.error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<DocumentItemEntity>>> getEngineerRecords({
    bool todayOnly = false,
    int page = 1,
    int pageSize = 50,
  }) async {
    try {
      final list = await remoteDataSource.getEngineerRecords(
        todayOnly: todayOnly,
        page: page,
        pageSize: pageSize,
      );
      return Result.success(list);
    } on ServerException catch (e) {
      return Result.error(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Result.error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<DocumentItemEntity>> createInspectionRequest(Map<String, dynamic> payload) async {
    try {
      final item = await remoteDataSource.createInspectionRequest(payload);
      return Result.success(item);
    } on ServerException catch (e) {
      return Result.error(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Result.error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<DocumentItemEntity>> createShopDrawing(Map<String, dynamic> payload) async {
    try {
      final item = await remoteDataSource.createShopDrawing(payload);
      return Result.success(item);
    } on ServerException catch (e) {
      return Result.error(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Result.error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<DocumentItemEntity>> createRevision(Map<String, dynamic> payload) async {
    try {
      final item = await remoteDataSource.createRevision(payload);
      return Result.success(item);
    } on ServerException catch (e) {
      return Result.error(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Result.error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<({List<DocumentItemEntity> items, DocumentSummaryEntity summary, int total, int totalPages})>> getDcQueue({
    Map<String, dynamic>? filters,
    int page = 1,
    int pageSize = 25,
  }) async {
    try {
      final res = await remoteDataSource.getDcQueue(
        filters: filters,
        page: page,
        pageSize: pageSize,
      );
      return Result.success(res);
    } on ServerException catch (e) {
      return Result.error(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Result.error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<({List<DocumentItemEntity> items, DocumentSummaryEntity summary, int total, int totalPages})>> getDcArchive({
    Map<String, dynamic>? filters,
    int page = 1,
    int pageSize = 25,
  }) async {
    try {
      final res = await remoteDataSource.getDcArchive(
        filters: filters,
        page: page,
        pageSize: pageSize,
      );
      return Result.success(res);
    } on ServerException catch (e) {
      return Result.error(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Result.error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<DocumentItemEntity>> updateAction({
    required String id,
    required String action,
    String collection = 'irs',
  }) async {
    try {
      final item = await remoteDataSource.updateAction(id: id, action: action, collection: collection);
      return Result.success(item);
    } on ServerException catch (e) {
      return Result.error(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Result.error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<DocumentItemEntity>> markDone({
    required String id,
    String collection = 'irs',
  }) async {
    try {
      final item = await remoteDataSource.markDone(id: id, collection: collection);
      return Result.success(item);
    } on ServerException catch (e) {
      return Result.error(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Result.error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> archiveDocument({
    required String id,
    String collection = 'irs',
  }) async {
    try {
      await remoteDataSource.archiveDocument(id: id, collection: collection);
      return Result.success(null);
    } on ServerException catch (e) {
      return Result.error(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Result.error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> unarchiveDocument({
    required String id,
    String collection = 'irs',
  }) async {
    try {
      await remoteDataSource.unarchiveDocument(id: id, collection: collection);
      return Result.success(null);
    } on ServerException catch (e) {
      return Result.error(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Result.error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> getReportsSummary({Map<String, dynamic>? query}) async {
    try {
      final map = await remoteDataSource.getReportsSummary(query: query);
      return Result.success(map);
    } on ServerException catch (e) {
      return Result.error(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Result.error(ServerFailure(e.toString()));
    }
  }
}
