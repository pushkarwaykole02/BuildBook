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
import '../domain/site_models.dart';
import 'sites_providers.dart';

class SitesScreen extends ConsumerWidget {
  const SitesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final selectedStatus = ref.watch(sitesStatusFilterProvider);
    final sitesAsync = ref.watch(sitesListProvider);

    final ongoingCount = sitesAsync.maybeWhen(
      data: (list) => list.where((s) => s.isOngoing).length,
      orElse: () => 0,
    );

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'sites-add-fab',
        backgroundColor: AppColors.secondary,
        foregroundColor: AppColors.onSecondary,
        onPressed: () => context.push('/sites/new'),
        icon: const Icon(Icons.add_business_rounded),
        label: Text(
          l10n.addSiteButton,
          style: AppTypography.labelLg.copyWith(color: AppColors.onSecondary),
        ),
      ),
      body: Column(
        children: [
          BuildBookHeader(
            title: l10n.sitesTitle,
            subtitle: l10n.ongoingProjectsCount(ongoingCount),
          ),
          const ColdStartBanner(),
          // Search & Status Filter Pills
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
                      ref.read(sitesSearchQueryProvider.notifier).state = v,
                  decoration: InputDecoration(
                    hintText: l10n.searchSitesHint,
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
                        selected: selectedStatus == null,
                        onTap: () =>
                            ref.read(sitesStatusFilterProvider.notifier).state =
                                null,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.gutterSm),
                    Expanded(
                      child: SelectPillButton(
                        label: l10n.filterOngoing,
                        selected: selectedStatus == 'ONGOING',
                        onTap: () =>
                            ref.read(sitesStatusFilterProvider.notifier).state =
                                'ONGOING',
                      ),
                    ),
                    const SizedBox(width: AppSpacing.gutterSm),
                    Expanded(
                      child: SelectPillButton(
                        label: l10n.filterCompleted,
                        selected: selectedStatus == 'COMPLETED',
                        onTap: () =>
                            ref.read(sitesStatusFilterProvider.notifier).state =
                                'COMPLETED',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: sitesAsync.when(
              loading: () => const AppLoadingView(),
              error: (err, _) => AppErrorView(
                message: err.toString() == 'NETWORK_ERROR'
                    ? l10n.networkError
                    : err.toString(),
                onRetry: () => ref.invalidate(sitesListProvider),
              ),
              data: (sites) {
                if (sites.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: () => ref.refresh(sitesListProvider.future),
                    child: ListView(
                      children: [
                        const SizedBox(height: 48),
                        AppEmptyView(
                          icon: Icons.apartment_rounded,
                          title: l10n.noSitesTitle,
                          subtitle: l10n.noSitesSubtitle,
                          action: SizedBox(
                            width: 200,
                            child: ElevatedButton.icon(
                              onPressed: () => context.push('/sites/new'),
                              icon: const Icon(Icons.add_rounded),
                              label: Text(l10n.addSiteButton),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => ref.refresh(sitesListProvider.future),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.pageMargin,
                      AppSpacing.gutterSm,
                      AppSpacing.pageMargin,
                      96,
                    ),
                    itemCount: sites.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.gutterLg),
                    itemBuilder: (context, index) {
                      return _SiteCard(site: sites[index]);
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

class _SiteCard extends StatelessWidget {
  const _SiteCard({required this.site});

  final SiteModel site;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return TactileCard(
      onTap: () => context.push('/sites/${site.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(site.clientName, style: AppTypography.titleLg),
                    const SizedBox(height: 2),
                    Text(
                      site.address,
                      style: AppTypography.bodyMd,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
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
                      color: AppColors.primaryContainer,
                      borderRadius: AppRadius.fullAll,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.groups_rounded,
                          size: 16,
                          color: AppColors.onPrimary,
                        ),
                        const SizedBox(width: AppSpacing.gutterXs),
                        Text(
                          '${site.workersAssignedCount}',
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.onPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!site.isOngoing) ...[
                    const SizedBox(height: AppSpacing.gutterXs),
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
                        l10n.statusCompleted,
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.onSuccessContainer,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.gutterMd),
          Row(
            children: [
              Expanded(
                child: _MetricTile(
                  label: l10n.contractLabel,
                  value: formatIndianRupees(site.contractAmountPaise),
                  bgColor: AppColors.surfaceContainerLow,
                  textColor: AppColors.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              Expanded(
                child: _MetricTile(
                  label: l10n.receivedLabel,
                  value: formatIndianRupees(site.receivedPaise),
                  bgColor: AppColors.successContainer,
                  textColor: AppColors.onSuccessContainer,
                ),
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              Expanded(
                child: _MetricTile(
                  label: l10n.balanceLabel,
                  value: formatIndianRupees(site.balancePaise),
                  bgColor: AppColors.warningContainer,
                  textColor: AppColors.onWarningContainer,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.gutterMd),
          const Divider(height: 1, color: AppColors.surfaceVariant),
          const SizedBox(height: AppSpacing.gutterSm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.viewPaymentsAndExpenses,
                style: AppTypography.labelMd.copyWith(
                  color: AppColors.secondary,
                ),
              ),
              const Icon(
                Icons.arrow_forward_rounded,
                size: 20,
                color: AppColors.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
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
    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutterMd),
      decoration: BoxDecoration(color: bgColor, borderRadius: AppRadius.mdAll),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.labelSm.copyWith(color: textColor),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: AppTypography.titleMd.copyWith(
                color: textColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
