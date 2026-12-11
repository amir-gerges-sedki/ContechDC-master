import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/contech_badge.dart';
import '../../domain/entities/document_item_entity.dart';

class DocumentDetailDialog extends StatelessWidget {
  final DocumentItemEntity item;
  final VoidCallback? onAssignAction;
  final VoidCallback? onMarkDone;
  final VoidCallback? onArchive;
  final VoidCallback? onUnarchive;

  const DocumentDetailDialog({
    super.key,
    required this.item,
    this.onAssignAction,
    this.onMarkDone,
    this.onArchive,
    this.onUnarchive,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600, maxHeight: 700),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top Bar
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            ContechBadge.documentType(item.requestType),
                            const SizedBox(width: 8),
                            ContechBadge.status(item.isDone),
                            if (item.action != null && item.action!.isNotEmpty) ...[
                              const SizedBox(width: 8),
                              ContechBadge.action(item.action),
                            ],
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          item.documentNumber,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryNavy,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const Divider(height: 24),

              // Detail Fields
              Expanded(
                child: ListView(
                  children: [
                    _fieldRow('Project', item.project),
                    _fieldRow('Discipline', item.department),
                    _fieldRow('Location / Floor', item.location.isNotEmpty ? item.location : '-'),
                    if (item.locationType != null && item.locationType!.isNotEmpty)
                      _fieldRow('Location Type', item.locationType!),
                    if (item.category != null && item.category!.isNotEmpty)
                      _fieldRow('Category', item.category!),
                    if (item.testAge != null && item.testAge!.isNotEmpty)
                      _fieldRow('Test Age', item.testAge!),
                    _fieldRow('Submitted By', item.user),
                    _fieldRow('Date', DateFormatter.formatShort(item.effectiveDate)),
                    _fieldRow('Created At', DateFormatter.formatDateTime(item.createdAt)),

                    const SizedBox(height: 12),
                    const Text(
                      'DESCRIPTION / REMARKS',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textMuted,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceMuted,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        item.desc.isNotEmpty ? item.desc : 'No description provided.',
                        style: const TextStyle(fontSize: 13, height: 1.4),
                      ),
                    ),

                    if (item.refDrawings.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      const Text(
                        'REFERENCE DRAWINGS (SD)',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textMuted,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: item.refDrawings
                            .map(
                              (sd) => Chip(
                                label: Text(sd, style: const TextStyle(fontSize: 11)),
                                backgroundColor: const Color(0xFFF1F5F9),
                                visualDensity: VisualDensity.compact,
                              ),
                            )
                            .toList(),
                      ),
                    ],

                    if (item.refMethod != null && item.refMethod!.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      _fieldRow('Method Statement Reference', item.refMethod!),
                    ],

                    if (item.isRevision) ...[
                      const SizedBox(height: 12),
                      _fieldRow('Parent Document', item.parentDocumentNumber ?? item.parentDocumentId ?? '-'),
                      _fieldRow('Revision Number', 'R${item.revisionNumber ?? 1}'),
                    ],
                  ],
                ),
              ),

              const Divider(height: 24),

              // Action Toolbar
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (onArchive != null && !item.isArchived)
                    TextButton.icon(
                      icon: const Icon(Icons.archive_outlined, size: 16, color: AppColors.textMuted),
                      label: const Text('Archive', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
                      onPressed: () {
                        Navigator.pop(context);
                        onArchive!();
                      },
                    ),
                  if (onUnarchive != null && item.isArchived)
                    TextButton.icon(
                      icon: const Icon(Icons.unarchive_outlined, size: 16, color: AppColors.accentCyan),
                      label: const Text('Restore', style: TextStyle(color: AppColors.accentCyan, fontSize: 13)),
                      onPressed: () {
                        Navigator.pop(context);
                        onUnarchive!();
                      },
                    ),
                  const SizedBox(width: 8),
                  if (onAssignAction != null)
                    OutlinedButton.icon(
                      icon: const Icon(Icons.rate_review_outlined, size: 16),
                      label: const Text('Assign Action'),
                      onPressed: () {
                        Navigator.pop(context);
                        onAssignAction!();
                      },
                    ),
                  const SizedBox(width: 8),
                  if (onMarkDone != null && !item.isDone)
                    ElevatedButton.icon(
                      icon: const Icon(Icons.check, size: 16),
                      label: const Text('Mark Done'),
                      onPressed: () {
                        Navigator.pop(context);
                        onMarkDone!();
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fieldRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
