import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/constants/app_colors.dart';
import 'core/network/api_client.dart';
import 'core/widgets/contech_drawer.dart';
import 'features/admin/presentation/pages/super_admin_panel_page.dart';
import 'features/auth/domain/entities/user_entity.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'features/documents/domain/repositories/document_repository.dart';
import 'features/documents/presentation/pages/create_inspection_page.dart';
import 'features/documents/presentation/pages/create_shop_drawing_page.dart';
import 'features/documents/presentation/pages/dc_archive_page.dart';
import 'features/documents/presentation/pages/dc_reports_page.dart';
import 'features/documents/presentation/pages/dc_workspace_page.dart';
import 'features/documents/presentation/pages/engineer_dashboard_page.dart';
import 'features/documents/presentation/pages/engineer_records_page.dart';

class AppShell extends StatefulWidget {
  final UserEntity user;
  final ApiClient apiClient;
  final DocumentRepository documentRepository;

  const AppShell({
    super.key,
    required this.user,
    required this.apiClient,
    required this.documentRepository,
  });

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late String _activeRoute;

  @override
  void initState() {
    super.initState();
    // Default route based on user role matching React app logic
    if (widget.user.isAdmin) {
      _activeRoute = '/admin';
    } else if (widget.user.isDc) {
      _activeRoute = '/dc/all';
    } else {
      _activeRoute = '/engineer';
    }
  }

  void _navigateTo(String route) {
    setState(() => _activeRoute = route);
  }

  Widget _buildContent() {
    if (_activeRoute == '/engineer') {
      return EngineerDashboardPage(
        user: widget.user,
        onNavigate: _navigateTo,
      );
    }
    if (_activeRoute.startsWith('/engineer/new-request')) {
      final isCpr = _activeRoute.contains('type=CPR');
      final isTr = _activeRoute.contains('type=TR');
      return CreateInspectionPage(
        user: widget.user,
        initialType: isCpr ? 'CPR' : (isTr ? 'TR' : 'IR'),
        onSuccess: () => _navigateTo('/engineer-records'),
      );
    }
    if (_activeRoute == '/engineer/new-sd') {
      return CreateShopDrawingPage(
        user: widget.user,
        onSuccess: () => _navigateTo('/engineer-records'),
      );
    }
    if (_activeRoute == '/engineer-records') {
      return EngineerRecordsPage(user: widget.user);
    }
    if (_activeRoute == '/dc/all') {
      return DcWorkspacePage(user: widget.user, apiClient: widget.apiClient, initialTypeFilter: 'ALL');
    }
    if (_activeRoute == '/dc/ir') {
      return DcWorkspacePage(user: widget.user, apiClient: widget.apiClient, initialTypeFilter: 'IR');
    }
    if (_activeRoute == '/dc/cpr') {
      return DcWorkspacePage(user: widget.user, apiClient: widget.apiClient, initialTypeFilter: 'CPR');
    }
    if (_activeRoute == '/dc/tr') {
      return DcWorkspacePage(user: widget.user, apiClient: widget.apiClient, initialTypeFilter: 'TR');
    }
    if (_activeRoute == '/dc/shopdrawings') {
      return DcWorkspacePage(user: widget.user, apiClient: widget.apiClient, initialTypeFilter: 'SD');
    }
    if (_activeRoute == '/dc/reports') {
      return DcReportsPage(user: widget.user, repository: widget.documentRepository);
    }
    if (_activeRoute == '/dc-archive') {
      return DcArchivePage(user: widget.user);
    }
    if (_activeRoute == '/admin') {
      return SuperAdminPanelPage(currentUser: widget.user);
    }
    return EngineerDashboardPage(user: widget.user, onNavigate: _navigateTo);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 900;

        final navDrawer = ContechNavDrawer(
          user: widget.user,
          activeRoute: _activeRoute,
          onNavigate: (route) {
            _navigateTo(route);
            if (!isDesktop) Navigator.of(context).pop();
          },
          onLogout: () => context.read<AuthCubit>().logout(),
        );

        if (isDesktop) {
          return Scaffold(
            backgroundColor: AppColors.canvas,
            body: Row(
              children: [
                navDrawer,
                const VerticalDivider(width: 1, thickness: 1, color: AppColors.border),
                Expanded(child: _buildContent()),
              ],
            ),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.canvas,
          drawer: Drawer(child: navDrawer),
          body: _buildContent(),
        );
      },
    );
  }
}
