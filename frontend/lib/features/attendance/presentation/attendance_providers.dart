import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utils/date_formatter.dart';
import '../../sites/data/sites_repository.dart';
import '../../sites/domain/site_models.dart';
import '../../workers/data/workers_repository.dart';
import '../../workers/domain/worker_models.dart';
import '../data/attendance_repository.dart';
import '../domain/attendance_models.dart';

final attendanceDateProvider = StateProvider<String>(
  (ref) => DateFormatter.toIsoDate(DateTime.now()),
);

class AttendanceDaySnapshot {
  const AttendanceDaySnapshot({
    required this.date,
    required this.sites,
    required this.workers,
    required this.recordsForDate,
    required this.lastKnownSiteByWorker,
  });

  final String date;
  final List<SiteModel> sites;
  final List<WorkerModel> workers;
  final List<AttendanceRecordModel> recordsForDate;
  final Map<int, int> lastKnownSiteByWorker;
}

final attendanceSnapshotProvider =
    FutureProvider.autoDispose<AttendanceDaySnapshot>((ref) async {
      final date = ref.watch(attendanceDateProvider);
      final sitesRepo = ref.watch(sitesRepositoryProvider);
      final workersRepo = ref.watch(workersRepositoryProvider);
      final attRepo = ref.watch(attendanceRepositoryProvider);

      final results = await Future.wait([
        sitesRepo.fetchSites(status: 'ONGOING'),
        workersRepo.fetchWorkers(isActive: true),
        attRepo.fetchAttendance(date: date),
        attRepo.fetchAttendance(),
      ]);

      final sites = results[0] as List<SiteModel>;
      final workers = results[1] as List<WorkerModel>;
      final recordsForDate = results[2] as List<AttendanceRecordModel>;
      final allRecent = results[3] as List<AttendanceRecordModel>;

      final ongoingSiteIds = sites.map((s) => s.id).toSet();
      final lastKnown = <int, int>{};
      for (final r in allRecent) {
        if (!lastKnown.containsKey(r.workerId) &&
            ongoingSiteIds.contains(r.siteId)) {
          lastKnown[r.workerId] = r.siteId;
        }
      }

      return AttendanceDaySnapshot(
        date: date,
        sites: sites,
        workers: workers,
        recordsForDate: recordsForDate,
        lastKnownSiteByWorker: lastKnown,
      );
    });
