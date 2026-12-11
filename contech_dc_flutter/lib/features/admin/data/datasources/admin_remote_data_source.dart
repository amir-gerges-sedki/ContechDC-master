import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../documents/data/models/project_model.dart';

abstract class AdminRemoteDataSource {
  Future<List<UserModel>> getUsers();
  Future<UserModel> saveUser(Map<String, dynamic> userData);
  Future<void> deleteUser(String username);
  Future<List<ProjectModel>> getProjects();
  Future<ProjectModel> saveProject(Map<String, dynamic> projectData);
  Future<void> deleteProject(String projectName);
  Future<Map<String, dynamic>> getSystemInfo();
}

class AdminRemoteDataSourceImpl implements AdminRemoteDataSource {
  final ApiClient apiClient;

  AdminRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<List<UserModel>> getUsers() async {
    final response = await apiClient.get(ApiConstants.adminUsers);
    if (response.statusCode == 200 && response.data != null) {
      final list = response.data['users'];
      if (list is List) {
        return list.map((e) => UserModel.fromJson(Map<String, dynamic>.from(e as Map))).toList();
      }
    }
    return [];
  }

  @override
  Future<UserModel> saveUser(Map<String, dynamic> userData) async {
    final response = await apiClient.post(ApiConstants.adminUsers, data: userData);
    if ((response.statusCode == 200 || response.statusCode == 201) && response.data != null) {
      return UserModel.fromJson(Map<String, dynamic>.from(response.data['user'] as Map));
    }
    throw const ServerException(message: 'Failed to save user account');
  }

  @override
  Future<void> deleteUser(String username) async {
    await apiClient.delete('${ApiConstants.adminUsers}/$username');
  }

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
  Future<ProjectModel> saveProject(Map<String, dynamic> projectData) async {
    final response = await apiClient.post(ApiConstants.projects, data: projectData);
    if (response.statusCode == 200 && response.data != null) {
      return ProjectModel.fromJson(Map<String, dynamic>.from(response.data['project'] as Map));
    }
    throw const ServerException(message: 'Failed to save project');
  }

  @override
  Future<void> deleteProject(String projectName) async {
    await apiClient.delete('${ApiConstants.projects}/$projectName');
  }

  @override
  Future<Map<String, dynamic>> getSystemInfo() async {
    final response = await apiClient.get(ApiConstants.adminSystemInfo);
    if (response.statusCode == 200 && response.data != null) {
      return Map<String, dynamic>.from(response.data as Map);
    }
    return {};
  }
}
