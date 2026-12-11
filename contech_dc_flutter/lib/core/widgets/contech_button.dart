import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

enum ContechButtonVariant { primary, secondary, outline, danger, text }

class ContechButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final ContechButtonVariant variant;
  final double? width;
  final double height;

  const ContechButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.isLoading = false,
    this.variant = ContechButtonVariant.primary,
    this.width,
    this.height = 42,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    BorderSide? border;

    switch (variant) {
      case ContechButtonVariant.primary:
        bg = AppColors.primaryNavy;
        fg = Colors.white;
        border = BorderSide.none;
        break;
      case ContechButtonVariant.secondary:
        bg = AppColors.surfaceMuted;
        fg = AppColors.primaryNavy;
        border = const BorderSide(color: AppColors.border);
        break;
      case ContechButtonVariant.outline:
        bg = Colors.transparent;
        fg = AppColors.primaryNavy;
        border = const BorderSide(color: AppColors.borderDark);
        break;
      case ContechButtonVariant.danger:
        bg = AppColors.error;
        fg = Colors.white;
        border = BorderSide.none;
        break;
      case ContechButtonVariant.text:
        bg = Colors.transparent;
        fg = AppColors.primaryNavy;
        border = BorderSide.none;
        break;
    }

    Widget content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading)
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(fg),
            ),
          )
        else if (icon != null) ...[
          Icon(icon, size: 16, color: fg),
          const SizedBox(width: 8),
        ],
        if (isLoading) const SizedBox(width: 10),
        Text(
          label,
          style: TextStyle(
            color: fg,
            fontSize: 13,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );

    return SizedBox(
      width: width,
      height: height,
      child: Material(
        color: onPressed == null ? bg.withOpacity(0.5) : bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: border,
        ),
        child: InkWell(
          onTap: (isLoading || onPressed == null) ? null : onPressed,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Center(child: content),
          ),
        ),
      ),
    );
  }
}
