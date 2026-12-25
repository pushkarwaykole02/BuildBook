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
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/tactile_card.dart';
import '../../dashboard/presentation/dashboard_providers.dart';
import '../../sites/domain/site_models.dart';
import '../../sites/presentation/sites_providers.dart';
import '../../workers/domain/worker_models.dart';
import '../../workers/presentation/workers_providers.dart';
import '../data/attendance_repository.dart';
import '../domain/attendance_models.dart';
import 'attendance_providers.dart';

class AttendanceScreen extends ConsumerStatefulWidget {
  const AttendanceScreen({super.key});

  @override
  ConsumerState<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends ConsumerState<AttendanceScreen> {
  String? _hydratedDate;
  final Map<int, int> _siteByWorker = {};
  final Map<int, double> _dayValueByWorker = {};
  bool _dirty = false;
  bool _saving = false;

  static double _snapHalf(double value) {
    final clamped = value.clamp(0.0, 3.0);
    return (clamped * 2).round() / 2.0;
  }

  static String _formatDayValue(double value) {
    final snapped = _snapHalf(value);
    return snapped % 1 == 0
        ? snapped.toInt().toString()
        : snapped.toStringAsFixed(1);
  }

  void _syncFromSnapshot(AttendanceDaySnapshot snapshot) {
    if (_hydratedDate == snapshot.date && _dirty) return;
    if (_hydratedDate == snapshot.date && _siteByWorker.isNotEmpty) return;

    _hydratedDate = snapshot.date;
    _siteByWorker.clear();
    _dayValueByWorker.clear();
    _dirty = false;

    for (final rec in snapshot.recordsForDate) {
      _siteByWorker[rec.workerId] = rec.siteId;
      _dayValueByWorker[rec.workerId] = _snapHalf(rec.dayValue);
    }

    for (final w in snapshot.workers) {
      if (!_siteByWorker.containsKey(w.id)) {
        final suggestedSiteId =
            snapshot.lastKnownSiteByWorker[w.id] ??
            (snapshot.sites.isNotEmpty ? snapshot.sites.first.id : null);
        if (suggestedSiteId != null) {
          _siteByWorker[w.id] = suggestedSiteId;
        }
      }
    }
  }

  Future<void> _pickDate(String currentDate) async {
    final initial = DateTime.tryParse(currentDate) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked == null) return;
    _hydratedDate = null;
    _dirty = false;
    ref.read(attendanceDateProvider.notifier).state = DateFormatter.toIsoDate(
      picked,
    );
  }

  void _markAllPresent(List<WorkerModel> workers, List<SiteModel> sites) {
    if (sites.isEmpty) return;
    setState(() {
      for (final w in workers) {
        _siteByWorker.putIfAbsent(w.id, () => sites.first.id);
        _dayValueByWorker[w.id] = 1.0;
      }
      _dirty = true;
    });
  }

  void _markSitePresent(int siteId, List<WorkerModel> siteWorkers) {
    setState(() {
      for (final w in siteWorkers) {
        _siteByWorker[w.id] = siteId;
        _dayValueByWorker[w.id] = 1.0;
      }
      _dirty = true;
    });
  }

  void _updateWorkerDayValue(
    int workerId,
    int? fallbackSiteId,
    double nextDayValue,
  ) {
    setState(() {
      if (fallbackSiteId != null) {
        _siteByWorker[workerId] = fallbackSiteId;
      }
      _dayValueByWorker[workerId] = _snapHalf(nextDayValue);
      _dirty = true;
    });
  }

  Future<void> _save(AttendanceDaySnapshot snapshot) async {
    final l10n = AppLocalizations.of(context);
    final entries = <BulkAttendanceEntry>[];
    for (final w in snapshot.workers) {
      final dayValue = _dayValueByWorker[w.id];
      final siteId = _siteByWorker[w.id];
      if (dayValue != null && siteId != null) {
        entries.add(
          BulkAttendanceEntry(
            workerId: w.id,
            siteId: siteId,
            dayValue: _snapHalf(dayValue),
          ),
        );
      }
    }

    if (entries.isEmpty) return;

    setState(() => _saving = true);
    try {
      final count = await ref
          .read(attendanceRepositoryProvider)
          .bulkMarkAttendance(date: snapshot.date, entries: entries);
      setState(() => _dirty = false);
      ref.invalidate(attendanceSnapshotProvider);
      ref.invalidate(dashboardProvider);
      ref.invalidate(workersListProvider);
      ref.invalidate(sitesListProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.success,
          content: Text(l10n.attendanceSavedSuccess(count)),
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(backgroundColor: AppColors.error, content: Text(e.message)),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeCode = ref.watch(localeProvider).languageCode;
    final date = ref.watch(attendanceDateProvider);
    final snapshotAsync = ref.watch(attendanceSnapshotProvider);

    return snapshotAsync.when(
      loading: () => Scaffold(
        body: Column(
          children: [
            BuildBookHeader(
              title: l10n.dailyAttendanceTitle,
              subtitle: DateFormatter.toDisplayDate(date, localeCode),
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
              title: l10n.dailyAttendanceTitle,
              subtitle: DateFormatter.toDisplayDate(date, localeCode),
            ),
            const ColdStartBanner(),
            Expanded(
              child: AppErrorView(
                message: err.toString() == 'NETWORK_ERROR'
                    ? l10n.networkError
                    : err.toString(),
                onRetry: () {
                  _hydratedDate = null;
                  _dirty = false;
                  ref.invalidate(attendanceSnapshotProvider);
                },
              ),
            ),
          ],
        ),
      ),
      data: (snapshot) {
        _syncFromSnapshot(snapshot);

        final workingCount = _dayValueByWorker.values
            .where((v) => v > 0)
            .length;
        final totalDaysSum = _dayValueByWorker.values.fold<double>(
          0.0,
          (sum, v) => sum + v,
        );
        final markedCount = _dayValueByWorker.length;
        final totalWorkers = snapshot.workers.length;

        // Group active workers by their assigned site
        final workersBySite = <int, List<WorkerModel>>{};
        final unassignedWorkers = <WorkerModel>[];
        for (final s in snapshot.sites) {
          workersBySite[s.id] = [];
        }
        for (final w in snapshot.workers) {
          final siteId = _siteByWorker[w.id];
          if (siteId != null && workersBySite.containsKey(siteId)) {
            workersBySite[siteId]!.add(w);
          } else {
            unassignedWorkers.add(w);
          }
        }

        return Scaffold(
          bottomNavigationBar: _dirty
              ? SafeArea(
                  top: false,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.pageMargin,
                      AppSpacing.gutterSm,
                      AppSpacing.pageMargin,
                      AppSpacing.gutterMd,
                    ),
                    color: AppColors.background,
                    child: ElevatedButton.icon(
                      onPressed: _saving ? null : () => _save(snapshot),
                      icon: _saving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: AppColors.onSecondary,
                              ),
                            )
                          : const Icon(Icons.check_circle_rounded),
                      label: Text('${l10n.saveAttendance} ($markedCount)'),
                    ),
                  ),
                )
              : null,
          body: Column(
            children: [
              BuildBookHeader(
                title: l10n.dailyAttendanceTitle,
                subtitle: DateFormatter.toDisplayDate(date, localeCode),
                heroChild: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.gutterLg,
                    vertical: AppSpacing.gutterMd,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: AppRadius.mdAll,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.todayAttendanceDaysSummary(
                            workingCount,
                            _formatDayValue(totalDaysSum),
                          ),
                          style: AppTypography.labelLg.copyWith(
                            color: AppColors.onPrimary,
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () => _pickDate(date),
                        borderRadius: AppRadius.fullAll,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.gutterMd,
                            vertical: AppSpacing.gutterXs,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.secondary,
                            borderRadius: AppRadius.fullAll,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.calendar_today_rounded,
                                size: 14,
                                color: AppColors.onSecondary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '$markedCount / $totalWorkers',
                                style: AppTypography.labelMd.copyWith(
                                  color: AppColors.onSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const ColdStartBanner(),
              Expanded(
                child: (snapshot.sites.isEmpty || snapshot.workers.isEmpty)
                    ? RefreshIndicator(
                        onRefresh: () {
                          _hydratedDate = null;
                          _dirty = false;
                          return ref.refresh(attendanceSnapshotProvider.future);
                        },
                        child: ListView(
                          children: [
                            const SizedBox(height: 48),
                            AppEmptyView(
                              icon: Icons.fact_check_rounded,
                              title: l10n.dailyAttendanceTitle,
                              subtitle: l10n.needSitesAndWorkers,
                              action: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  if (snapshot.sites.isEmpty)
                                    OutlinedButton(
                                      onPressed: () =>
                                          context.push('/sites/new'),
                                      child: Text(l10n.addSiteButton),
                                    ),
                                  if (snapshot.sites.isEmpty &&
                                      snapshot.workers.isEmpty)
                                    const SizedBox(width: 12),
                                  if (snapshot.workers.isEmpty)
                                    OutlinedButton(
                                      onPressed: () =>
                                          context.push('/workers/new'),
                                      child: Text(l10n.addWorkerButton),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () {
                          _hydratedDate = null;
                          _dirty = false;
                          return ref.refresh(attendanceSnapshotProvider.future);
                        },
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.pageMargin,
                            AppSpacing.gutterMd,
                            AppSpacing.pageMargin,
                            32,
                          ),
                          children: [
                            // Global Mark All Present + Date Picker Row
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () => _pickDate(date),
                                    icon: const Icon(
                                      Icons.calendar_month_rounded,
                                    ),
                                    label: Text(
                                      DateFormatter.toDisplayDate(
                                        date,
                                        localeCode,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.gutterSm),
                                Expanded(
                                  child: ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.success,
                                      foregroundColor: AppColors.onSuccess,
                                      minimumSize: const Size(0, 50),
                                    ),
                                    onPressed: () => _markAllPresent(
                                      snapshot.workers,
                                      snapshot.sites,
                                    ),
                                    icon: const Icon(Icons.done_all_rounded),
                                    label: Text(
                                      l10n.markAllPresent,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.labelMd.copyWith(
                                        color: AppColors.onSuccess,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.gutterLg),

                            // Site-grouped sections
                            for (final site in snapshot.sites)
                              if ((workersBySite[site.id] ?? const [])
                                  .isNotEmpty) ...[
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        site.clientName,
                                        style: AppTypography.titleLg,
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () => _markSitePresent(
                                        site.id,
                                        workersBySite[site.id]!,
                                      ),
                                      child: Text(
                                        l10n.markAllPresent,
                                        style: AppTypography.labelSm.copyWith(
                                          color: AppColors.success,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.gutterMd,
                                        vertical: AppSpacing.gutterXs,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.surfaceVariant,
                                        borderRadius: AppRadius.fullAll,
                                      ),
                                      child: Text(
                                        l10n.siteWorkersCount(
                                          workersBySite[site.id]!.length,
                                        ),
                                        style: AppTypography.labelMd,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.gutterSm),
                                ...workersBySite[site.id]!.map(
                                  (w) => Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: AppSpacing.gutterMd,
                                    ),
                                    child: _WorkerAttendanceCard(
                                      worker: w,
                                      sites: snapshot.sites,
                                      selectedSiteId: _siteByWorker[w.id],
                                      dayValue: _dayValueByWorker[w.id],
                                      onSiteChanged: (newSiteId) {
                                        setState(() {
                                          _siteByWorker[w.id] = newSiteId;
                                          _dirty = true;
                                        });
                                      },
                                      onAddFullDay: () {
                                        final cur =
                                            _dayValueByWorker[w.id] ?? 0.0;
                                        _updateWorkerDayValue(
                                          w.id,
                                          site.id,
                                          cur + 1.0,
                                        );
                                      },
                                      onAddHalfDay: () {
                                        final cur =
                                            _dayValueByWorker[w.id] ?? 0.0;
                                        _updateWorkerDayValue(
                                          w.id,
                                          site.id,
                                          cur + 0.5,
                                        );
                                      },
                                      onMarkAbsent: () => _updateWorkerDayValue(
                                        w.id,
                                        site.id,
                                        0.0,
                                      ),
                                      onDecrement: () {
                                        final cur =
                                            _dayValueByWorker[w.id] ?? 0.0;
                                        _updateWorkerDayValue(
                                          w.id,
                                          site.id,
                                          cur - 0.5,
                                        );
                                      },
                                    ),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.gutterMd),
                              ],

                            if (unassignedWorkers.isNotEmpty) ...[
                              Text(
                                l10n.unassignedWorkersTitle,
                                style: AppTypography.titleLg,
                              ),
                              const SizedBox(height: AppSpacing.gutterSm),
                              ...unassignedWorkers.map(
                                (w) => Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: AppSpacing.gutterMd,
                                  ),
                                  child: _WorkerAttendanceCard(
                                    worker: w,
                                    sites: snapshot.sites,
                                    selectedSiteId: _siteByWorker[w.id],
                                    dayValue: _dayValueByWorker[w.id],
                                    onSiteChanged: (newSiteId) {
                                      setState(() {
                                        _siteByWorker[w.id] = newSiteId;
                                        _dirty = true;
                                      });
                                    },
                                    onAddFullDay: () {
                                      final cur =
                                          _dayValueByWorker[w.id] ?? 0.0;
                                      _updateWorkerDayValue(
                                        w.id,
                                        _siteByWorker[w.id] ??
                                            snapshot.sites.first.id,
                                        cur + 1.0,
                                      );
                                    },
                                    onAddHalfDay: () {
                                      final cur =
                                          _dayValueByWorker[w.id] ?? 0.0;
                                      _updateWorkerDayValue(
                                        w.id,
                                        _siteByWorker[w.id] ??
                                            snapshot.sites.first.id,
                                        cur + 0.5,
                                      );
                                    },
                                    onMarkAbsent: () => _updateWorkerDayValue(
                                      w.id,
                                      _siteByWorker[w.id] ??
                                          snapshot.sites.first.id,
                                      0.0,
                                    ),
                                    onDecrement: () {
                                      final cur =
                                          _dayValueByWorker[w.id] ?? 0.0;
                                      _updateWorkerDayValue(
                                        w.id,
                                        _siteByWorker[w.id] ??
                                            snapshot.sites.first.id,
                                        cur - 0.5,
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ],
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

class _WorkerAttendanceCard extends StatelessWidget {
  const _WorkerAttendanceCard({
    required this.worker,
    required this.sites,
    required this.selectedSiteId,
    required this.dayValue,
    required this.onSiteChanged,
    required this.onAddFullDay,
    required this.onAddHalfDay,
    required this.onMarkAbsent,
    required this.onDecrement,
  });

  final WorkerModel worker;
  final List<SiteModel> sites;
  final int? selectedSiteId;
  final double? dayValue;
  final ValueChanged<int> onSiteChanged;
  final VoidCallback onAddFullDay;
  final VoidCallback onAddHalfDay;
  final VoidCallback onMarkAbsent;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final currentDay = dayValue;
    final snapped = currentDay == null ? null : (currentDay * 2).round() / 2.0;
    final hasValue = snapped != null;
    final halves = snapped == null ? 0 : (snapped * 2).round();
    final dayStr = snapped == null
        ? ''
        : (snapped % 1 == 0
              ? snapped.toInt().toString()
              : snapped.toStringAsFixed(1));
    final earnedPaise = (worker.dailyWagePaise * halves) ~/ 2;
    final canDecrement = snapped != null && snapped > 0;
    final isFullSelected = snapped != null && snapped >= 1.0;
    final isHalfSelected = snapped != null && snapped > 0 && halves % 2 == 1;
    final isAbsentSelected = snapped != null && snapped == 0.0;

    return TactileCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => context.push('/workers/${worker.id}'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(worker.name, style: AppTypography.titleLg),
                      Text(
                        '${worker.role} • ${formatIndianRupees(worker.dailyWagePaise)}${l10n.perDaySuffix}',
                        style: AppTypography.bodyMd,
                      ),
                    ],
                  ),
                ),
              ),
              if (sites.length > 1)
                DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    value: sites.any((s) => s.id == selectedSiteId)
                        ? selectedSiteId
                        : null,
                    hint: Text(
                      l10n.selectSiteForWorker,
                      style: AppTypography.labelSm,
                    ),
                    borderRadius: AppRadius.mdAll,
                    items: sites
                        .map(
                          (s) => DropdownMenuItem<int>(
                            value: s.id,
                            child: Text(
                              s.clientName,
                              style: AppTypography.labelMd,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) onSiteChanged(v);
                    },
                  ),
                ),
              IconButton(
                onPressed: () => context.push('/workers/${worker.id}'),
                icon: const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.gutterMd),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.gutterMd,
              vertical: AppSpacing.gutterSm,
            ),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: AppRadius.mdAll,
            ),
            child: Row(
              children: [
                Text(
                  hasValue
                      ? l10n.dayValueTotal(dayStr)
                      : l10n.dayValueTapHint,
                  style: hasValue
                      ? AppTypography.headlineMd.copyWith(
                          color: isAbsentSelected
                              ? AppColors.error
                              : AppColors.primary,
                        )
                      : AppTypography.bodyMd.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                ),
                const SizedBox(width: AppSpacing.gutterSm),
                if (hasValue)
                  Expanded(
                    child: Text(
                      '${formatIndianRupees(worker.dailyWagePaise)} x $dayStr = ${formatIndianRupees(earnedPaise)}',
                      textAlign: TextAlign.end,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.labelLg.copyWith(
                        color: isAbsentSelected
                            ? AppColors.error
                            : AppColors.success,
                      ),
                    ),
                  )
                else
                  const Spacer(),
                const SizedBox(width: AppSpacing.gutterSm),
                Material(
                  color: canDecrement
                      ? AppColors.surfaceContainerHigh
                      : AppColors.surfaceContainer,
                  borderRadius: AppRadius.smAll,
                  child: InkWell(
                    onTap: canDecrement ? onDecrement : null,
                    borderRadius: AppRadius.smAll,
                    child: Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      child: Text(
                        '-',
                        style: AppTypography.titleLg.copyWith(
                          color: canDecrement
                              ? AppColors.primary
                              : AppColors.outlineVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.gutterSm),
          Row(
            children: [
              Expanded(
                child: _AttendanceStatusBtn(
                  label: l10n.fullDayAddButton,
                  selected: isFullSelected,
                  activeBg: AppColors.success,
                  activeFg: AppColors.onSuccess,
                  onTap: onAddFullDay,
                ),
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              Expanded(
                child: _AttendanceStatusBtn(
                  label: l10n.halfDayAddButton,
                  selected: isHalfSelected,
                  activeBg: AppColors.warning,
                  activeFg: AppColors.onWarning,
                  onTap: onAddHalfDay,
                ),
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              Expanded(
                child: _AttendanceStatusBtn(
                  label: l10n.statusAbsent,
                  selected: isAbsentSelected,
                  activeBg: AppColors.error,
                  activeFg: AppColors.onError,
                  onTap: onMarkAbsent,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AttendanceStatusBtn extends StatelessWidget {
  const _AttendanceStatusBtn({
    required this.label,
    required this.selected,
    required this.activeBg,
    required this.activeFg,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color activeBg;
  final Color activeFg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? activeBg : AppColors.surfaceContainer,
      borderRadius: AppRadius.mdAll,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.mdAll,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.labelMd.copyWith(
              color: selected ? activeFg : AppColors.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
