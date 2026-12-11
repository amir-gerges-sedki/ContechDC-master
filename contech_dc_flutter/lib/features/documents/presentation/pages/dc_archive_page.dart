import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/contech_badge.dart';
import '../../../../core/widgets/contech_button.dart';
import '../../../../core/widgets/contech_card.dart';
import '../../../../core/widgets/contech_text_field.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../cubit/archive/dc_archive_cubit.dart';
import '../cubit/archive/dc_archive_state.dart';
import '../widgets/document_detail_dialog.dart';

class DcArchivePage extends StatefulWidget {
  final UserEntity user;

  const DcArchivePage({super.key, required this.user});

  @override
  State<DcArchivePage> createState() => _DcArchivePageState();
}

class _DcArchivePageState extends State<DcArchivePage> {
  final _searchController = TextEditingController();
  String _selectedType = 'ALL';

  @override
  void initState() {
    super.initState();
    _loadArchive();
  }

  void _loadArchive({int page = 1}) {
    final filters = <String, dynamic>{
      if (_selectedType != 'ALL') 'type': _selectedType,
      if (_searchController.text.trim().isNotEmpty) 'search': _searchController.text.trim(),
    };
    context.read<DcArchiveCubit>().loadArchive(newFilters: filters, page: page);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DcArchiveCubit, DcArchiveState>(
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
            title: const Text('DC Archive Register'),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                tooltip: 'Refresh Archive',
                onPressed: () => _loadArchive(page: state.currentPage),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Filter Toolbar
                ContechCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ContechTextField(
                        controller: _searchController,
                        hint: 'Search archived submittal #, project, location...',
                        prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.textMuted),
                        onChanged: (_) => _loadArchive(),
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
                                  _loadArchive();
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

                // Archive Card
                ContechCard(
                  title: 'Archived Documents (${state.total} records)',
                  subtitle: 'Historical and closed submittal files',
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left),
                        onPressed: state.currentPage > 1 ? () => _loadArchive(page: state.currentPage - 1) : null,
                      ),
                      Text('${state.currentPage} / ${state.totalPages}', style: const TextStyle(fontSize: 12)),
                      IconButton(
                        icon: const Icon(Icons.chevron_right),
                        onPressed: state.currentPage < state.totalPages ? () => _loadArchive(page: state.currentPage + 1) : null,
                      ),
                    ],
                  ),
                  child: state.status == DcArchiveStatus.loading && items.isEmpty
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
                                child: Text('No archived records found.', style: TextStyle(color: AppColors.textMuted)),
                              ),
                            )
                          : ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: items.length,
                              separatorBuilder: (_, _) => const Divider(height: 1, color: AppColors.border),
                              itemBuilder: (context, index) {
                                final item = items[index];
                                final isRestoring = state.restoringItemId == item.id;

                                return ListTile(
                                  onTap: () {
                                    showDialog(
                                      context: context,
                                      builder: (ctx) => DocumentDetailDialog(
                                        item: item,
                                        onUnarchive: () {
                                          final collection = item.isRevision ? 'revs' : (item.sdNo != null ? 'shopdrawings' : 'irs');
                                          context.read<DcArchiveCubit>().unarchiveDocument(id: item.id, collection: collection);
                                        },
                                      ),
                                    );
                                  },
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  leading: ContechBadge.documentType(item.requestType),
                                  title: Row(
                                    children: [
                                      Text(
                                        item.documentNumber,
                                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.primaryNavy),
                                      ),
                                      const SizedBox(width: 8),
                                      const ContechBadge(
                                        label: 'ARCHIVED',
                                        backgroundColor: Color(0xFFF1F5F9),
                                        textColor: Color(0xFF475569),
                                      ),
                                    ],
                                  ),
                                  subtitle: Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      '${item.project} • ${item.department} • ${item.desc}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                                    ),
                                  ),
                                  trailing: isRestoring
                                      ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
                                      : ContechButton(
                                          label: 'Restore',
                                          icon: Icons.unarchive_outlined,
                                          variant: ContechButtonVariant.secondary,
                                          height: 34,
                                          onPressed: () {
                                            final collection = item.isRevision ? 'revs' : (item.sdNo != null ? 'shopdrawings' : 'irs');
                                            context.read<DcArchiveCubit>().unarchiveDocument(id: item.id, collection: collection);
                                          },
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
