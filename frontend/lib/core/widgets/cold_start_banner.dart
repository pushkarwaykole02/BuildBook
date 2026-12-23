import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:buildbook/core/localization/l10n/app_localizations.dart';
import '../network/dio_client.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Displays a friendly banner when Render free-tier takes >3s to wake up.
class ColdStartBanner extends ConsumerWidget {
  const ColdStartBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isWaking = ref.watch(serverWakingProvider);
    final l10n = AppLocalizations.of(context);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      child: isWaking
          ? Container(
              key: const ValueKey('cold-start-banner'),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pageMargin,
                vertical: AppSpacing.gutterSm,
              ),
              color: AppColors.warningContainer,
              child: Row(
                children: [
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: AppColors.onWarningContainer,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.gutterMd),
                  Expanded(
                    child: Text(
                      l10n.wakingServerMessage,
                      style: AppTypography.labelMd.copyWith(
                        color: AppColors.onWarningContainer,
                      ),
                    ),
                  ),
                ],
              ),
            )
          : const SizedBox.shrink(),
    );
  }
}
