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
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/tactile_card.dart';
import '../domain/worker_models.dart';
import '../utils/statement_sharer.dart';
import 'record_pay_screen.dart';
import 'workers_providers.dart';

class MonthEndSettlementScreen extends ConsumerStatefulWidget {
  const MonthEndSettlementScreen({super.key, required this.workerId});

  final int workerId;

  @override
  ConsumerState<MonthEndSettlementScreen> createState() =>
      _MonthEndSettlementScreenState();
}

class _MonthEndSettlementScreenState
    extends ConsumerState<MonthEndSettlementScreen> {
  late String _selectedMonth;
  bool _sharing = false;

  @override
  void initState() {
    super.initState();
    _selectedMonth = DateFormat('yyyy-MM').format(DateTime.now());
  }

  void _shiftMonth(int delta) {
    final parts = _selectedMonth.split('-').map(int.parse).toList();
    final dt = DateTime(parts[0], parts[1] + delta, 1);
    setState(() {
      _selectedMonth = DateFormat('yyyy-MM').format(dt);
    });
  }

  Future<void> _pickMonth() async {
    final parts = _selectedMonth.split('-').map(int.parse).toList();
    final initial = DateTime(parts[0], parts[1], 1);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      initialDatePickerMode: DatePickerMode.year,
    );
    if (picked != null) {
      setState(() {
        _selectedMonth = DateFormat('yyyy-MM').format(picked);
      });
    }
  }

  Future<void> _openShareSheet(
    WorkerStatementModel statement,
    AppLocalizations l10n,
    String localeCode,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.gutterXl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.shareStatementButton, style: AppTypography.headlineMd),
              const SizedBox(height: AppSpacing.gutterLg),
              ElevatedButton.icon(
                onPressed: () async {
                  Navigator.of(ctx).pop();
                  setState(() => _sharing = true);
                  try {
                    await StatementSharer.sharePdf(
                      statement: statement,
                      l10n: l10n,
                      localeCode: localeCode,
                    );
                  } finally {
                    if (mounted) setState(() => _sharing = false);
                  }
                },
                icon: const Icon(Icons.picture_as_pdf_rounded),
                label: Text(l10n.sharePdfOption),
              ),
              const SizedBox(height: AppSpacing.gutterMd),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 54),
                ),
                onPressed: () async {
                  Navigator.of(ctx).pop();
                  await StatementSharer.shareWhatsAppText(
                    statement: statement,
                    l10n: l10n,
                    localeCode: localeCode,
                  );
                },
                icon: const Icon(Icons.chat_rounded, color: AppColors.success),
                label: Text(l10n.shareTextOption),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _localizedType(AppLocalizations l10n, String type) {
    switch (type) {
      case 'ADVANCE':
        return l10n.typeAdvance;
      case 'SALARY':
        return l10n.typeSalary;
      case 'BONUS':
        return l10n.typeBonus;
      default:
        return type;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeCode = ref.watch(localeProvider).languageCode;
    final statementAsync = ref.watch(
      workerStatementProvider((
        workerId: widget.workerId,
        month: _selectedMonth,
      )),
    );

    return Scaffold(
      body: Column(
        children: [
          BuildBookHeader(
            title: l10n.settlementTitle,
            subtitle: statementAsync.maybeWhen(
              data: (s) => '${s.worker.name} • ${s.worker.role}',
              orElse: () => null,
            ),
            showBackButton: true,
            showSettingsButton: false,
            heroChild: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.gutterSm,
                vertical: AppSpacing.gutterXs,
              ),
              decoration: BoxDecoration(
                color: AppColors.primaryContainer,
                borderRadius: AppRadius.fullAll,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    tooltip: l10n.previousMonth,
                    onPressed: () => _shiftMonth(-1),
                    icon: const Icon(
                      Icons.chevron_left_rounded,
                      color: AppColors.onPrimary,
                      size: 28,
                    ),
                  ),
                  InkWell(
                    onTap: _pickMonth,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.gutterMd,
                        vertical: AppSpacing.gutterSm,
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_month_rounded,
                            color: AppColors.secondaryContainer,
                            size: 20,
                          ),
                          const SizedBox(width: AppSpacing.gutterSm),
                          Text(
                            DateFormatter.toMonthDisplay(
                              _selectedMonth,
                              localeCode,
                            ),
                            style: AppTypography.titleLg.copyWith(
                              color: AppColors.onPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.nextMonth,
                    onPressed: () => _shiftMonth(1),
                    icon: const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.onPrimary,
                      size: 28,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const ColdStartBanner(),
          Expanded(
            child: statementAsync.when(
              loading: () => const AppLoadingView(),
              error: (err, _) => AppErrorView(
                message: err.toString() == 'NETWORK_ERROR'
                    ? l10n.networkError
                    : err.toString(),
                onRetry: () => ref.invalidate(
                  workerStatementProvider((
                    workerId: widget.workerId,
                    month: _selectedMonth,
                  )),
                ),
              ),
              data: (st) {
                final daysWorkedStr = st.totalDaysWorked % 1 == 0
                    ? st.totalDaysWorked.toInt().toString()
                    : st.totalDaysWorked.toString();

                final otherPayments = st.payments
                    .where((p) => p.type != 'ADVANCE')
                    .toList();

                return RefreshIndicator(
                  onRefresh: () => ref.refresh(
                    workerStatementProvider((
                      workerId: widget.workerId,
                      month: _selectedMonth,
                    )).future,
                  ),
                  child: ListView(
                    padding: const EdgeInsets.all(AppSpacing.pageMargin),
                    children: [
                      // Face-to-face big settlement banner
                      TactileCard(
                        backgroundColor: st.isAdvanceGiven
                            ? AppColors.errorContainer
                            : (st.salaryToPayPaise == 0
                                  ? AppColors.successContainer
                                  : AppColors.primary),
                        padding: const EdgeInsets.all(AppSpacing.gutterXl),
                        child: Column(
                          children: [
                            Text(
                              st.isAdvanceGiven
                                  ? l10n.advanceGivenLabel
                                  : (st.salaryToPayPaise == 0
                                        ? l10n.settledZeroLabel
                                        : l10n.salaryToPayToday),
                              style: AppTypography.titleLg.copyWith(
                                color: st.isAdvanceGiven
                                    ? AppColors.onErrorContainer
                                    : (st.salaryToPayPaise == 0
                                          ? AppColors.onSuccessContainer
                                          : AppColors.onPrimaryContainer),
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppSpacing.gutterSm),
                            Text(
                              st.isAdvanceGiven
                                  ? formatIndianRupees(st.advanceGivenPaise)
                                  : formatIndianRupees(st.salaryToPayPaise),
                              style: AppTypography.displayLg.copyWith(
                                color: st.isAdvanceGiven
                                    ? AppColors.error
                                    : (st.salaryToPayPaise == 0
                                          ? AppColors.success
                                          : AppColors.onPrimary),
                              ),
                            ),
                            if (st.salaryToPayPaise > 0) ...[
                              const SizedBox(height: AppSpacing.gutterLg),
                              ElevatedButton.icon(
                                onPressed: () => context.push(
                                  '/workers/${widget.workerId}/pay',
                                  extra: RecordPayExtra(
                                    workerName: st.worker.name,
                                    prefillAmountPaise: st.salaryToPayPaise,
                                    prefillType: 'SALARY',
                                  ),
                                ),
                                icon: const Icon(Icons.check_circle_rounded),
                                label: Text(l10n.paySalaryNow),
                              ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: AppSpacing.gutterLg),

                      // Days Worked & Earned Summary (Large face-to-face numbers)
                      TactileCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _LargeRow(
                              label: l10n.daysWorkedLabel,
                              value:
                                  '$daysWorkedStr (${l10n.presentHalfSummary(st.presentDays, st.halfDays)})',
                              valueColor: AppColors.primary,
                            ),
                            const Divider(color: AppColors.surfaceVariant),
                            _LargeRow(
                              label: l10n.dailyWageShort,
                              value: formatIndianRupees(
                                st.worker.dailyWagePaise,
                              ),
                              valueColor: AppColors.onSurface,
                            ),
                            const Divider(color: AppColors.surfaceVariant),
                            _LargeRow(
                              label: l10n.totalEarnedLabel,
                              value: formatIndianRupees(st.earnedPaise),
                              valueColor: AppColors.primary,
                              bold: true,
                            ),
                            if (st.carryForwardAdvancePaise > 0) ...[
                              const Divider(color: AppColors.surfaceVariant),
                              _LargeRow(
                                label: l10n.advanceCarriedForward,
                                value:
                                    '-${formatIndianRupees(st.carryForwardAdvancePaise)}',
                                valueColor: AppColors.error,
                                bold: true,
                              ),
                            ],
                            if (st.previousUnpaidPaise > 0) ...[
                              const Divider(color: AppColors.surfaceVariant),
                              _LargeRow(
                                label: l10n.previousUnpaidBalance,
                                value:
                                    '+${formatIndianRupees(st.previousUnpaidPaise)}',
                                valueColor: AppColors.success,
                                bold: true,
                              ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: AppSpacing.gutterLg),

                      // Absent Days & Dates
                      TactileCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  l10n.absentDatesLabel,
                                  style: AppTypography.titleLg,
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.gutterMd,
                                    vertical: AppSpacing.gutterXs,
                                  ),
                                  decoration: BoxDecoration(
                                    color: st.absentDays > 0
                                        ? AppColors.errorContainer
                                        : AppColors.successContainer,
                                    borderRadius: AppRadius.fullAll,
                                  ),
                                  child: Text(
                                    '${st.absentDays}',
                                    style: AppTypography.titleMd.copyWith(
                                      color: st.absentDays > 0
                                          ? AppColors.onErrorContainer
                                          : AppColors.onSuccessContainer,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.gutterSm),
                            if (st.absentDates.isEmpty)
                              Text(
                                l10n.noAbsentDays,
                                style: AppTypography.bodyLg,
                              )
                            else
                              Wrap(
                                spacing: AppSpacing.gutterSm,
                                runSpacing: AppSpacing.gutterSm,
                                children: st.absentDates
                                    .map(
                                      (d) => Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AppSpacing.gutterMd,
                                          vertical: AppSpacing.gutterXs,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.errorContainer,
                                          borderRadius: AppRadius.fullAll,
                                        ),
                                        child: Text(
                                          DateFormatter.toDisplayDate(
                                            d,
                                            localeCode,
                                          ),
                                          style: AppTypography.labelMd.copyWith(
                                            color: AppColors.onErrorContainer,
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                          ],
                        ),
                      ),

                      const SizedBox(height: AppSpacing.gutterLg),

                      // Advances Taken in Month
                      TactileCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.advancesTakenTitle,
                              style: AppTypography.titleLg,
                            ),
                            const SizedBox(height: AppSpacing.gutterSm),
                            if (st.advances.isEmpty)
                              Text(
                                l10n.noAdvancesInMonth,
                                style: AppTypography.bodyLg,
                              )
                            else
                              ...st.advances.map(
                                (p) => Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: AppSpacing.gutterXs,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              DateFormatter.toDisplayDate(
                                                p.date,
                                                localeCode,
                                              ),
                                              style: AppTypography.titleMd,
                                            ),
                                            if (p.note != null &&
                                                p.note!.isNotEmpty)
                                              Text(
                                                p.note!,
                                                style: AppTypography.bodyMd,
                                              ),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        formatIndianRupees(p.amountPaise),
                                        style: AppTypography.titleLg.copyWith(
                                          color: AppColors.error,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            if (otherPayments.isNotEmpty) ...[
                              const Divider(color: AppColors.surfaceVariant),
                              Text(
                                l10n.otherPaymentsTitle,
                                style: AppTypography.titleMd,
                              ),
                              const SizedBox(height: AppSpacing.gutterXs),
                              ...otherPayments.map(
                                (p) => Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: AppSpacing.gutterXs,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          '${DateFormatter.toDisplayDate(p.date, localeCode)} • ${_localizedType(l10n, p.type)}${p.note != null && p.note!.isNotEmpty ? ' (${p.note})' : ''}',
                                          style: AppTypography.bodyLg,
                                        ),
                                      ),
                                      Text(
                                        formatIndianRupees(p.amountPaise),
                                        style: AppTypography.titleMd.copyWith(
                                          color: AppColors.success,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                            const Divider(color: AppColors.surfaceVariant),
                            _LargeRow(
                              label: l10n.totalTakenLabel,
                              value: formatIndianRupees(st.totalPaidPaise),
                              valueColor: AppColors.primary,
                              bold: true,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: AppSpacing.gutterXl),

                      // Share Statement (PDF + WhatsApp Text)
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryContainer,
                          foregroundColor: AppColors.onPrimary,
                        ),
                        onPressed: _sharing
                            ? null
                            : () => _openShareSheet(st, l10n, localeCode),
                        icon: _sharing
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: AppColors.onPrimary,
                                ),
                              )
                            : const Icon(Icons.share_rounded),
                        label: Text(l10n.shareStatementButton),
                      ),
                      const SizedBox(height: AppSpacing.gutterXl),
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

class _LargeRow extends StatelessWidget {
  const _LargeRow({
    required this.label,
    required this.value,
    required this.valueColor,
    this.bold = false,
  });

  final String label;
  final String value;
  final Color valueColor;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.gutterSm),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: bold ? AppTypography.titleLg : AppTypography.bodyLg,
            ),
          ),
          const SizedBox(width: AppSpacing.gutterSm),
          Text(
            value,
            style: (bold ? AppTypography.headlineMd : AppTypography.titleLg)
                .copyWith(color: valueColor),
          ),
        ],
      ),
    );
  }
}
