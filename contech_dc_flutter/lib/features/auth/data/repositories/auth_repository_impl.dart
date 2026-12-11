import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;

  AuthRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Result<UserEntity>> login({
    required String username,
    required String password,
  }) async {
    try {
      final user = await remoteDataSource.login(username, password);
      return Result.success(user);
    } on UnauthorizedException catch (e) {
      return Result.error(UnauthorizedFailure(e.message));
    } on ServerException catch (e) {
      return Result.error(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Result.error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> logout() async {
    try {
      await remoteDataSource.logout();
      return Result.success(null);
    } catch (e) {
      return Result.error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<UserEntity>> checkSession() async {
    try {
      final user = await remoteDataSource.checkSession();
      return Result.success(user);
    } on UnauthorizedException catch (e) {
      return Result.error(UnauthorizedFailure(e.message));
    } on ServerException catch (e) {
      return Result.error(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Result.error(ServerFailure(e.toString()));
    }
  }

  @override
  UserEntity? getCachedUser() {
    return remoteDataSource.getCachedUser();
  }
}
