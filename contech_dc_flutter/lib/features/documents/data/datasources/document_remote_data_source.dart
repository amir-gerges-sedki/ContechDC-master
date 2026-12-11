import 'dart:convert';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/document_summary_entity.dart';
import '../models/document_item_model.dart';
import '../models/project_model.dart';

abstract class DocumentRemoteDataSource {
  Future<List<ProjectModel>> getProjects();
  Future<List<String>> getLocations(String project, {String? requestType});
  Future<Map<String, List<String>>> getGeneralDescriptions({
    required String requestType,
    required String department,
    required String project,
  });
  Future<List<DocumentItemModel>> getEngineerRecords({
    bool todayOnly = false,
    int page = 1,
    int pageSize = 50,
  });
  Future<DocumentItemModel> createInspectionRequest(Map<String, dynamic> payload);
  Future<DocumentItemModel> createShopDrawing(Map<String, dynamic> payload);
  Future<DocumentItemModel> createRevision(Map<String, dynamic> payload);
  Future<({List<DocumentItemModel> items, DocumentSummaryEntity summary, int total, int totalPages})> getDcQueue({
    Map<String, dynamic>? filters,
    int page = 1,
    int pageSize = 25,
  });
  Future<({List<DocumentItemModel> items, DocumentSummaryEntity summary, int total, int totalPages})> getDcArchive({
    Map<String, dynamic>? filters,
    int page = 1,
    int pageSize = 25,
  });
  Future<DocumentItemModel> updateAction({
    required String id,
    required String action,
    String collection = 'irs',
  });
  Future<DocumentItemModel> markDone({
    required String id,
    String collection = 'irs',
  });
  Future<void> archiveDocument({
    required String id,
    String collection = 'irs',
  });
  Future<void> unarchiveDocument({
    required String id,
    String collection = 'irs',
  });
  Future<Map<String, dynamic>> getReportsSummary({Map<String, dynamic>? query});
}

class DocumentRemoteDataSourceImpl implements DocumentRemoteDataSource {
  final ApiClient apiClient;

  DocumentRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<List<ProjectModel>> getProjects() async {
    final response = await apiClient.get(ApiConstants.projects);
    if (response.statusCode == 200 && response.data != null) {
      final raw = response.data['projects'];
      if (raw is Map) {
        return raw.values.map((v) => ProjectModel.fromJson(Map<String, dynamic>.from(v as Map))).toList();
      } else if (raw is List) {
        return raw.map((v) => ProjectModel.fromJson(Map<String, dynamic>.from(v as Map))).toList();
      }
    }
    return [];
  }

  @override
  Future<List<String>> getLocations(String project, {String? requestType}) async {
    final response = await apiClient.get(
      ApiConstants.locations,
      queryParameters: {
        'project': project,
        if (requestType != null) 'requestType': requestType,
      },
    );
    if (response.statusCode == 200 && response.data != null) {
      final locs = response.data['locations'];
      if (locs is List) {
        return locs.map((e) => e.toString()).toList();
      }
    }
    return [];
  }

  @override
  Future<Map<String, List<String>>> getGeneralDescriptions({
    required String requestType,
    required String department,
    required String project,
  }) async {
    final response = await apiClient.get(
      ApiConstants.generalDescriptions,
      queryParameters: {
        'requestType': requestType,
        'dept': department,
        'project': project,
      },
    );
    if (response.statusCode == 200 && response.data != null) {
      final base = (response.data['base'] as List?)?.map((e) => e.toString()).toList() ?? [];
      final floors = (response.data['floors'] as List?)?.map((e) => e.toString()).toList() ?? [];
      final levels = (response.data['levels'] as List?)?.map((e) => e.toString()).toList() ?? [];
      return {'base': base, 'floors': floors, 'levels': levels};
    }
    return {'base': [], 'floors': [], 'levels': []};
  }

  @override
  Future<List<DocumentItemModel>> getEngineerRecords({
    bool todayOnly = false,
    int page = 1,
    int pageSize = 50,
  }) async {
    final offset = (page - 1) * pageSize;
    final response = await apiClient.get(
      ApiConstants.engineerRecords,
      queryParameters: {
        'todayOnly': todayOnly ? 'true' : 'false',
        'pageSize': pageSize,
        'cursors': jsonEncode({'offset': offset}),
      },
    );
    if (response.statusCode == 200 && response.data != null) {
      final list = response.data['records'];
      if (list is List) {
        return list.map((e) => DocumentItemModel.fromJson(Map<String, dynamic>.from(e as Map))).toList();
      }
    }
    return [];
  }

  @override
  Future<DocumentItemModel> createInspectionRequest(Map<String, dynamic> payload) async {
    final response = await apiClient.post(ApiConstants.irs, data: payload);
    if ((response.statusCode == 200 || response.statusCode == 201) && response.data != null) {
      final item = response.data['item'];
      return DocumentItemModel.fromJson(Map<String, dynamic>.from(item as Map));
    }
    throw const ServerException(message: 'Failed to create inspection request');
  }

  @override
  Future<DocumentItemModel> createShopDrawing(Map<String, dynamic> payload) async {
    final response = await apiClient.post(ApiConstants.shopdrawings, data: payload);
    if ((response.statusCode == 200 || response.statusCode == 201) && response.data != null) {
      final item = response.data['item'];
      return DocumentItemModel.fromJson(Map<String, dynamic>.from(item as Map));
    }
    throw const ServerException(message: 'Failed to create shop drawing');
  }

  @override
  Future<DocumentItemModel> createRevision(Map<String, dynamic> payload) async {
    final response = await apiClient.post(ApiConstants.revs, data: payload);
    if ((response.statusCode == 200 || response.statusCode == 201) && response.data != null) {
      final item = response.data['item'];
      return DocumentItemModel.fromJson(Map<String, dynamic>.from(item as Map));
    }
    throw const ServerException(message: 'Failed to create revision');
  }

  DocumentSummaryEntity _parseSummary(Map<String, dynamic>? data) {
    if (data == null) {
      return const DocumentSummaryEntity(total: 0, pending: 0, completed: 0);
    }
    final byType = <String, int>{};
    if (data['byType'] is Map) {
      (data['byType'] as Map).forEach((k, v) => byType[k.toString()] = int.tryParse(v.toString()) ?? 0);
    }
    final byAction = <String, int>{};
    if (data['byAction'] is Map) {
      (data['byAction'] as Map).forEach((k, v) => byAction[k.toString()] = int.tryParse(v.toString()) ?? 0);
    }
    return DocumentSummaryEntity(
      total: int.tryParse(data['total']?.toString() ?? '') ?? 0,
      pending: int.tryParse(data['pending']?.toString() ?? '') ?? 0,
      completed: int.tryParse(data['completed']?.toString() ?? '') ?? 0,
      downloaded: int.tryParse(data['downloaded']?.toString() ?? '') ?? 0,
      byType: byType,
      byAction: byAction,
    );
  }

  @override
  Future<({List<DocumentItemModel> items, DocumentSummaryEntity summary, int total, int totalPages})> getDcQueue({
    Map<String, dynamic>? filters,
    int page = 1,
    int pageSize = 25,
  }) async {
    final q = {
      'page': page,
      'pageSize': pageSize,
      if (filters != null) ...filters,
    };
    final response = await apiClient.get(ApiConstants.dcQueue, queryParameters: q);
    if (response.statusCode == 200 && response.data != null) {
      final items = (response.data['items'] as List?)
              ?.map((e) => DocumentItemModel.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList() ??
          [];
      final summary = _parseSummary(response.data['summary'] as Map<String, dynamic>?);
      final total = int.tryParse(response.data['total']?.toString() ?? '') ?? items.length;
      final totalPages = int.tryParse(response.data['totalPages']?.toString() ?? '') ?? 1;
      return (items: items, summary: summary, total: total, totalPages: totalPages);
    }
    return (items: <DocumentItemModel>[], summary: const DocumentSummaryEntity(total: 0, pending: 0, completed: 0), total: 0, totalPages: 1);
  }

  @override
  Future<({List<DocumentItemModel> items, DocumentSummaryEntity summary, int total, int totalPages})> getDcArchive({
    Map<String, dynamic>? filters,
    int page = 1,
    int pageSize = 25,
  }) async {
    final q = {
      'page': page,
      'pageSize': pageSize,
      if (filters != null) ...filters,
    };
    final response = await apiClient.get(ApiConstants.dcArchive, queryParameters: q);
    if (response.statusCode == 200 && response.data != null) {
      final items = (response.data['archive'] as List?)
              ?.map((e) => DocumentItemModel.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList() ??
          [];
      final summary = _parseSummary(response.data['summary'] as Map<String, dynamic>?);
      final total = int.tryParse(response.data['total']?.toString() ?? '') ?? items.length;
      final totalPages = int.tryParse(response.data['totalPages']?.toString() ?? '') ?? 1;
      return (items: items, summary: summary, total: total, totalPages: totalPages);
    }
    return (items: <DocumentItemModel>[], summary: const DocumentSummaryEntity(total: 0, pending: 0, completed: 0), total: 0, totalPages: 1);
  }

  @override
  Future<DocumentItemModel> updateAction({
    required String id,
    required String action,
    String collection = 'irs',
  }) async {
    final response = await apiClient.post(
      ApiConstants.updateAction,
      data: {
        'uniqueId': id,
        'action': action,
        'collection': collection,
      },
    );
    if (response.statusCode == 200 && response.data != null) {
      return DocumentItemModel.fromJson(Map<String, dynamic>.from(response.data['item'] as Map));
    }
    throw const ServerException(message: 'Failed to update action');
  }

  @override
  Future<DocumentItemModel> markDone({
    required String id,
    String collection = 'irs',
  }) async {
    final response = await apiClient.post(
      '/$collection/mark-done',
      data: {'uniqueId': id},
    );
    if (response.statusCode == 200 && response.data != null) {
      return DocumentItemModel.fromJson(Map<String, dynamic>.from(response.data['item'] as Map));
    }
    throw const ServerException(message: 'Failed to mark document as done');
  }

  @override
  Future<void> archiveDocument({
    required String id,
    String collection = 'irs',
  }) async {
    await apiClient.post(
      ApiConstants.archive,
      data: {'uniqueId': id, 'collection': collection},
    );
  }

  @override
  Future<void> unarchiveDocument({
    required String id,
    String collection = 'irs',
  }) async {
    await apiClient.post(
      ApiConstants.unarchive,
      data: {'uniqueId': id, 'collection': collection},
    );
  }

  @override
  Future<Map<String, dynamic>> getReportsSummary({Map<String, dynamic>? query}) async {
    final response = await apiClient.get(
      ApiConstants.reportsSummary,
      queryParameters: query,
    );
    if (response.statusCode == 200 && response.data != null) {
      return Map<String, dynamic>.from(response.data as Map);
    }
    return {};
  }
}
