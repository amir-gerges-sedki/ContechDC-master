import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../documents/domain/entities/project_entity.dart';
import '../../domain/repositories/admin_repository.dart';
import '../datasources/admin_remote_data_source.dart';

class AdminRepositoryImpl implements AdminRepository {
  final AdminRemoteDataSource remoteDataSource;

  AdminRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Result<List<UserEntity>>> getUsers() async {
    try {
      final list = await remoteDataSource.getUsers();
      return Result.success(list);
    } on ServerException catch (e) {
      return Result.error(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Result.error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<UserEntity>> saveUser(Map<String, dynamic> userData) async {
    try {
      final user = await remoteDataSource.saveUser(userData);
      return Result.success(user);
    } on ServerException catch (e) {
      return Result.error(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Result.error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> deleteUser(String username) async {
    try {
      await remoteDataSource.deleteUser(username);
      return Result.success(null);
    } on ServerException catch (e) {
      return Result.error(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Result.error(ServerFailure(e.toString()));
    }
  }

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
  Future<Result<ProjectEntity>> saveProject(Map<String, dynamic> projectData) async {
    try {
      final project = await remoteDataSource.saveProject(projectData);
      return Result.success(project);
    } on ServerException catch (e) {
      return Result.error(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Result.error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> deleteProject(String projectName) async {
    try {
      await remoteDataSource.deleteProject(projectName);
      return Result.success(null);
    } on ServerException catch (e) {
      return Result.error(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Result.error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> getSystemInfo() async {
    try {
      final info = await remoteDataSource.getSystemInfo();
      return Result.success(info);
    } on ServerException catch (e) {
      return Result.error(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Result.error(ServerFailure(e.toString()));
    }
  }
}
