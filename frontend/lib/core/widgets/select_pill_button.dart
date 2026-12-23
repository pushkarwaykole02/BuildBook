import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Reusable selectable pill/chip button for filters, payment modes, and statuses.
class SelectPillButton extends StatelessWidget {
  const SelectPillButton({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.selectedColor = AppColors.secondary,
    this.unselectedColor = AppColors.surfaceContainerLowest,
    this.selectedTextColor = Colors.white,
    this.unselectedTextColor = AppColors.primary,
    this.borderRadius = AppRadius.full,
    this.minHeight = 42,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color selectedColor;
  final Color unselectedColor;
  final Color selectedTextColor;
  final Color unselectedTextColor;
  final double borderRadius;
  final double minHeight;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    return Material(
      color: selected ? selectedColor : unselectedColor,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          constraints: BoxConstraints(minHeight: minHeight),
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: selected ? selectedColor : AppColors.outlineVariant,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.labelMd.copyWith(
              color: selected ? selectedTextColor : unselectedTextColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
