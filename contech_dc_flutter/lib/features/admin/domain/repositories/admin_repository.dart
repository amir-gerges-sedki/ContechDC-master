import '../../../../core/utils/result.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../documents/domain/entities/project_entity.dart';

abstract class AdminRepository {
  Future<Result<List<UserEntity>>> getUsers();
  Future<Result<UserEntity>> saveUser(Map<String, dynamic> userData);
  Future<Result<void>> deleteUser(String username);
  Future<Result<List<ProjectEntity>>> getProjects();
  Future<Result<ProjectEntity>> saveProject(Map<String, dynamic> projectData);
  Future<Result<void>> deleteProject(String projectName);
  Future<Result<Map<String, dynamic>>> getSystemInfo();
}
