import 'dart:math' as math;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:buildbook/core/localization/l10n/app_localizations.dart';
import '../../../core/localization/locale_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/indian_currency.dart';
import '../../../core/widgets/buildbook_app_bar.dart';
import '../../../core/widgets/cold_start_banner.dart';
import '../../../core/widgets/select_pill_button.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/tactile_card.dart';
import '../domain/profit_report_model.dart';
import 'reports_providers.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  String _shiftMonth(String currentMonth, int delta) {
    final parts = currentMonth.split('-').map(int.parse).toList();
    final dt = DateTime(parts[0], parts[1] + delta, 1);
    return DateFormat('yyyy-MM').format(dt);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final localeCode = ref.watch(localeProvider).languageCode;
    final selectedMonth = ref.watch(reportMonthFilterProvider);
    final reportAsync = ref.watch(profitReportProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'reports-expense-fab',
        backgroundColor: AppColors.secondary,
        foregroundColor: AppColors.onSecondary,
        onPressed: () => context.push('/expenses/new'),
        icon: const Icon(Icons.receipt_long_rounded),
        label: Text(
          l10n.addExpense,
          style: AppTypography.labelLg.copyWith(color: AppColors.onSecondary),
        ),
      ),
      body: Column(
        children: [
          BuildBookHeader(
            title: l10n.profitReportTitle,
            subtitle: l10n.profitReportSubtitle,
            heroChild: reportAsync.when(
              loading: () => const SizedBox(
                height: 112,
                child: Center(
                  child: CircularProgressIndicator(
                    color: AppColors.secondaryContainer,
                  ),
                ),
              ),
              error: (_, _) => const SizedBox.shrink(),
              data: (report) {
                final margin = report.marginPercent;
                final isProfit = report.overallActualProfitPaise >= 0;
                return Container(
                  padding: const EdgeInsets.all(AppSpacing.gutterLg),
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: AppRadius.lgAll,
                    border: Border.all(
                      color: AppColors.outline.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n.overallNetProfit,
                            style: AppTypography.labelMd.copyWith(
                              color: AppColors.onPrimaryContainer,
                            ),
                          ),
                          if (margin != null)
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
                                '${margin >= 0 ? '+' : ''}${margin.toStringAsFixed(1)}%',
                                style: AppTypography.labelSm.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.gutterXs),
                      Text(
                        formatIndianRupees(report.overallActualProfitPaise),
                        style: AppTypography.displayLgMobile,
                      ),
                      const SizedBox(height: AppSpacing.gutterMd),
                      const Divider(height: 1, color: AppColors.outline),
                      const SizedBox(height: AppSpacing.gutterMd),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.totalReceivedLabel,
                                  style: AppTypography.labelSm.copyWith(
                                    color: AppColors.onPrimaryContainer,
                                  ),
                                ),
                                Text(
                                  formatIndianRupees(report.totalReceivedPaise),
                                  style: AppTypography.titleMd.copyWith(
                                    color: AppColors.onPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.totalExpensesLabel,
                                  style: AppTypography.labelSm.copyWith(
                                    color: AppColors.onPrimaryContainer,
                                  ),
                                ),
                                Text(
                                  formatIndianRupees(report.totalOutflowPaise),
                                  style: AppTypography.titleMd.copyWith(
                                    color: AppColors.onPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const ColdStartBanner(),
          // Month Filter Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageMargin,
              AppSpacing.gutterMd,
              AppSpacing.pageMargin,
              AppSpacing.gutterSm,
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: SelectPillButton(
                        label: l10n.allTimeFilter,
                        selected: selectedMonth == null,
                        onTap: () =>
                            ref.read(reportMonthFilterProvider.notifier).state =
                                null,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.gutterSm),
                    Expanded(
                      child: SelectPillButton(
                        label: l10n.thisMonthFilter,
                        selected: selectedMonth != null,
                        onTap: () {
                          final nowMonth = DateFormat(
                            'yyyy-MM',
                          ).format(DateTime.now());
                          ref.read(reportMonthFilterProvider.notifier).state =
                              nowMonth;
                        },
                      ),
                    ),
                  ],
                ),
                if (selectedMonth != null) ...[
                  const SizedBox(height: AppSpacing.gutterSm),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.gutterSm,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLowest,
                      borderRadius: AppRadius.fullAll,
                      border: Border.all(color: AppColors.outlineVariant),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: () =>
                              ref
                                  .read(reportMonthFilterProvider.notifier)
                                  .state = _shiftMonth(
                                selectedMonth,
                                -1,
                              ),
                          icon: const Icon(Icons.chevron_left_rounded),
                        ),
                        Text(
                          DateFormatter.toMonthDisplay(
                            selectedMonth,
                            localeCode,
                          ),
                          style: AppTypography.titleMd.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                        IconButton(
                          onPressed: () =>
                              ref
                                  .read(reportMonthFilterProvider.notifier)
                                  .state = _shiftMonth(
                                selectedMonth,
                                1,
                              ),
                          icon: const Icon(Icons.chevron_right_rounded),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: reportAsync.when(
              loading: () => const AppLoadingView(),
              error: (err, _) => AppErrorView(
                message: err.toString() == 'NETWORK_ERROR'
                    ? l10n.networkError
                    : err.toString(),
                onRetry: () => ref.invalidate(profitReportProvider),
              ),
              data: (report) {
                if (report.sites.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: () => ref.refresh(profitReportProvider.future),
                    child: ListView(
                      children: [
                        const SizedBox(height: 48),
                        AppEmptyView(
                          icon: Icons.bar_chart_rounded,
                          title: l10n.noProfitDataTitle,
                          subtitle: l10n.noProfitDataSubtitle,
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => ref.refresh(profitReportProvider.future),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.pageMargin,
                      AppSpacing.gutterSm,
                      AppSpacing.pageMargin,
                      100,
                    ),
                    children: [
                      // fl_chart BarChart Card
                      _ProfitChartCard(sites: report.sites),
                      const SizedBox(height: AppSpacing.gutterXl),

                      // Per-Site Breakdown
                      Text(
                        l10n.perSiteBreakdownTitle,
                        style: AppTypography.titleLg,
                      ),
                      const SizedBox(height: AppSpacing.gutterSm),
                      ...report.sites.map(
                        (s) => Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppSpacing.gutterMd,
                          ),
                          child: TactileCard(
                            onTap: () => context.push('/sites/${s.siteId}'),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        s.clientName,
                                        style: AppTypography.titleMd.copyWith(
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.gutterSm),
                                    Text(
                                      formatIndianRupees(s.actualProfitPaise),
                                      style: AppTypography.titleLg.copyWith(
                                        color: s.actualProfitPaise >= 0
                                            ? AppColors.success
                                            : AppColors.error,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.gutterXs),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${l10n.receivedLabel}: ${formatIndianRupees(s.receivedPaise)}',
                                      style: AppTypography.bodyMd,
                                    ),
                                    Text(
                                      '${l10n.spentLabel}: ${formatIndianRupees(s.totalSpentPaise)}',
                                      style: AppTypography.bodyMd,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${l10n.expectedProfitLabel}: ${formatIndianRupees(s.expectedProfitPaise)}',
                                  style: AppTypography.labelSm,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfitChartCard extends StatelessWidget {
  const _ProfitChartCard({required this.sites});

  final List<SiteProfitBreakdownModel> sites;

  static const _barColors = [
    AppColors.secondary,
    AppColors.primaryContainer,
    AppColors.success,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final displayed = sites.take(6).toList();

    final maxAbsPaise = displayed.fold<int>(
      100,
      (prev, s) => math.max(prev, s.actualProfitPaise.abs()),
    );

    final minY = displayed.any((s) => s.actualProfitPaise < 0)
        ? -(maxAbsPaise / 100.0) * 1.2
        : 0.0;
    final maxY = (maxAbsPaise / 100.0) * 1.2;

    return TactileCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l10n.profitBySiteTitle, style: AppTypography.titleLg),
              Text(l10n.netMarginLabel, style: AppTypography.labelSm),
            ],
          ),
          const SizedBox(height: AppSpacing.gutterLg),
          SizedBox(
            height: 200,
            child: BarChart(
              BarChartData(
                minY: minY,
                maxY: maxY == 0 ? 1000 : maxY,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) => const FlLine(
                    color: AppColors.surfaceVariant,
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 56,
                      getTitlesWidget: (val, meta) {
                        if (val == meta.min || val == meta.max) {
                          return const SizedBox.shrink();
                        }
                        return Text(
                          formatIndianRupees((val * 100).round()),
                          style: AppTypography.labelSm.copyWith(fontSize: 10),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      getTitlesWidget: (val, _) {
                        final idx = val.toInt();
                        if (idx < 0 || idx >= displayed.length) {
                          return const SizedBox.shrink();
                        }
                        final name = displayed[idx].clientName.split(' ').first;
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.labelSm,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: List.generate(displayed.length, (i) {
                  final s = displayed[i];
                  final valRupees = s.actualProfitPaise / 100.0;
                  final barColor = s.actualProfitPaise < 0
                      ? AppColors.error
                      : _barColors[i % _barColors.length];
                  return BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: valRupees,
                        width: 24,
                        color: barColor,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(8),
                          bottom: Radius.circular(4),
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
