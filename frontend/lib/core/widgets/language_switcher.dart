import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../localization/locale_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Pill-shaped language switcher matching the Stitch design: EN | हिं | म
class LanguageSwitcher extends ConsumerWidget {
  const LanguageSwitcher({super.key});

  static const _options = [
    (code: 'en', label: 'EN'),
    (code: 'hi', label: 'हिं'),
    (code: 'mr', label: 'म'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentCode = ref.watch(localeProvider).languageCode;

    return Semantics(
      label: 'Language switcher',
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.gutterXs),
        decoration: BoxDecoration(
          color: AppColors.primaryContainer,
          borderRadius: AppRadius.fullAll,
          border: Border.all(color: AppColors.outline.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: _options.map((opt) {
            final isSelected = opt.code == currentCode;
            return GestureDetector(
              onTap: () =>
                  ref.read(localeProvider.notifier).setLocale(Locale(opt.code)),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                curve: Curves.easeOut,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.gutterMd,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.secondary : Colors.transparent,
                  borderRadius: AppRadius.fullAll,
                ),
                child: Text(
                  opt.label,
                  style: AppTypography.labelSm.copyWith(
                    color: isSelected
                        ? AppColors.onSecondary
                        : AppColors.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
