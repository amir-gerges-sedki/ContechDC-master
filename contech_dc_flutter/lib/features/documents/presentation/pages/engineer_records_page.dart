import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/contech_badge.dart';
import '../../../../core/widgets/contech_card.dart';
import '../../../../core/widgets/contech_text_field.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../cubit/engineer/engineer_cubit.dart';
import '../cubit/engineer/engineer_state.dart';
import '../widgets/document_detail_dialog.dart';

class EngineerRecordsPage extends StatefulWidget {
  final UserEntity user;

  const EngineerRecordsPage({super.key, required this.user});

  @override
  State<EngineerRecordsPage> createState() => _EngineerRecordsPageState();
}

class _EngineerRecordsPageState extends State<EngineerRecordsPage> {
  final _searchController = TextEditingController();
  String _selectedType = 'ALL';
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    context.read<EngineerCubit>().loadInitialData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EngineerCubit, EngineerState>(
      builder: (context, state) {
        final filtered = state.records.where((item) {
          if (_selectedType != 'ALL' && item.requestType != _selectedType) {
            return false;
          }
          if (_searchQuery.isNotEmpty) {
            final q = _searchQuery.toLowerCase();
            final matches = item.documentNumber.toLowerCase().contains(q) ||
                item.project.toLowerCase().contains(q) ||
                item.location.toLowerCase().contains(q) ||
                item.desc.toLowerCase().contains(q);
            if (!matches) return false;
          }
          return true;
        }).toList();

        return Scaffold(
          backgroundColor: AppColors.canvas,
          appBar: AppBar(
            title: const Text('My Submittals & History'),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                tooltip: 'Refresh Records',
                onPressed: () => context.read<EngineerCubit>().loadInitialData(),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Filter Card
                ContechCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: ContechTextField(
                              controller: _searchController,
                              hint: 'Search by document #, project, location or description...',
                              prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.textMuted),
                              onChanged: (val) => setState(() => _searchQuery = val.trim()),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Row(
                            children: [
                              const Text(
                                'Today Only',
                                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                              ),
                              const SizedBox(width: 6),
                              Switch(
                                value: state.todayOnly,
                                activeThumbColor: AppColors.accentCyan,
                                onChanged: (val) {
                                  context.read<EngineerCubit>().toggleTodayOnly(val);
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: ['ALL', 'IR', 'CPR', 'TR', 'SD', 'REVISION'].map((t) {
                            final isSel = _selectedType == t;
                            return Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: ChoiceChip(
                                label: Text(t, style: TextStyle(fontSize: 12, fontWeight: isSel ? FontWeight.w700 : FontWeight.w500)),
                                selected: isSel,
                                selectedColor: AppColors.primaryNavy,
                                labelStyle: TextStyle(color: isSel ? Colors.white : AppColors.textPrimary),
                                onSelected: (_) => setState(() => _selectedType = t),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Records List
                ContechCard(
                  title: 'Document Submissions (${filtered.length})',
                  subtitle: state.todayOnly ? 'Displaying today’s records' : 'All historical submittals',
                  child: state.status == EngineerStatus.loading
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.all(32),
                            child: CircularProgressIndicator(),
                          ),
                        )
                      : filtered.isEmpty
                          ? const Center(
                              child: Padding(
                                padding: EdgeInsets.all(32),
                                child: Text('No matching submittals found.', style: TextStyle(color: AppColors.textMuted)),
                              ),
                            )
                          : ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: filtered.length,
                              separatorBuilder: (_, _) => const Divider(height: 1, color: AppColors.border),
                              itemBuilder: (context, index) {
                                final item = filtered[index];
                                return ListTile(
                                  onTap: () {
                                    showDialog(
                                      context: context,
                                      builder: (ctx) => DocumentDetailDialog(item: item),
                                    );
                                  },
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  leading: ContechBadge.documentType(item.requestType),
                                  title: Row(
                                    children: [
                                      Text(
                                        item.documentNumber,
                                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.primaryNavy),
                                      ),
                                      const SizedBox(width: 8),
                                      ContechBadge.status(item.isDone),
                                      if (item.action != null && item.action!.isNotEmpty) ...[
                                        const SizedBox(width: 6),
                                        ContechBadge.action(item.action),
                                      ],
                                    ],
                                  ),
                                  subtitle: Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      '${item.project} • ${item.location.isNotEmpty ? item.location : item.department} • ${item.desc}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                                    ),
                                  ),
                                  trailing: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        DateFormatter.formatShort(item.effectiveDate),
                                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                                      ),
                                      const SizedBox(height: 2),
                                      const Icon(Icons.arrow_forward_ios, size: 12, color: AppColors.textMuted),
                                    ],
                                  ),
                                );
                              },
                            ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
