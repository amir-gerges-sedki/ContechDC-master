import 'package:shared_preferences/shared_preferences.dart';
import '../core/network/api_client.dart';
import '../features/admin/data/datasources/admin_remote_data_source.dart';
import '../features/admin/data/repositories/admin_repository_impl.dart';
import '../features/admin/domain/repositories/admin_repository.dart';
import '../features/admin/presentation/cubit/admin_cubit.dart';
import '../features/auth/data/datasources/auth_remote_data_source.dart';
import '../features/auth/data/repositories/auth_repository_impl.dart';
import '../features/auth/domain/repositories/auth_repository.dart';
import '../features/auth/domain/usecases/check_session_usecase.dart';
import '../features/auth/domain/usecases/login_usecase.dart';
import '../features/auth/domain/usecases/logout_usecase.dart';
import '../features/auth/presentation/cubit/auth_cubit.dart';
import '../features/documents/data/datasources/document_remote_data_source.dart';
import '../features/documents/data/repositories/document_repository_impl.dart';
import '../features/documents/domain/repositories/document_repository.dart';
import '../features/documents/presentation/cubit/archive/dc_archive_cubit.dart';
import '../features/documents/presentation/cubit/dc_queue/dc_queue_cubit.dart';
import '../features/documents/presentation/cubit/engineer/engineer_cubit.dart';

class ServiceLocator {
  static late final SharedPreferences prefs;
  static late final ApiClient apiClient;

  // Repositories
  static late final AuthRepository authRepository;
  static late final DocumentRepository documentRepository;
  static late final AdminRepository adminRepository;

  // UseCases
  static late final LoginUseCase loginUseCase;
  static late final LogoutUseCase logoutUseCase;
  static late final CheckSessionUseCase checkSessionUseCase;

  static Future<void> init() async {
    prefs = await SharedPreferences.getInstance();
    apiClient = ApiClient(prefs);

    // Auth
    final authRemoteDataSource = AuthRemoteDataSourceImpl(apiClient: apiClient, prefs: prefs);
    authRepository = AuthRepositoryImpl(remoteDataSource: authRemoteDataSource);
    loginUseCase = LoginUseCase(authRepository);
    logoutUseCase = LogoutUseCase(authRepository);
    checkSessionUseCase = CheckSessionUseCase(authRepository);

    // Documents
    final documentRemoteDataSource = DocumentRemoteDataSourceImpl(apiClient: apiClient);
    documentRepository = DocumentRepositoryImpl(remoteDataSource: documentRemoteDataSource);

    // Admin
    final adminRemoteDataSource = AdminRemoteDataSourceImpl(apiClient: apiClient);
    adminRepository = AdminRepositoryImpl(remoteDataSource: adminRemoteDataSource);
  }

  static AuthCubit createAuthCubit() {
    return AuthCubit(
      loginUseCase: loginUseCase,
      logoutUseCase: logoutUseCase,
      checkSessionUseCase: checkSessionUseCase,
      initialCachedUser: authRepository.getCachedUser(),
    );
  }

  static EngineerCubit createEngineerCubit() {
    return EngineerCubit(repository: documentRepository);
  }

  static DcQueueCubit createDcQueueCubit() {
    return DcQueueCubit(repository: documentRepository);
  }

  static DcArchiveCubit createDcArchiveCubit() {
    return DcArchiveCubit(repository: documentRepository);
  }

  static AdminCubit createAdminCubit() {
    return AdminCubit(repository: adminRepository);
  }
}
