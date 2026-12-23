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
import '../../../core/widgets/select_pill_button.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/tactile_card.dart';
import '../domain/worker_models.dart';
import 'workers_providers.dart';

class WorkersScreen extends ConsumerWidget {
  const WorkersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final activeFilter = ref.watch(workersActiveFilterProvider);
    final workersAsync = ref.watch(workersListProvider);

    final activeCount = workersAsync.maybeWhen(
      data: (list) => list.where((w) => w.isActive).length,
      orElse: () => 0,
    );

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'workers-add-fab',
        backgroundColor: AppColors.secondary,
        foregroundColor: AppColors.onSecondary,
        onPressed: () => context.push('/workers/new'),
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: Text(
          l10n.addWorkerButton,
          style: AppTypography.labelLg.copyWith(color: AppColors.onSecondary),
        ),
      ),
      body: Column(
        children: [
          BuildBookHeader(
            title: l10n.workersTitle,
            subtitle: l10n.activeWorkersCount(activeCount),
            showBackButton: true,
          ),
          const ColdStartBanner(),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageMargin,
              AppSpacing.gutterMd,
              AppSpacing.pageMargin,
              AppSpacing.gutterSm,
            ),
            child: Column(
              children: [
                TextField(
                  onChanged: (v) =>
                      ref.read(workersSearchQueryProvider.notifier).state = v,
                  decoration: InputDecoration(
                    hintText: l10n.searchWorkersHint,
                    prefixIcon: const Icon(Icons.search_rounded),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.gutterMd,
                      vertical: AppSpacing.gutterMd,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.gutterSm),
                Row(
                  children: [
                    Expanded(
                      child: SelectPillButton(
                        label: l10n.filterAll,
                        selected: activeFilter == null,
                        onTap: () =>
                            ref
                                    .read(workersActiveFilterProvider.notifier)
                                    .state =
                                null,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.gutterSm),
                    Expanded(
                      child: SelectPillButton(
                        label: l10n.filterActive,
                        selected: activeFilter == true,
                        onTap: () =>
                            ref
                                    .read(workersActiveFilterProvider.notifier)
                                    .state =
                                true,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.gutterSm),
                    Expanded(
                      child: SelectPillButton(
                        label: l10n.filterInactive,
                        selected: activeFilter == false,
                        onTap: () =>
                            ref
                                    .read(workersActiveFilterProvider.notifier)
                                    .state =
                                false,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: workersAsync.when(
              loading: () => const AppLoadingView(),
              error: (err, _) => AppErrorView(
                message: err.toString() == 'NETWORK_ERROR'
                    ? l10n.networkError
                    : err.toString(),
                onRetry: () => ref.invalidate(workersListProvider),
              ),
              data: (workers) {
                if (workers.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: () => ref.refresh(workersListProvider.future),
                    child: ListView(
                      children: [
                        const SizedBox(height: 48),
                        AppEmptyView(
                          icon: Icons.engineering_rounded,
                          title: l10n.noWorkersTitle,
                          subtitle: l10n.noWorkersSubtitle,
                          action: SizedBox(
                            width: 210,
                            child: ElevatedButton.icon(
                              onPressed: () => context.push('/workers/new'),
                              icon: const Icon(Icons.person_add_rounded),
                              label: Text(l10n.addWorkerButton),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => ref.refresh(workersListProvider.future),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.pageMargin,
                      AppSpacing.gutterSm,
                      AppSpacing.pageMargin,
                      96,
                    ),
                    itemCount: workers.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.gutterMd),
                    itemBuilder: (context, index) {
                      return _WorkerCard(worker: workers[index]);
                    },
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

class _WorkerCard extends StatelessWidget {
  const _WorkerCard({required this.worker});

  final WorkerModel worker;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isAdvance = worker.isAdvanceGiven;

    return TactileCard(
      onTap: () => context.push('/workers/${worker.id}'),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: worker.isActive
                  ? AppColors.primaryContainer
                  : AppColors.surfaceContainerHigh,
              borderRadius: AppRadius.mdAll,
            ),
            child: Icon(
              Icons.engineering_rounded,
              color: worker.isActive
                  ? AppColors.onPrimaryContainer
                  : AppColors.outline,
              size: 26,
            ),
          ),
          const SizedBox(width: AppSpacing.gutterMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(worker.name, style: AppTypography.titleLg),
                const SizedBox(height: 2),
                Text(
                  '${worker.role} • ${formatIndianRupees(worker.dailyWagePaise)}${l10n.perDaySuffix}',
                  style: AppTypography.bodyMd,
                ),
                Text(
                  worker.phone,
                  style: AppTypography.labelSm.copyWith(
                    color: AppColors.outline,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.gutterSm),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.gutterMd,
                  vertical: AppSpacing.gutterXs,
                ),
                decoration: BoxDecoration(
                  color: isAdvance
                      ? AppColors.errorContainer
                      : (worker.remainingPaise > 0
                            ? AppColors.warningContainer
                            : AppColors.successContainer),
                  borderRadius: AppRadius.fullAll,
                ),
                child: Text(
                  isAdvance
                      ? formatIndianRupees(worker.advanceGivenPaise)
                      : formatIndianRupees(worker.salaryToPayPaise),
                  style: AppTypography.titleMd.copyWith(
                    color: isAdvance
                        ? AppColors.onErrorContainer
                        : (worker.remainingPaise > 0
                              ? AppColors.onWarningContainer
                              : AppColors.onSuccessContainer),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (isAdvance) ...[
                const SizedBox(height: 2),
                Text(
                  l10n.advanceGivenLabel,
                  style: AppTypography.labelSm.copyWith(
                    color: AppColors.error,
                    fontSize: 11,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right_rounded, color: AppColors.outline),
        ],
      ),
    );
  }
}
