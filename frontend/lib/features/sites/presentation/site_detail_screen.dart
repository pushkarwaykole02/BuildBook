import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:buildbook/core/localization/l10n/app_localizations.dart';
import '../../../core/localization/locale_provider.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/indian_currency.dart';
import '../../../core/widgets/buildbook_app_bar.dart';
import '../../../core/widgets/cold_start_banner.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/tactile_card.dart';
import '../../dashboard/presentation/dashboard_providers.dart';
import '../../expenses/data/expenses_repository.dart';
import '../../expenses/domain/expense_model.dart';
import '../../expenses/presentation/add_edit_expense_screen.dart';
import '../../reports/presentation/reports_providers.dart';
import '../data/sites_repository.dart';
import '../domain/site_models.dart';
import 'sites_providers.dart';

class SiteDetailScreen extends ConsumerWidget {
  const SiteDetailScreen({super.key, required this.siteId});

  final int siteId;

  Future<void> _confirmDeleteSite(
    BuildContext context,
    WidgetRef ref,
    SiteModel site,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.confirmDeleteTitle,
      message: l10n.deleteSiteConfirm,
      confirmLabel: l10n.delete,
    );

    if (!confirmed) return;
    try {
      await ref.read(sitesRepositoryProvider).deleteSite(site.id);
      ref.invalidate(sitesListProvider);
      ref.invalidate(dashboardProvider);
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.siteDeletedSuccess)));
      context.pop();
    } on ApiException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(backgroundColor: AppColors.error, content: Text(e.message)),
      );
    }
  }

  Future<void> _confirmDeletePayment(
    BuildContext context,
    WidgetRef ref,
    int paymentId,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.confirmDeleteTitle,
      message: l10n.deletePaymentConfirm,
      confirmLabel: l10n.delete,
    );

    if (!confirmed) return;
    try {
      await ref.read(sitesRepositoryProvider).deleteClientPayment(paymentId);
      ref.invalidate(siteSummaryProvider(siteId));
      ref.invalidate(sitesListProvider);
      ref.invalidate(dashboardProvider);
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.clientPaymentDeletedSuccess)));
    } on ApiException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(backgroundColor: AppColors.error, content: Text(e.message)),
      );
    }
  }

  String _localizedMode(AppLocalizations l10n, String mode) {
    switch (mode) {
      case 'CASH':
        return l10n.modeCash;
      case 'UPI':
        return l10n.modeUpi;
      case 'CHEQUE':
        return l10n.modeCheque;
      default:
        return mode;
    }
  }

  Future<void> _confirmDeleteExpense(
    BuildContext context,
    WidgetRef ref,
    int expenseId,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.confirmDeleteTitle,
      message: l10n.deleteExpenseConfirm,
      confirmLabel: l10n.delete,
    );

    if (!confirmed) return;
    try {
      await ref.read(expensesRepositoryProvider).deleteExpense(expenseId);
      ref.invalidate(siteSummaryProvider(siteId));
      ref.invalidate(sitesListProvider);
      ref.invalidate(dashboardProvider);
      ref.invalidate(profitReportProvider);
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.expenseDeletedSuccess)));
    } on ApiException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(backgroundColor: AppColors.error, content: Text(e.message)),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final localeCode = ref.watch(localeProvider).languageCode;
    final summaryAsync = ref.watch(siteSummaryProvider(siteId));

    return summaryAsync.when(
      loading: () => Scaffold(
        body: Column(
          children: [
            BuildBookHeader(
              title: l10n.navSites,
              showBackButton: true,
              showSettingsButton: false,
            ),
            const ColdStartBanner(),
            const Expanded(child: AppLoadingView()),
          ],
        ),
      ),
      error: (err, _) => Scaffold(
        body: Column(
          children: [
            BuildBookHeader(
              title: l10n.navSites,
              showBackButton: true,
              showSettingsButton: false,
            ),
            const ColdStartBanner(),
            Expanded(
              child: AppErrorView(
                message: err.toString() == 'NETWORK_ERROR'
                    ? l10n.networkError
                    : err.toString(),
                onRetry: () => ref.invalidate(siteSummaryProvider(siteId)),
              ),
            ),
          ],
        ),
      ),
      data: (summary) {
        final site = summary.site;
        final isProfit = summary.actualProfitPaise >= 0;

        return Scaffold(
          floatingActionButton: FloatingActionButton.extended(
            heroTag: 'site-detail-payment-fab-$siteId',
            backgroundColor: AppColors.secondary,
            foregroundColor: AppColors.onSecondary,
            onPressed: () =>
                context.push('/sites/${site.id}/payment/new', extra: site),
            icon: const Icon(Icons.add_card_rounded),
            label: Text(
              l10n.addClientPayment,
              style: AppTypography.labelLg.copyWith(
                color: AppColors.onSecondary,
              ),
            ),
          ),
          body: Column(
            children: [
              BuildBookHeader(
                title: site.clientName,
                subtitle: '${site.address} • ${site.clientPhone}',
                showBackButton: true,
                showSettingsButton: false,
                heroChild: Container(
                  padding: const EdgeInsets.all(AppSpacing.gutterLg),
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: AppRadius.lgAll,
                    border: Border.all(
                      color: AppColors.outline.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              l10n.siteProfitLabel,
                              style: AppTypography.labelMd.copyWith(
                                color: AppColors.onPrimaryContainer,
                              ),
                            ),
                          ),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.gutterMd,
                                  vertical: AppSpacing.gutterXs,
                                ),
                                decoration: BoxDecoration(
                                  color: isProfit
                                      ? AppColors.success
                                      : AppColors.error,
                                  borderRadius: AppRadius.fullAll,
                                ),
                                child: Text(
                                  isProfit ? l10n.profitBadge : l10n.lossBadge,
                                  style: AppTypography.labelSm.copyWith(
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.gutterXs),
                              IconButton(
                                tooltip: l10n.edit,
                                onPressed: () => context.push(
                                  '/sites/${site.id}/edit',
                                  extra: site,
                                ),
                                icon: const Icon(
                                  Icons.edit_rounded,
                                  color: AppColors.onPrimaryContainer,
                                  size: 20,
                                ),
                              ),
                              IconButton(
                                tooltip: l10n.delete,
                                onPressed: () =>
                                    _confirmDeleteSite(context, ref, site),
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  color: AppColors.errorContainer,
                                  size: 20,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.gutterXs),
                      Text(
                        formatIndianRupees(summary.actualProfitPaise),
                        style: AppTypography.displayLgMobile,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${l10n.expectedProfitLabel}: ${formatIndianRupees(summary.expectedProfitPaise)}',
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.gutterMd),
                      const Divider(height: 1, color: AppColors.outline),
                      const SizedBox(height: AppSpacing.gutterMd),
                      Row(
                        children: [
                          Expanded(
                            child: _HeroStat(
                              label: l10n.receivedLabel,
                              value: formatIndianRupees(summary.receivedPaise),
                            ),
                          ),
                          Expanded(
                            child: _HeroStat(
                              label: l10n.totalExpensesLabel,
                              value: formatIndianRupees(
                                summary.totalOutflowPaise,
                              ),
                              subtext:
                                  '${l10n.wagesLabel}: ${formatIndianRupees(summary.totalWagesPaise)} • ${l10n.materialsLabel}: ${formatIndianRupees(summary.totalMaterialExpensesPaise)}',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.gutterSm),
                      Row(
                        children: [
                          Expanded(
                            child: _HeroStat(
                              label: l10n.contractLabel,
                              value: formatIndianRupees(
                                summary.contractAmountPaise,
                              ),
                            ),
                          ),
                          Expanded(
                            child: _HeroStat(
                              label: l10n.balanceLabel,
                              value: formatIndianRupees(summary.balancePaise),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const ColdStartBanner(),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () =>
                      ref.refresh(siteSummaryProvider(siteId).future),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.pageMargin,
                      AppSpacing.gutterLg,
                      AppSpacing.pageMargin,
                      100,
                    ),
                    children: [
                      // 1. Client Payments History
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n.clientPaymentsHistory,
                            style: AppTypography.titleLg,
                          ),
                          TextButton(
                            onPressed: () => context.push(
                              '/sites/${site.id}/payment/new',
                              extra: site,
                            ),
                            child: Text(
                              l10n.addClientPayment,
                              style: AppTypography.labelMd.copyWith(
                                color: AppColors.secondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.gutterSm),
                      if (summary.clientPayments.isEmpty)
                        TactileCard(
                          child: Text(
                            l10n.noClientPayments,
                            style: AppTypography.bodyMd,
                          ),
                        )
                      else
                        TactileCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.gutterLg,
                            vertical: AppSpacing.gutterSm,
                          ),
                          child: Column(
                            children: List.generate(summary.clientPayments.length, (
                              i,
                            ) {
                              final p = summary.clientPayments[i];
                              final isLast =
                                  i == summary.clientPayments.length - 1;
                              return Column(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: AppSpacing.gutterSm,
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                '${(p.note != null && p.note!.isNotEmpty) ? p.note! : _localizedMode(l10n, p.mode)} (${_localizedMode(l10n, p.mode)})',
                                                style: AppTypography.titleMd,
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                DateFormatter.toDisplayDate(
                                                  p.date,
                                                  localeCode,
                                                ),
                                                style: AppTypography.bodyMd,
                                              ),
                                            ],
                                          ),
                                        ),
                                        Text(
                                          formatIndianRupees(
                                            p.amountPaise,
                                            showPlusSign: true,
                                          ),
                                          style: AppTypography.titleLg.copyWith(
                                            color: AppColors.success,
                                          ),
                                        ),
                                        PopupMenuButton<String>(
                                          onSelected: (action) {
                                            if (action == 'edit') {
                                              context.push(
                                                '/sites/${site.id}/payment/${p.id}/edit',
                                                extra: (site: site, payment: p),
                                              );
                                            } else if (action == 'delete') {
                                              _confirmDeletePayment(
                                                context,
                                                ref,
                                                p.id,
                                              );
                                            }
                                          },
                                          itemBuilder: (_) => [
                                            PopupMenuItem(
                                              value: 'edit',
                                              child: Text(l10n.edit),
                                            ),
                                            PopupMenuItem(
                                              value: 'delete',
                                              child: Text(
                                                l10n.delete,
                                                style: const TextStyle(
                                                  color: AppColors.error,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (!isLast)
                                    const Divider(
                                      height: 1,
                                      color: AppColors.surfaceVariant,
                                    ),
                                ],
                              );
                            }),
                          ),
                        ),

                      const SizedBox(height: AppSpacing.gutterXl),

                      // 2. Workers Assigned
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n.workersAssignedTitle(
                              summary.workersAssigned.length,
                            ),
                            style: AppTypography.titleLg,
                          ),
                          TextButton(
                            onPressed: () => context.go('/attendance'),
                            child: Text(
                              l10n.markAttendanceLink,
                              style: AppTypography.labelMd.copyWith(
                                color: AppColors.secondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.gutterSm),
                      if (summary.workersAssigned.isEmpty)
                        TactileCard(
                          child: Text(
                            l10n.noWorkersAssigned,
                            style: AppTypography.bodyMd,
                          ),
                        )
                      else
                        ...summary.workersAssigned.map(
                          (w) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.gutterSm,
                            ),
                            child: TactileCard(
                              onTap: () =>
                                  context.push('/workers/${w.workerId}'),
                              padding: const EdgeInsets.all(
                                AppSpacing.gutterMd,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          w.name,
                                          style: AppTypography.titleMd,
                                        ),
                                        Text(
                                          '${w.role} • ${formatIndianRupees(w.dailyWagePaise)}/day',
                                          style: AppTypography.bodyMd,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        formatIndianRupees(w.wagesEarnedPaise),
                                        style: AppTypography.titleMd.copyWith(
                                          color: AppColors.primary,
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AppSpacing.gutterSm,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.successContainer,
                                          borderRadius: AppRadius.fullAll,
                                        ),
                                        child: Text(
                                          l10n.daysWorkedCount(
                                            w.totalDaysWorked % 1 == 0
                                                ? w.totalDaysWorked
                                                      .toInt()
                                                      .toString()
                                                : w.totalDaysWorked.toString(),
                                          ),
                                          style: AppTypography.labelSm.copyWith(
                                            color: AppColors.onSuccessContainer,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                      const SizedBox(height: AppSpacing.gutterXl),

                      // 3. Material Expenses
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n.materialExpensesTitle,
                            style: AppTypography.titleLg,
                          ),
                          TextButton(
                            onPressed: () => context.push(
                              '/expenses/new',
                              extra: AddEditExpenseExtra(
                                initialSiteId: site.id,
                              ),
                            ),
                            child: Text(
                              l10n.addExpenseLink,
                              style: AppTypography.labelMd.copyWith(
                                color: AppColors.secondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.gutterSm),
                      if (summary.expenses.isEmpty)
                        TactileCard(
                          child: Text(
                            l10n.noExpensesOnSite,
                            style: AppTypography.bodyMd,
                          ),
                        )
                      else
                        TactileCard(
                          child: Column(
                            children: List.generate(summary.expenses.length, (
                              i,
                            ) {
                              final e = summary.expenses[i];
                              final isLast = i == summary.expenses.length - 1;
                              return Column(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: AppSpacing.gutterSm,
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                e.itemName,
                                                style: AppTypography.titleMd,
                                              ),
                                              Text(
                                                '${e.shopName} • ${DateFormatter.toDisplayDate(e.date, localeCode)}',
                                                style: AppTypography.bodyMd,
                                              ),
                                            ],
                                          ),
                                        ),
                                        Text(
                                          formatIndianRupees(e.amountPaise),
                                          style: AppTypography.titleMd.copyWith(
                                            color: AppColors.primary,
                                          ),
                                        ),
                                        PopupMenuButton<String>(
                                          onSelected: (action) {
                                            if (action == 'edit') {
                                              context.push(
                                                '/expenses/new',
                                                extra: AddEditExpenseExtra(
                                                  existingExpense: ExpenseModel(
                                                    id: e.id,
                                                    siteId: e.siteId,
                                                    itemName: e.itemName,
                                                    amountPaise: e.amountPaise,
                                                    date: e.date,
                                                    shopName: e.shopName,
                                                    category: e.category,
                                                  ),
                                                ),
                                              );
                                            } else if (action == 'delete') {
                                              _confirmDeleteExpense(
                                                context,
                                                ref,
                                                e.id,
                                              );
                                            }
                                          },
                                          itemBuilder: (_) => [
                                            PopupMenuItem(
                                              value: 'edit',
                                              child: Text(l10n.edit),
                                            ),
                                            PopupMenuItem(
                                              value: 'delete',
                                              child: Text(
                                                l10n.delete,
                                                style: const TextStyle(
                                                  color: AppColors.error,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (!isLast)
                                    const Divider(
                                      height: 1,
                                      color: AppColors.surfaceVariant,
                                    ),
                                ],
                              );
                            }),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.label, required this.value, this.subtext});

  final String label;
  final String value;
  final String? subtext;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.labelSm.copyWith(
            color: AppColors.onPrimaryContainer,
          ),
        ),
        Text(
          value,
          style: AppTypography.titleMd.copyWith(
            color: AppColors.onPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (subtext != null)
          Text(
            subtext!,
            style: AppTypography.labelSm.copyWith(
              fontSize: 10.5,
              color: AppColors.onPrimaryContainer.withValues(alpha: 0.85),
            ),
          ),
      ],
    );
  }
}
