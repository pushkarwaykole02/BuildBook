import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Stitch-styled elevated card with soft navy shadow and optional tactile bottom border.
class TactileCard extends StatelessWidget {
  const TactileCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(AppSpacing.gutterLg),
    this.borderRadius = AppRadius.lg,
    this.bottomAccentColor,
    this.backgroundColor = AppColors.surfaceContainerLowest,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color? bottomAccentColor;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    final hasAccent = bottomAccentColor != null || onTap != null;
    final accentColor = bottomAccentColor ?? AppColors.outlineVariant;

    final cardContent = Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: radius,
        border: Border.all(color: AppColors.surfaceVariant),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
          if (hasAccent)
            BoxShadow(
              color: accentColor,
              blurRadius: 0,
              offset: const Offset(0, 3),
            ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );

    return cardContent;
  }
}
