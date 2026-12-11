import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/check_session_usecase.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final LoginUseCase loginUseCase;
  final LogoutUseCase logoutUseCase;
  final CheckSessionUseCase checkSessionUseCase;
  final UserEntity? initialCachedUser;

  AuthCubit({
    required this.loginUseCase,
    required this.logoutUseCase,
    required this.checkSessionUseCase,
    this.initialCachedUser,
  }) : super(initialCachedUser != null
            ? Authenticated(initialCachedUser)
            : AuthInitial());

  Future<void> checkSession() async {
    if (state is! Authenticated) {
      emit(const AuthLoading(message: 'Checking local secure session...'));
    }
    final result = await checkSessionUseCase();
    result.fold(
      onError: (failure) {
        emit(Unauthenticated(message: failure.message));
      },
      onSuccess: (user) {
        emit(Authenticated(user));
      },
    );
  }

  Future<void> login({
    required String username,
    required String password,
  }) async {
    emit(const AuthLoading(message: 'Authenticating credentials...'));
    final result = await loginUseCase(
      username: username,
      password: password,
    );
    result.fold(
      onError: (failure) {
        emit(AuthError(failure.message));
      },
      onSuccess: (user) {
        emit(Authenticated(user));
      },
    );
  }

  Future<void> logout() async {
    emit(const AuthLoading(message: 'Signing out...'));
    await logoutUseCase();
    emit(const Unauthenticated());
  }

  UserEntity? get currentUser {
    if (state is Authenticated) {
      return (state as Authenticated).user;
    }
    return initialCachedUser;
  }
}
