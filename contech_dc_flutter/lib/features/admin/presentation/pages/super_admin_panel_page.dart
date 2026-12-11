import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/contech_badge.dart';
import '../../../../core/widgets/contech_button.dart';
import '../../../../core/widgets/contech_card.dart';
import '../../../../core/widgets/contech_text_field.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../cubit/admin_cubit.dart';
import '../cubit/admin_state.dart';

class SuperAdminPanelPage extends StatefulWidget {
  final UserEntity currentUser;

  const SuperAdminPanelPage({super.key, required this.currentUser});

  @override
  State<SuperAdminPanelPage> createState() => _SuperAdminPanelPageState();
}

class _SuperAdminPanelPageState extends State<SuperAdminPanelPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    context.read<AdminCubit>().loadAdminData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showAddUserDialog() {
    final usernameController = TextEditingController();
    final passwordController = TextEditingController();
    final phoneController = TextEditingController();
    String selectedRole = 'engineer';
    String selectedDept = 'Civil';
    final List<String> allowedTypes = ['ir', 'cpr'];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => AlertDialog(
          title: const Text('Provision User Account', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ContechTextField(
                  controller: usernameController,
                  label: 'Username',
                  hint: 'e.g. jsmith',
                ),
                const SizedBox(height: 12),
                ContechTextField(
                  controller: passwordController,
                  label: 'Password',
                  hint: 'Minimum 6 characters',
                  obscureText: true,
                ),
                const SizedBox(height: 12),
                ContechTextField(
                  controller: phoneController,
                  label: 'Phone (Optional)',
                  hint: '+20 100 000 0000',
                ),
                const SizedBox(height: 12),
                const Text('ROLE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  value: selectedRole,
                  decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 10)),
                  items: const [
                    DropdownMenuItem(value: 'engineer', child: Text('Engineer')),
                    DropdownMenuItem(value: 'dc', child: Text('Document Controller (DC)')),
                    DropdownMenuItem(value: 'head', child: Text('Department Head')),
                    DropdownMenuItem(value: 'admin', child: Text('Administrator')),
                  ],
                  onChanged: (val) {
                    if (val != null) setModalState(() => selectedRole = val);
                  },
                ),
                if (selectedRole == 'engineer' || selectedRole == 'head') ...[
                  const SizedBox(height: 12),
                  const Text('DISCIPLINE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    value: selectedDept,
                    decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 10)),
                    items: AppStrings.departments.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                    onChanged: (val) {
                      if (val != null) setModalState(() => selectedDept = val);
                    },
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final uname = usernameController.text.trim();
                final pass = passwordController.text;
                if (uname.isEmpty || pass.length < 6) return;

                final success = await context.read<AdminCubit>().saveUser({
                  'username': uname,
                  'password': pass,
                  'phone': phoneController.text.trim(),
                  'role': selectedRole,
                  'department': selectedRole == 'engineer' ? selectedDept : 'N/A',
                  'allowedRequestTypes': allowedTypes,
                });
                if (success && mounted) Navigator.pop(ctx);
              },
              child: const Text('Provision Account'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddProjectDialog() {
    final nameController = TextEditingController();
    final descController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create New Project', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ContechTextField(
              controller: nameController,
              label: 'Project Name / Code',
              hint: 'e.g. BADYA-OCTOBER or PRJ-01',
            ),
            const SizedBox(height: 14),
            ContechTextField(
              controller: descController,
              label: 'Project Scope / Description',
              hint: 'Brief details on project site and buildings...',
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final name = nameController.text.trim();
              if (name.isEmpty) return;

              final success = await context.read<AdminCubit>().saveProject({
                'name': name,
                'description': descController.text.trim(),
              });
              if (success && mounted) Navigator.pop(ctx);
            },
            child: const Text('Save Project'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AdminCubit, AdminState>(
      listener: (context, state) {
        if (state.successMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.successMessage!), backgroundColor: AppColors.success),
          );
        }
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage!), backgroundColor: AppColors.error),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.canvas,
          appBar: AppBar(
            title: const Text('Super Admin Panel'),
            bottom: TabBar(
              controller: _tabController,
              indicatorColor: AppColors.accentCyan,
              labelColor: Colors.white,
              unselectedLabelColor: const Color(0xFF94A3B8),
              tabs: const [
                Tab(icon: Icon(Icons.dashboard_outlined, size: 18), text: 'System Dashboard'),
                Tab(icon: Icon(Icons.people_outline, size: 18), text: 'User Management'),
                Tab(icon: Icon(Icons.business_outlined, size: 18), text: 'Projects'),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () => context.read<AdminCubit>().loadAdminData(),
              ),
            ],
          ),
          body: TabBarView(
            controller: _tabController,
            children: [
              // Tab 1: System Info
              _buildSystemInfoTab(state),

              // Tab 2: User Management
              _buildUsersTab(state),

              // Tab 3: Projects Management
              _buildProjectsTab(state),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSystemInfoTab(AdminState state) {
    final counts = state.systemInfo['counts'] as Map<String, dynamic>? ?? {};

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ContechCard(
            title: 'System & Database Health',
            subtitle: 'Contech DC SQLite local environment status',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _infoRow('Version', state.systemInfo['version']?.toString() ?? '2.0.0'),
                _infoRow('Database Engine', state.systemInfo['database']?.toString() ?? 'SQLite'),
                _infoRow('Environment', state.systemInfo['environment']?.toString() ?? 'Development'),
                _infoRow('Uptime', '${state.systemInfo['uptime']?.toString() ?? '0'} seconds'),
                _infoRow('Storage File', state.systemInfo['databasePath']?.toString() ?? 'Local SQLite'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          ContechCard(
            title: 'Registered Record Counts',
            subtitle: 'Live counts in database tables',
            child: Column(
              children: counts.entries.map((e) {
                return _infoRow('Collection: ${e.key.toUpperCase()}', '${e.value} records');
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUsersTab(AdminState state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Provisioned Accounts (${state.users.length})',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.primaryNavy),
              ),
              ContechButton(
                label: 'Add New User',
                icon: Icons.person_add,
                onPressed: _showAddUserDialog,
              ),
            ],
          ),
          const SizedBox(height: 16),
          ContechCard(
            child: state.users.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: Text('No users found', style: TextStyle(color: AppColors.textMuted))),
                  )
                : ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: state.users.length,
                    separatorBuilder: (_, _) => const Divider(height: 1, color: AppColors.border),
                    itemBuilder: (context, index) {
                      final u = state.users[index];
                      final isMe = u.username.toLowerCase() == widget.currentUser.username.toLowerCase();

                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppColors.primaryNavy,
                          child: Text(
                            u.username.isNotEmpty ? u.username[0].toUpperCase() : 'U',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                          ),
                        ),
                        title: Row(
                          children: [
                            Text(u.username, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                            const SizedBox(width: 8),
                            ContechBadge(
                              label: u.role.toUpperCase(),
                              backgroundColor: u.isAdmin ? const Color(0xFFFEE2E2) : const Color(0xFFDBEAFE),
                              textColor: u.isAdmin ? const Color(0xFFB91C1C) : const Color(0xFF1D4ED8),
                            ),
                          ],
                        ),
                        subtitle: Text(
                          'Discipline: ${u.department} • Phone: ${u.phone.isNotEmpty ? u.phone : 'N/A'}',
                          style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                        ),
                        trailing: isMe
                            ? const Text('(You)', style: TextStyle(fontSize: 12, color: AppColors.accentCyan))
                            : IconButton(
                                icon: const Icon(Icons.delete_outline, size: 20, color: AppColors.error),
                                tooltip: 'Delete User Account',
                                onPressed: () {
                                  context.read<AdminCubit>().deleteUser(u.username);
                                },
                              ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildProjectsTab(AdminState state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Managed Construction Projects (${state.projects.length})',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.primaryNavy),
              ),
              ContechButton(
                label: 'Add Project',
                icon: Icons.add_business,
                onPressed: _showAddProjectDialog,
              ),
            ],
          ),
          const SizedBox(height: 16),
          ContechCard(
            child: state.projects.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: Text('No projects registered yet.', style: TextStyle(color: AppColors.textMuted))),
                  )
                : ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: state.projects.length,
                    separatorBuilder: (_, _) => const Divider(height: 1, color: AppColors.border),
                    itemBuilder: (context, index) {
                      final p = state.projects[index];

                      return ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.accentCyan.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.apartment, color: AppColors.accentCyan, size: 22),
                        ),
                        title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                        subtitle: Text(
                          p.description.isNotEmpty ? p.description : 'Active site workspace',
                          style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, size: 20, color: AppColors.error),
                          tooltip: 'Delete Project',
                          onPressed: () {
                            context.read<AdminCubit>().deleteProject(p.name);
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textMuted, fontWeight: FontWeight.w600)),
          Text(value, style: const TextStyle(fontSize: 13, color: AppColors.primaryNavy, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
