import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'app_shell.dart';
import 'core/constants/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'di/injection_container.dart';
import 'features/admin/presentation/cubit/admin_cubit.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'features/auth/presentation/cubit/auth_state.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/documents/presentation/cubit/archive/dc_archive_cubit.dart';
import 'features/documents/presentation/cubit/dc_queue/dc_queue_cubit.dart';
import 'features/documents/presentation/cubit/engineer/engineer_cubit.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ServiceLocator.init();
  runApp(const ContechApp());
}

class ContechApp extends StatelessWidget {
  const ContechApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(
          create: (_) => ServiceLocator.createAuthCubit()..checkSession(),
        ),
        BlocProvider<EngineerCubit>(
          create: (_) => ServiceLocator.createEngineerCubit(),
        ),
        BlocProvider<DcQueueCubit>(
          create: (_) => ServiceLocator.createDcQueueCubit(),
        ),
        BlocProvider<DcArchiveCubit>(
          create: (_) => ServiceLocator.createDcArchiveCubit(),
        ),
        BlocProvider<AdminCubit>(
          create: (_) => ServiceLocator.createAdminCubit(),
        ),
      ],
      child: MaterialApp(
        title: 'Contech DC - Document Control Workspace',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const AuthGate(),
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        if (state is Authenticated) {
          return AppShell(
            user: state.user,
            apiClient: ServiceLocator.apiClient,
            documentRepository: ServiceLocator.documentRepository,
          );
        }

        if (state is AuthLoading && state.message?.contains('local') == true) {
          return Scaffold(
            backgroundColor: AppColors.canvas,
            body: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryNavy.withOpacity(0.05),
                      blurRadius: 15,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.primaryNavy,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Center(
                        child: Text(
                          'C',
                          style: TextStyle(
                            color: AppColors.accentCyan,
                            fontWeight: FontWeight.w900,
                            fontSize: 18,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Preparing workspace',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryNavy,
                          ),
                        ),
                        Text(
                          'Verifying local session...',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return LoginPage(apiClient: ServiceLocator.apiClient);
      },
    );
  }
}
