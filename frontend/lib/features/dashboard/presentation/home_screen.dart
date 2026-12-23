import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:buildbook/core/localization/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/indian_currency.dart';
import '../../../core/widgets/buildbook_app_bar.dart';
import '../../../core/widgets/cold_start_banner.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/tactile_card.dart';
import '../../auth/presentation/auth_controller.dart';
import 'dashboard_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(authControllerProvider).user;
    final dashboardAsync = ref.watch(dashboardProvider);

    final heroProfit = dashboardAsync.maybeWhen(
      data: (d) => formatIndianRupees(d.thisMonthProfitPaise),
      orElse: () => '—',
    );

    return Scaffold(
      body: Column(
        children: [
          BuildBookHeader(
            title: l10n.appName,
            subtitle: user != null
                ? l10n.ownerGreeting(user.name)
                : l10n.appTagline,
            heroChild: Container(
              padding: const EdgeInsets.all(AppSpacing.gutterLg),
              decoration: BoxDecoration(
                color: AppColors.primaryContainer,
                borderRadius: AppRadius.lgAll,
                border: Border.all(
                  color: AppColors.outline.withValues(alpha: 0.25),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.shadow.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.thisMonthProfit,
                          style: AppTypography.labelMd.copyWith(
                            color: AppColors.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.gutterXs),
                        Text(heroProfit, style: AppTypography.displayLgMobile),
                      ],
                    ),
                  ),
                  Material(
                    color: AppColors.secondary,
                    borderRadius: AppRadius.mdAll,
                    child: InkWell(
                      borderRadius: AppRadius.mdAll,
                      onTap: () => context.go('/report'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.gutterMd,
                          vertical: AppSpacing.gutterSm,
                        ),
                        decoration: const BoxDecoration(
                          borderRadius: BorderRadius.all(
                            Radius.circular(AppRadius.md),
                          ),
                          border: Border(
                            bottom: BorderSide(
                              color: AppColors.tertiary,
                              width: 2,
                            ),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              l10n.viewReport,
                              style: AppTypography.labelMd.copyWith(
                                color: AppColors.onSecondary,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.gutterXs),
                            const Icon(
                              Icons.arrow_forward_rounded,
                              size: 18,
                              color: AppColors.onSecondary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const ColdStartBanner(),
          Expanded(
            child: dashboardAsync.when(
              loading: () => const AppLoadingView(),
              error: (err, _) => AppErrorView(
                message: err.toString() == 'NETWORK_ERROR'
                    ? l10n.networkError
                    : err.toString(),
                onRetry: () => ref.invalidate(dashboardProvider),
              ),
              data: (dashboard) => RefreshIndicator(
                onRefresh: () => ref.refresh(dashboardProvider.future),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(AppSpacing.pageMargin),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 3 Core Summary Cards matching Stitch layout
                      TactileCard(
                        onTap: () => context.go('/attendance'),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: AppColors.successContainer,
                                borderRadius: AppRadius.mdAll,
                              ),
                              child: const Icon(
                                Icons.groups_rounded,
                                color: AppColors.onSuccessContainer,
                                size: 26,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.gutterMd),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.workersWorkingToday,
                                    style: AppTypography.bodyMd,
                                  ),
                                  Text(
                                    '${dashboard.workersWorkingToday}',
                                    style: AppTypography.headlineLg,
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.gutterMd,
                                vertical: AppSpacing.gutterXs,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.successContainer,
                                borderRadius: AppRadius.fullAll,
                              ),
                              child: Text(
                                l10n.acrossSites(dashboard.ongoingSitesCount),
                                style: AppTypography.labelSm.copyWith(
                                  color: AppColors.onSuccessContainer,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.gutterMd),
                      Row(
                        children: [
                          Expanded(
                            child: TactileCard(
                              onTap: () => context.go('/sites'),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: AppColors.warningContainer,
                                      borderRadius: AppRadius.mdAll,
                                    ),
                                    child: const Icon(
                                      Icons.account_balance_wallet_rounded,
                                      color: AppColors.onWarningContainer,
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.gutterSm),
                                  Text(
                                    l10n.pendingFromClients,
                                    style: AppTypography.bodyMd,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    formatIndianRupees(
                                      dashboard.totalPendingFromClientsPaise,
                                    ),
                                    style: AppTypography.headlineMd,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.gutterMd),
                          Expanded(
                            child: TactileCard(
                              onTap: () => context.push('/workers'),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: AppColors.errorContainer,
                                      borderRadius: AppRadius.mdAll,
                                    ),
                                    child: const Icon(
                                      Icons.payments_rounded,
                                      color: AppColors.onErrorContainer,
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.gutterSm),
                                  Text(
                                    l10n.owedToWorkers,
                                    style: AppTypography.bodyMd,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    formatIndianRupees(
                                      dashboard.totalOwedToWorkersPaise,
                                    ),
                                    style: AppTypography.headlineMd.copyWith(
                                      color: AppColors.secondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: AppSpacing.gutterXl),
                      Text(l10n.quickActions, style: AppTypography.titleLg),
                      const SizedBox(height: AppSpacing.gutterMd),

                      // 2x2 Quick Action Grid matching Stitch glossy 3D icons
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: AppSpacing.gutterMd,
                        mainAxisSpacing: AppSpacing.gutterMd,
                        childAspectRatio: 1.05,
                        children: [
                          _QuickActionCard(
                            label: l10n.navSites,
                            assetPath: 'assets/images/icon_sites.png',
                            onTap: () => context.go('/sites'),
                          ),
                          _QuickActionCard(
                            label: l10n.navWorkers,
                            assetPath: 'assets/images/icon_workers.png',
                            onTap: () => context.push('/workers'),
                          ),
                          _QuickActionCard(
                            label: l10n.navAttendance,
                            assetPath: 'assets/images/icon_attendance.png',
                            onTap: () => context.go('/attendance'),
                          ),
                          _QuickActionCard(
                            label: l10n.addExpense,
                            assetPath: 'assets/images/icon_expense.png',
                            bottomAccentColor: AppColors.secondary,
                            onTap: () => context.push('/expenses/new'),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.gutterLg),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.label,
    required this.assetPath,
    required this.onTap,
    this.bottomAccentColor,
  });

  final String label;
  final String assetPath;
  final VoidCallback onTap;
  final Color? bottomAccentColor;

  @override
  Widget build(BuildContext context) {
    return TactileCard(
      borderRadius: AppRadius.xl,
      bottomAccentColor: bottomAccentColor ?? AppColors.outlineVariant,
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 82,
            height: 82,
            decoration: BoxDecoration(
              borderRadius: AppRadius.lgAll,
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadow.withValues(alpha: 0.12),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: AppRadius.lgAll,
              child: Image.asset(assetPath, fit: BoxFit.cover),
            ),
          ),
          const SizedBox(height: AppSpacing.gutterMd),
          Text(
            label,
            style: AppTypography.titleLg,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
