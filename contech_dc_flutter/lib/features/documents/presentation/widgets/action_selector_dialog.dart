import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/document_item_entity.dart';

class ActionSelectorDialog extends StatelessWidget {
  final DocumentItemEntity item;
  final ValueChanged<String> onActionSelected;

  const ActionSelectorDialog({
    super.key,
    required this.item,
    required this.onActionSelected,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Assign Consultant Action',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            item.documentNumber,
            style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _actionTile(
            context,
            code: 'A',
            title: 'Action A - Approved',
            subtitle: 'Work can proceed without conditions.',
            color: const Color(0xFF15803D),
            bgColor: const Color(0xFFDCFCE7),
          ),
          const SizedBox(height: 8),
          _actionTile(
            context,
            code: 'B',
            title: 'Action B - Approved with Notes',
            subtitle: 'Work can proceed adhering to consultant remarks.',
            color: const Color(0xFF1D4ED8),
            bgColor: const Color(0xFFDBEAFE),
          ),
          const SizedBox(height: 8),
          _actionTile(
            context,
            code: 'C',
            title: 'Action C - Revise & Resubmit',
            subtitle: 'Requires revisions. An automatic revision document is queued.',
            color: const Color(0xFFB45309),
            bgColor: const Color(0xFFFEF3C7),
          ),
          const SizedBox(height: 8),
          _actionTile(
            context,
            code: 'D',
            title: 'Action D - Rejected',
            subtitle: 'Submittal is rejected by consultant.',
            color: const Color(0xFFB91C1C),
            bgColor: const Color(0xFFFEE2E2),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
      ],
    );
  }

  Widget _actionTile(
    BuildContext context, {
    required String code,
    required String title,
    required String subtitle,
    required Color color,
    required Color bgColor,
  }) {
    final isSelected = item.action?.toUpperCase() == code;

    return Material(
      color: bgColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: isSelected ? color : color.withOpacity(0.3),
          width: isSelected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: () {
          Navigator.pop(context);
          onActionSelected(code);
        },
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    code,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 11,
                        color: color.withOpacity(0.85),
                      ),
                    ),
                  ],
                ),
              ),
              if (isSelected) Icon(Icons.check, color: color, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
