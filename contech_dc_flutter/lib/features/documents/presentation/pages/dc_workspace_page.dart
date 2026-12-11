import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/widgets/contech_badge.dart';
import '../../../../core/widgets/contech_card.dart';
import '../../../../core/widgets/contech_text_field.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../cubit/dc_queue/dc_queue_cubit.dart';
import '../cubit/dc_queue/dc_queue_state.dart';
import '../widgets/action_selector_dialog.dart';
import '../widgets/document_detail_dialog.dart';
import '../widgets/summary_cards_row.dart';

class DcWorkspacePage extends StatefulWidget {
  final UserEntity user;
  final ApiClient apiClient;
  final String? initialTypeFilter;

  const DcWorkspacePage({
    super.key,
    required this.user,
    required this.apiClient,
    this.initialTypeFilter,
  });

  @override
  State<DcWorkspacePage> createState() => _DcWorkspacePageState();
}

class _DcWorkspacePageState extends State<DcWorkspacePage> {
  final _searchController = TextEditingController();
  late String _selectedType;
  String _selectedStatus = 'all';

  @override
  void initState() {
    super.initState();
    _selectedType = widget.initialTypeFilter ?? 'ALL';
    _loadQueue();
  }

  void _loadQueue({int page = 1}) {
    final filters = <String, dynamic>{
      if (_selectedType != 'ALL') 'type': _selectedType,
      if (_selectedStatus != 'all') 'status': _selectedStatus,
      if (_searchController.text.trim().isNotEmpty) 'search': _searchController.text.trim(),
    };
    context.read<DcQueueCubit>().loadQueue(newFilters: filters, page: page);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DcQueueCubit, DcQueueState>(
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
        final items = state.items;

        return Scaffold(
          backgroundColor: AppColors.canvas,
          appBar: AppBar(
            title: const Text('Document Control Workspace'),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                tooltip: 'Refresh Queue',
                onPressed: () => _loadQueue(page: state.currentPage),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Summary Cards
                SummaryCardsRow(summary: state.summary),
                const SizedBox(height: 20),

                // Filters Toolbar Card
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
                              hint: 'Search document #, project, discipline, description...',
                              prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.textMuted),
                              onChanged: (_) => _loadQueue(),
                            ),
                          ),
                          const SizedBox(width: 12),
                          DropdownButton<String>(
                            value: _selectedStatus,
                            underline: const SizedBox(),
                            items: const [
                              DropdownMenuItem(value: 'all', child: Text('Status: All')),
                              DropdownMenuItem(value: 'pending', child: Text('Status: Pending')),
                              DropdownMenuItem(value: 'completed', child: Text('Status: Completed')),
                            ],
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _selectedStatus = val);
                                _loadQueue();
                              }
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: ['ALL', 'IR', 'CPR', 'TR', 'SD', 'REVISION'].map((type) {
                            final isSel = _selectedType == type;
                            return Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: ChoiceChip(
                                label: Text(type, style: TextStyle(fontSize: 12, fontWeight: isSel ? FontWeight.w700 : FontWeight.w500)),
                                selected: isSel,
                                selectedColor: AppColors.primaryNavy,
                                labelStyle: TextStyle(color: isSel ? Colors.white : AppColors.textPrimary),
                                onSelected: (_) {
                                  setState(() => _selectedType = type);
                                  _loadQueue();
                                },
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Queue Table/List Card
                ContechCard(
                  title: 'Controlled Queue (${state.total} records)',
                  subtitle: 'Page ${state.currentPage} of ${state.totalPages}',
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left),
                        onPressed: state.currentPage > 1 ? () => _loadQueue(page: state.currentPage - 1) : null,
                      ),
                      Text('${state.currentPage} / ${state.totalPages}', style: const TextStyle(fontSize: 12)),
                      IconButton(
                        icon: const Icon(Icons.chevron_right),
                        onPressed: state.currentPage < state.totalPages ? () => _loadQueue(page: state.currentPage + 1) : null,
                      ),
                    ],
                  ),
                  child: state.status == DcQueueStatus.loading && items.isEmpty
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.all(48),
                            child: CircularProgressIndicator(),
                          ),
                        )
                      : items.isEmpty
                          ? const Center(
                              child: Padding(
                                padding: EdgeInsets.all(48),
                                child: Text('No documents matching filters found in queue.', style: TextStyle(color: AppColors.textMuted)),
                              ),
                            )
                          : ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: items.length,
                              separatorBuilder: (_, _) => const Divider(height: 1, color: AppColors.border),
                              itemBuilder: (context, index) {
                                final item = items[index];
                                final isUpdating = state.updatingItemId == item.id;

                                return Container(
                                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      ContechBadge.documentType(item.requestType),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Text(
                                                  item.documentNumber,
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.w800,
                                                    fontSize: 14,
                                                    color: AppColors.primaryNavy,
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                ContechBadge.status(item.isDone),
                                                if (item.action != null && item.action!.isNotEmpty) ...[
                                                  const SizedBox(width: 6),
                                                  ContechBadge.action(item.action),
                                                ],
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              '${item.project} • ${item.department} • ${item.location.isNotEmpty ? item.location : 'Site'}',
                                              style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                                color: AppColors.textSecondary,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              item.desc,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 12),

                                      // Actions Toolbar
                                      if (isUpdating)
                                        const SizedBox(
                                          width: 24,
                                          height: 24,
                                          child: CircularProgressIndicator(strokeWidth: 2),
                                        )
                                      else
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            // Assign Action
                                            IconButton(
                                              icon: const Icon(Icons.rate_review_outlined, size: 20, color: AppColors.primaryNavy),
                                              tooltip: 'Assign Action (A/B/C/D)',
                                              onPressed: () {
                                                showDialog(
                                                  context: context,
                                                  builder: (ctx) => ActionSelectorDialog(
                                                    item: item,
                                                    onActionSelected: (code) {
                                                      final collection = item.isRevision ? 'revs' : (item.sdNo != null ? 'shopdrawings' : 'irs');
                                                      context.read<DcQueueCubit>().updateAction(
                                                            id: item.id,
                                                            action: code,
                                                            collection: collection,
                                                          );
                                                    },
                                                  ),
                                                );
                                              },
                                            ),

                                            // Mark Done
                                            if (!item.isDone)
                                              IconButton(
                                                icon: const Icon(Icons.check_circle_outline, size: 20, color: AppColors.statusCompleted),
                                                tooltip: 'Mark Completed',
                                                onPressed: () {
                                                  final collection = item.isRevision ? 'revs' : (item.sdNo != null ? 'shopdrawings' : 'irs');
                                                  context.read<DcQueueCubit>().markDone(id: item.id, collection: collection);
                                                },
                                              ),

                                            // Archive
                                            IconButton(
                                              icon: const Icon(Icons.archive_outlined, size: 20, color: AppColors.textMuted),
                                              tooltip: 'Move to Archive',
                                              onPressed: () {
                                                final collection = item.isRevision ? 'revs' : (item.sdNo != null ? 'shopdrawings' : 'irs');
                                                context.read<DcQueueCubit>().archiveDocument(id: item.id, collection: collection);
                                              },
                                            ),

                                            // Details
                                            IconButton(
                                              icon: const Icon(Icons.info_outline, size: 20, color: AppColors.textSecondary),
                                              tooltip: 'View Document Details',
                                              onPressed: () {
                                                showDialog(
                                                  context: context,
                                                  builder: (ctx) => DocumentDetailDialog(
                                                    item: item,
                                                    onAssignAction: () {
                                                      showDialog(
                                                        context: context,
                                                        builder: (ctx) => ActionSelectorDialog(
                                                          item: item,
                                                          onActionSelected: (code) {
                                                            final collection = item.isRevision ? 'revs' : (item.sdNo != null ? 'shopdrawings' : 'irs');
                                                            context.read<DcQueueCubit>().updateAction(
                                                                  id: item.id,
                                                                  action: code,
                                                                  collection: collection,
                                                                );
                                                          },
                                                        ),
                                                      );
                                                    },
                                                    onMarkDone: () {
                                                      final collection = item.isRevision ? 'revs' : (item.sdNo != null ? 'shopdrawings' : 'irs');
                                                      context.read<DcQueueCubit>().markDone(id: item.id, collection: collection);
                                                    },
                                                    onArchive: () {
                                                      final collection = item.isRevision ? 'revs' : (item.sdNo != null ? 'shopdrawings' : 'irs');
                                                      context.read<DcQueueCubit>().archiveDocument(id: item.id, collection: collection);
                                                    },
                                                  ),
                                                );
                                              },
                                            ),
                                          ],
                                        ),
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
