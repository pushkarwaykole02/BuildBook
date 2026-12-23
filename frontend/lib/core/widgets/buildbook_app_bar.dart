import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'language_switcher.dart';

/// Stitch-faithful dark navy rounded-bottom header used across screens,
/// always exposing the BuildBook brand, optional back button, language switcher,
/// and optional hero content underneath.
class BuildBookHeader extends StatelessWidget {
  const BuildBookHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.showBackButton = false,
    this.showSettingsButton = true,
    this.heroChild,
  });

  final String title;
  final String? subtitle;
  final bool showBackButton;
  final bool showSettingsButton;
  final Widget? heroChild;

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        AppSpacing.pageMargin,
        topPadding + AppSpacing.gutterMd,
        AppSpacing.pageMargin,
        AppSpacing.gutterXl,
      ),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(AppRadius.xl),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withValues(alpha: 0.22),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (showBackButton) ...[
                Material(
                  color: AppColors.primaryContainer,
                  borderRadius: AppRadius.mdAll,
                  child: InkWell(
                    borderRadius: AppRadius.mdAll,
                    onTap: () => context.pop(),
                    child: const SizedBox(
                      width: 44,
                      height: 44,
                      child: Icon(
                        Icons.arrow_back_rounded,
                        color: AppColors.onPrimary,
                        size: 24,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.gutterMd),
              ] else ...[
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.secondary,
                    borderRadius: AppRadius.mdAll,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.shadow.withValues(alpha: 0.35),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.engineering_rounded,
                    color: AppColors.onSecondary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: AppSpacing.gutterMd),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.headlineMd.copyWith(
                        color: AppColors.onPrimary,
                      ),
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty)
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodyMd.copyWith(
                          color: AppColors.onPrimaryContainer,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              const LanguageSwitcher(),
              if (showSettingsButton) ...[
                const SizedBox(width: AppSpacing.gutterXs),
                IconButton(
                  tooltip: 'Settings',
                  onPressed: () => context.push('/settings'),
                  icon: const Icon(
                    Icons.settings_rounded,
                    color: AppColors.onPrimaryContainer,
                  ),
                ),
              ],
            ],
          ),
          if (heroChild != null) ...[
            const SizedBox(height: AppSpacing.gutterLg),
            heroChild!,
          ],
        ],
      ),
    );
  }
}
