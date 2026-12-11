import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/contech_badge.dart';
import '../../../../core/widgets/contech_button.dart';
import '../../../../core/widgets/contech_card.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../cubit/engineer/engineer_cubit.dart';
import '../cubit/engineer/engineer_state.dart';
import '../widgets/document_detail_dialog.dart';

class EngineerDashboardPage extends StatefulWidget {
  final UserEntity user;
  final ValueChanged<String> onNavigate;

  const EngineerDashboardPage({
    super.key,
    required this.user,
    required this.onNavigate,
  });

  @override
  State<EngineerDashboardPage> createState() => _EngineerDashboardPageState();
}

class _EngineerDashboardPageState extends State<EngineerDashboardPage> {
  @override
  void initState() {
    super.initState();
    context.read<EngineerCubit>().loadInitialData();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EngineerCubit, EngineerState>(
      builder: (context, state) {
        final recentRecords = state.records.take(8).toList();

        return RefreshIndicator(
          onRefresh: () => context.read<EngineerCubit>().loadInitialData(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Welcome Banner
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primaryNavy, AppColors.secondaryNavy],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'ENGINEER WORKSPACE',
                              style: TextStyle(
                                color: AppColors.accentCyan,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Welcome, ${widget.user.fullname.isNotEmpty ? widget.user.fullname : widget.user.username}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Discipline: ${widget.user.department} • Submit and track controlled site requests.',
                              style: const TextStyle(
                                color: Color(0xFF94A3B8),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Quick Action Cards
                const Text(
                  'CREATE NEW WORK SUBMITTAL',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textMuted,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 12),

                LayoutBuilder(
                  builder: (context, constraints) {
                    final isNarrow = constraints.maxWidth < 650;
                    final cardWidth = isNarrow ? (constraints.maxWidth - 12) / 2 : (constraints.maxWidth - 24) / 3;

                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        SizedBox(
                          width: cardWidth,
                          child: _actionCard(
                            title: 'Inspection Request (IR)',
                            subtitle: 'Standard site work inspection submittal',
                            badge: 'IR',
                            badgeColor: AppColors.badgeIr,
                            icon: Icons.assignment_outlined,
                            onTap: () => widget.onNavigate('/engineer/new-request?type=IR'),
                          ),
                        ),
                        SizedBox(
                          width: cardWidth,
                          child: _actionCard(
                            title: 'Concrete Pouring (CPR)',
                            subtitle: 'Pre-pour concrete check and clearance',
                            badge: 'CPR',
                            badgeColor: AppColors.badgeCpr,
                            icon: Icons.water_drop_outlined,
                            onTap: () => widget.onNavigate('/engineer/new-request?type=CPR'),
                          ),
                        ),
                        SizedBox(
                          width: cardWidth,
                          child: _actionCard(
                            title: 'Shop Drawing (SD)',
                            subtitle: 'Discipline drawing register submittal',
                            badge: 'SD',
                            badgeColor: AppColors.badgeSd,
                            icon: Icons.draw_outlined,
                            onTap: () => widget.onNavigate('/engineer/new-sd'),
                          ),
                        ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 28),

                // Recent Records Section
                ContechCard(
                  title: 'Recent Submissions',
                  subtitle: 'Latest site submittals under your profile',
                  trailing: ContechButton(
                    label: 'View All Records',
                    variant: ContechButtonVariant.outline,
                    icon: Icons.arrow_forward,
                    height: 34,
                    onPressed: () => widget.onNavigate('/engineer-records'),
                  ),
                  child: state.status == EngineerStatus.loading && state.records.isEmpty
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.all(32),
                            child: CircularProgressIndicator(),
                          ),
                        )
                      : recentRecords.isEmpty
                          ? Padding(
                              padding: const EdgeInsets.all(32),
                              child: Column(
                                children: [
                                  const Icon(Icons.note_add_outlined, size: 40, color: AppColors.textMuted),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'No submittals found yet',
                                    style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'Use the actions above to submit your first inspection or shop drawing.',
                                    style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            )
                          : Column(
                              children: recentRecords.map((item) {
                                return InkWell(
                                  onTap: () {
                                    showDialog(
                                      context: context,
                                      builder: (ctx) => DocumentDetailDialog(item: item),
                                    );
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                                    decoration: const BoxDecoration(
                                      border: Border(bottom: BorderSide(color: AppColors.border, width: 0.8)),
                                    ),
                                    child: Row(
                                      children: [
                                        ContechBadge.documentType(item.requestType),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                item.documentNumber,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 13.5,
                                                  color: AppColors.primaryNavy,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                '${item.project} • ${item.location.isNotEmpty ? item.location : item.department} • ${item.desc}',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: AppColors.textMuted,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        ContechBadge.status(item.isDone),
                                        if (item.action != null && item.action!.isNotEmpty) ...[
                                          const SizedBox(width: 8),
                                          ContechBadge.action(item.action),
                                        ],
                                        const SizedBox(width: 12),
                                        Text(
                                          DateFormatter.formatShort(item.effectiveDate),
                                          style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                                        ),
                                        const Icon(Icons.chevron_right, size: 18, color: AppColors.textMuted),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _actionCard({
    required String title,
    required String subtitle,
    required String badge,
    required Color badgeColor,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: badgeColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(icon, color: badgeColor, size: 20),
                  ),
                  ContechBadge(
                    label: badge,
                    backgroundColor: badgeColor,
                    textColor: Colors.white,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryNavy,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.textMuted,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
