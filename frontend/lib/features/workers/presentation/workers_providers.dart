import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/workers_repository.dart';
import '../domain/worker_models.dart';

final workersActiveFilterProvider = StateProvider<bool?>((ref) => null);
final workersSearchQueryProvider = StateProvider<String>((ref) => '');

final workersListProvider = FutureProvider.autoDispose<List<WorkerModel>>((
  ref,
) {
  final isActive = ref.watch(workersActiveFilterProvider);
  final search = ref.watch(workersSearchQueryProvider);
  return ref
      .watch(workersRepositoryProvider)
      .fetchWorkers(isActive: isActive, search: search);
});

final workerDetailProvider = FutureProvider.autoDispose
    .family<WorkerDetailModel, int>((ref, workerId) {
      return ref.watch(workersRepositoryProvider).fetchWorkerDetail(workerId);
    });

final workerStatementProvider = FutureProvider.autoDispose
    .family<WorkerStatementModel, ({int workerId, String month})>((ref, args) {
      return ref
          .watch(workersRepositoryProvider)
          .fetchWorkerStatement(workerId: args.workerId, month: args.month);
    });
