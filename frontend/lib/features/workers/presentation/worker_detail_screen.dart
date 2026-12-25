import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import '../data/worker_payments_repository.dart';
import '../data/workers_repository.dart';
import '../domain/worker_models.dart';
import 'record_pay_screen.dart';
import 'workers_providers.dart';

class WorkerDetailScreen extends ConsumerWidget {
  const WorkerDetailScreen({super.key, required this.workerId});

  final int workerId;

  Future<void> _confirmDeleteWorker(
    BuildContext context,
    WidgetRef ref,
    WorkerModel worker,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.confirmDeleteTitle,
      message: l10n.deleteWorkerConfirm,
      confirmLabel: l10n.delete,
    );

    if (!confirmed) return;
    try {
      await ref.read(workersRepositoryProvider).deleteWorker(worker.id);
      ref.invalidate(workersListProvider);
      ref.invalidate(dashboardProvider);
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.workerDeletedSuccess)));
      context.pop();
    } on ApiException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(backgroundColor: AppColors.error, content: Text(e.message)),
      );
    }
  }

  String _formatDayValue(double dayValue) {
    final snapped = (dayValue * 2).round() / 2;
    return snapped % 1 == 0
        ? snapped.toInt().toString()
        : snapped.toStringAsFixed(1);
  }

  String _localizedAttendanceBadge(AppLocalizations l10n, double dayValue) {
    final snapped = (dayValue * 2).round() / 2;
    if (snapped <= 0) return l10n.statusAbsent;
    if (snapped == 0.5) return l10n.statusHalfDay;
    if (snapped == 1.0) return l10n.statusPresent;
    return l10n.dayValueTotal(_formatDayValue(snapped));
  }

  String _localizedPaymentType(AppLocalizations l10n, String type) {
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

  Future<void> _confirmDeletePayment(
    BuildContext context,
    WidgetRef ref,
    int paymentId,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.confirmDeleteTitle,
      message: l10n.deleteWorkerPaymentConfirm,
      confirmLabel: l10n.delete,
    );

    if (!confirmed) return;
    try {
      await ref.read(workerPaymentsRepositoryProvider).deletePayment(paymentId);
      ref.invalidate(workerDetailProvider(workerId));
      ref.invalidate(workerStatementProvider);
      ref.invalidate(workersListProvider);
      ref.invalidate(dashboardProvider);
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.workerPaymentDeletedSuccess)));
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
    final detailAsync = ref.watch(workerDetailProvider(workerId));

    return detailAsync.when(
      loading: () => Scaffold(
        body: Column(
          children: [
            BuildBookHeader(
              title: l10n.workersTitle,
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
              title: l10n.workersTitle,
              showBackButton: true,
              showSettingsButton: false,
            ),
            const ColdStartBanner(),
            Expanded(
              child: AppErrorView(
                message: err.toString() == 'NETWORK_ERROR'
                    ? l10n.networkError
                    : err.toString(),
                onRetry: () => ref.invalidate(workerDetailProvider(workerId)),
              ),
            ),
          ],
        ),
      ),
      data: (detail) {
        final worker = detail.worker;
        final isAdvance = worker.isAdvanceGiven;
        final daysWorkedStr = worker.totalDaysWorked % 1 == 0
            ? worker.totalDaysWorked.toInt().toString()
            : worker.totalDaysWorked.toString();

        return Scaffold(
          body: Column(
            children: [
              BuildBookHeader(
                title: worker.name,
                subtitle: '${worker.role} • ${worker.phone}',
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
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isAdvance
                                      ? l10n.advanceGivenLabel
                                      : l10n.remainingToPay,
                                  style: AppTypography.labelMd.copyWith(
                                    color: isAdvance
                                        ? AppColors.errorContainer
                                        : AppColors.onPrimaryContainer,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.gutterXs),
                                Text(
                                  isAdvance
                                      ? formatIndianRupees(
                                          worker.advanceGivenPaise,
                                        )
                                      : formatIndianRupees(
                                          worker.salaryToPayPaise,
                                        ),
                                  style: AppTypography.displayLgMobile.copyWith(
                                    color: isAdvance
                                        ? AppColors.errorContainer
                                        : AppColors.onPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: l10n.edit,
                            onPressed: () => context.push(
                              '/workers/${worker.id}/edit',
                              extra: worker,
                            ),
                            icon: const Icon(
                              Icons.edit_rounded,
                              color: AppColors.onPrimaryContainer,
                            ),
                          ),
                          IconButton(
                            tooltip: l10n.delete,
                            onPressed: () =>
                                _confirmDeleteWorker(context, ref, worker),
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              color: AppColors.errorContainer,
                            ),
                          ),
                          Material(
                            color: AppColors.secondary,
                            borderRadius: AppRadius.mdAll,
                            child: InkWell(
                              borderRadius: AppRadius.mdAll,
                              onTap: () => context.push(
                                '/workers/${worker.id}/pay',
                                extra: RecordPayExtra(
                                  workerName: worker.name,
                                  prefillAmountPaise:
                                      worker.salaryToPayPaise > 0
                                      ? worker.salaryToPayPaise
                                      : null,
                                  prefillType: worker.salaryToPayPaise > 0
                                      ? 'SALARY'
                                      : 'ADVANCE',
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.gutterMd,
                                  vertical: AppSpacing.gutterSm,
                                ),
                                child: Text(
                                  l10n.payNow,
                                  style: AppTypography.labelMd.copyWith(
                                    color: AppColors.onSecondary,
                                  ),
                                ),
                              ),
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
                      ref.refresh(workerDetailProvider(workerId).future),
                  child: ListView(
                    padding: const EdgeInsets.all(AppSpacing.pageMargin),
                    children: [
                      // 3-Column Stats Grid (Stitch Worker Detail)
                      Row(
                        children: [
                          Expanded(
                            child: _StatCard(
                              label: l10n.dailyWageShort,
                              value: formatIndianRupees(worker.dailyWagePaise),
                              bgColor: AppColors.surfaceContainerLowest,
                              textColor: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.gutterSm),
                          Expanded(
                            child: _StatCard(
                              label: l10n.daysWorkedLabel,
                              value: daysWorkedStr,
                              bgColor: AppColors.successContainer,
                              textColor: AppColors.onSuccessContainer,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.gutterSm),
                          Expanded(
                            child: _StatCard(
                              label: l10n.daysAbsentLabel,
                              value: '${worker.absentDays}',
                              bgColor: AppColors.errorContainer,
                              textColor: AppColors.onErrorContainer,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: AppSpacing.gutterLg),

                      // Wage & Payment Summary Card
                      TactileCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.wagePaymentSummary,
                              style: AppTypography.titleLg,
                            ),
                            const SizedBox(height: AppSpacing.gutterMd),
                            _SummaryRow(
                              label: l10n.totalEarnedLabel,
                              value: formatIndianRupees(
                                worker.totalEarnedPaise,
                              ),
                              valueColor: AppColors.primary,
                            ),
                            const Divider(color: AppColors.surfaceVariant),
                            _SummaryRow(
                              label: l10n.totalPaidLabel,
                              value: formatIndianRupees(worker.totalPaidPaise),
                              valueColor: AppColors.success,
                            ),
                            const Divider(color: AppColors.surfaceVariant),
                            _SummaryRow(
                              label: isAdvance
                                  ? l10n.advanceGivenLabel
                                  : l10n.remainingToPay,
                              value: isAdvance
                                  ? formatIndianRupees(worker.advanceGivenPaise)
                                  : formatIndianRupees(worker.salaryToPayPaise),
                              valueColor: isAdvance
                                  ? AppColors.error
                                  : AppColors.secondary,
                              bold: true,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: AppSpacing.gutterLg),

                      // Big Call / Record Pay Action Buttons
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryContainer,
                                foregroundColor: AppColors.onPrimary,
                              ),
                              onPressed: () async {
                                await Clipboard.setData(
                                  ClipboardData(text: worker.phone),
                                );
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      '${worker.name}: ${worker.phone}',
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.call_rounded),
                              label: Text(l10n.callWorker),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.gutterMd),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => context.push(
                                '/workers/${worker.id}/pay',
                                extra: RecordPayExtra(workerName: worker.name),
                              ),
                              icon: const Icon(Icons.payments_rounded),
                              label: Text(l10n.recordPay),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: AppSpacing.gutterMd),

                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 54),
                          backgroundColor: AppColors.surfaceContainerLowest,
                        ),
                        onPressed: () =>
                            context.push('/workers/${worker.id}/settlement'),
                        icon: const Icon(Icons.receipt_long_rounded),
                        label: Text(l10n.viewSettlementButton),
                      ),

                      const SizedBox(height: AppSpacing.gutterXl),

                      // Date-wise Payment History (with Edit & Delete)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n.paymentHistoryTitle,
                            style: AppTypography.titleLg,
                          ),
                          TextButton(
                            onPressed: () => context.push(
                              '/workers/${worker.id}/pay',
                              extra: RecordPayExtra(workerName: worker.name),
                            ),
                            child: Text(
                              '+ ${l10n.recordPay}',
                              style: AppTypography.labelMd.copyWith(
                                color: AppColors.secondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.gutterSm),
                      if (detail.payments.isEmpty)
                        TactileCard(
                          child: Text(
                            l10n.noWorkerPayments,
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
                            children: List.generate(detail.payments.length, (
                              i,
                            ) {
                              final p = detail.payments[i];
                              final isLast = i == detail.payments.length - 1;
                              final typeColor = p.type == 'ADVANCE'
                                  ? AppColors.warning
                                  : (p.type == 'SALARY'
                                        ? AppColors.success
                                        : AppColors.secondary);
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
                                                '${_localizedPaymentType(l10n, p.type)} (${p.mode})',
                                                style: AppTypography.titleMd
                                                    .copyWith(color: typeColor),
                                              ),
                                              Text(
                                                '${DateFormatter.toDisplayDate(p.date, localeCode)}${p.siteName != null ? ' • ${p.siteName}' : ''}',
                                                style: AppTypography.bodyMd,
                                              ),
                                              if (p.note != null &&
                                                  p.note!.isNotEmpty)
                                                Text(
                                                  p.note!,
                                                  style: AppTypography.labelSm,
                                                ),
                                            ],
                                          ),
                                        ),
                                        Text(
                                          formatIndianRupees(p.amountPaise),
                                          style: AppTypography.titleLg.copyWith(
                                            color: AppColors.primary,
                                          ),
                                        ),
                                        PopupMenuButton<String>(
                                          onSelected: (action) {
                                            if (action == 'edit') {
                                              context.push(
                                                '/workers/${worker.id}/pay',
                                                extra: RecordPayExtra(
                                                  workerName: worker.name,
                                                  existingPayment: p,
                                                ),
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

                      // Recent Attendance List
                      Text(
                        l10n.recentAttendanceTitle,
                        style: AppTypography.titleLg,
                      ),
                      const SizedBox(height: AppSpacing.gutterSm),
                      if (detail.recentAttendance.isEmpty)
                        TactileCard(
                          child: Text(
                            l10n.noAttendanceHistory,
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
                            children: List.generate(
                              detail.recentAttendance.length,
                              (i) {
                                final a = detail.recentAttendance[i];
                                final isLast =
                                    i == detail.recentAttendance.length - 1;
                                Color badgeBg = AppColors.successContainer;
                                Color badgeFg = AppColors.onSuccessContainer;
                                if (a.dayValue <= 0) {
                                  badgeBg = AppColors.errorContainer;
                                  badgeFg = AppColors.onErrorContainer;
                                } else if (a.dayValue == 0.5) {
                                  badgeBg = AppColors.warningContainer;
                                  badgeFg = AppColors.onWarningContainer;
                                }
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
                                                  DateFormatter.toDisplayDate(
                                                    a.date,
                                                    localeCode,
                                                  ),
                                                  style: AppTypography.titleMd,
                                                ),
                                                if (a.siteName != null)
                                                  Text(
                                                    a.siteName!,
                                                    style: AppTypography.bodyMd,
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
                                              color: badgeBg,
                                              borderRadius: AppRadius.fullAll,
                                            ),
                                            child: Text(
                                              _localizedAttendanceBadge(
                                                l10n,
                                                a.dayValue,
                                              ),
                                              style: AppTypography.labelSm
                                                  .copyWith(color: badgeFg),
                                            ),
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
                              },
                            ),
                          ),
                        ),
                      const SizedBox(height: AppSpacing.gutterXl),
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

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.bgColor,
    required this.textColor,
  });

  final String label;
  final String value;
  final Color bgColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return TactileCard(
      backgroundColor: bgColor,
      padding: const EdgeInsets.all(AppSpacing.gutterMd),
      child: Column(
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.labelSm.copyWith(color: textColor),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.gutterXs),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: AppTypography.headlineMd.copyWith(color: textColor),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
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
              style: bold ? AppTypography.titleMd : AppTypography.bodyLg,
            ),
          ),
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
