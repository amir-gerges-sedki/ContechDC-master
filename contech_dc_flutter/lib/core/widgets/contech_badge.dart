import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class ContechBadge extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color textColor;
  final IconData? icon;
  final double fontSize;
  final EdgeInsetsGeometry padding;

  const ContechBadge({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.textColor,
    this.icon,
    this.fontSize = 11,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
  });

  factory ContechBadge.documentType(String type) {
    final normalized = type.toUpperCase();
    Color bg;
    Color fg = Colors.white;

    switch (normalized) {
      case 'IR':
        bg = AppColors.badgeIr;
        break;
      case 'CPR':
        bg = AppColors.badgeCpr;
        break;
      case 'TR':
        bg = AppColors.badgeTr;
        break;
      case 'SD':
      case 'SHOPDRAWING':
        bg = AppColors.badgeSd;
        break;
      case 'REVISION':
      case 'REV':
        bg = AppColors.badgeRev;
        break;
      default:
        bg = AppColors.secondaryNavy;
    }

    return ContechBadge(
      label: normalized,
      backgroundColor: bg,
      textColor: fg,
      fontSize: 10.5,
    );
  }

  factory ContechBadge.status(bool isDone) {
    return ContechBadge(
      label: isDone ? 'COMPLETED' : 'PENDING',
      backgroundColor: isDone ? const Color(0xFFDCFCE7) : const Color(0xFFFEF3C7),
      textColor: isDone ? const Color(0xFF15803D) : const Color(0xFFB45309),
      icon: isDone ? Icons.check_circle_outline : Icons.schedule,
    );
  }

  factory ContechBadge.action(String? action) {
    final act = (action ?? '').toUpperCase().trim();
    if (act.isEmpty) {
      return const ContechBadge(
        label: 'NO ACTION',
        backgroundColor: Color(0xFFF1F5F9),
        textColor: Color(0xFF64748B),
      );
    }

    Color bg;
    Color fg;
    String label = 'ACTION $act';

    switch (act) {
      case 'A':
        bg = const Color(0xFFDCFCE7);
        fg = const Color(0xFF15803D);
        label = 'A - APPROVED';
        break;
      case 'B':
        bg = const Color(0xFFDBEAFE);
        fg = const Color(0xFF1D4ED8);
        label = 'B - APPROVED W/ NOTES';
        break;
      case 'C':
        bg = const Color(0xFFFEF3C7);
        fg = const Color(0xFFB45309);
        label = 'C - REVISE & RESUBMIT';
        break;
      case 'D':
        bg = const Color(0xFFFEE2E2);
        fg = const Color(0xFFB91C1C);
        label = 'D - REJECTED';
        break;
      default:
        bg = const Color(0xFFF1F5F9);
        fg = const Color(0xFF475569);
    }

    return ContechBadge(
      label: label,
      backgroundColor: bg,
      textColor: fg,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: fontSize + 1, color: textColor),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: textColor,
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
