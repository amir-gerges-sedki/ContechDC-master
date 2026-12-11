import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../../features/auth/domain/entities/user_entity.dart';

class ContechNavDrawer extends StatelessWidget {
  final UserEntity user;
  final String activeRoute;
  final ValueChanged<String> onNavigate;
  final VoidCallback onLogout;

  const ContechNavDrawer({
    super.key,
    required this.user,
    required this.activeRoute,
    required this.onNavigate,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final isAdmin = user.isAdmin;
    final isDc = user.isDc || isAdmin;
    final isEngineer = user.isEngineer || user.isHead;

    return Container(
      width: 270,
      color: AppColors.primaryNavy,
      child: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppColors.accentCyan.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.accentCyan.withOpacity(0.3)),
                    ),
                    child: const Center(
                      child: Text(
                        'C',
                        style: TextStyle(
                          color: AppColors.accentCyan,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CONTECH DC',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                          ),
                        ),
                        Text(
                          'Document Control',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(color: Color(0xFF1E293B), height: 1),

            // Navigation Items
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                children: [
                  // Engineer Sections
                  if (isEngineer) ...[
                    _sectionHeader('ENGINEER WORKSPACE'),
                    _navItem(
                      icon: Icons.dashboard_outlined,
                      title: 'Engineer Dashboard',
                      route: '/engineer',
                    ),
                    _navItem(
                      icon: Icons.note_add_outlined,
                      title: 'Submit Request',
                      route: '/engineer/new-request',
                    ),
                    _navItem(
                      icon: Icons.architecture_outlined,
                      title: 'Submit Shop Drawing',
                      route: '/engineer/new-sd',
                    ),
                    _navItem(
                      icon: Icons.table_view_outlined,
                      title: 'My Records & History',
                      route: '/engineer-records',
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Document Controller Sections
                  if (isDc) ...[
                    _sectionHeader('DOCUMENT CONTROL'),
                    _navItem(
                      icon: Icons.inbox_outlined,
                      title: 'DC Queue (All)',
                      route: '/dc/all',
                    ),
                    _navItem(
                      icon: Icons.assignment_outlined,
                      title: 'Inspection Requests (IR)',
                      route: '/dc/ir',
                    ),
                    _navItem(
                      icon: Icons.water_drop_outlined,
                      title: 'Pouring Requests (CPR)',
                      route: '/dc/cpr',
                    ),
                    _navItem(
                      icon: Icons.science_outlined,
                      title: 'Test Reports (TR)',
                      route: '/dc/tr',
                    ),
                    _navItem(
                      icon: Icons.draw_outlined,
                      title: 'Shop Drawings (SD)',
                      route: '/dc/shopdrawings',
                    ),
                    _navItem(
                      icon: Icons.bar_chart_outlined,
                      title: 'Reports & Export',
                      route: '/dc/reports',
                    ),
                    _navItem(
                      icon: Icons.archive_outlined,
                      title: 'Archive Register',
                      route: '/dc-archive',
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Admin Sections
                  if (isAdmin) ...[
                    _sectionHeader('ADMINISTRATION'),
                    _navItem(
                      icon: Icons.admin_panel_settings_outlined,
                      title: 'Super Admin Panel',
                      route: '/admin',
                    ),
                  ],
                ],
              ),
            ),

            // User Info & Logout
            const Divider(color: Color(0xFF1E293B), height: 1),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: AppColors.secondaryNavy,
                    child: Text(
                      user.username.isNotEmpty ? user.username[0].toUpperCase() : 'U',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.username,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${user.role.toUpperCase()} • ${user.department}',
                          style: const TextStyle(
                            color: AppColors.accentCyan,
                            fontSize: 11,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.logout, color: AppColors.textMuted, size: 20),
                    tooltip: 'Sign Out',
                    onPressed: onLogout,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
      child: Text(
        title,
        style: const TextStyle(
          color: Color(0xFF64748B),
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.0,
        ),
      ),
    );
  }

  Widget _navItem({
    required IconData icon,
    required String title,
    required String route,
  }) {
    final isSelected = activeRoute == route;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: isSelected ? AppColors.accentCyan.withOpacity(0.15) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: () => onNavigate(route),
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              border: isSelected
                  ? const Border(left: BorderSide(color: AppColors.accentCyan, width: 3))
                  : null,
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: isSelected ? AppColors.accentCyan : const Color(0xFF94A3B8),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: isSelected ? Colors.white : const Color(0xFFCBD5E1),
                      fontSize: 13,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
