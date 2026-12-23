import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../data/reports_repository.dart';
import '../domain/profit_report_model.dart';

/// `null` means All Time; otherwise `YYYY-MM` for month filtering.
final reportMonthFilterProvider = StateProvider<String?>((ref) => null);

final profitReportProvider = FutureProvider.autoDispose<ProfitReportModel>((
  ref,
) {
  final month = ref.watch(reportMonthFilterProvider);
  String? from;
  String? to;

  if (month != null && month.isNotEmpty) {
    final parts = month.split('-').map(int.parse).toList();
    final start = DateTime(parts[0], parts[1], 1);
    final end = DateTime(parts[0], parts[1] + 1, 0);
    from = DateFormat('yyyy-MM-dd').format(start);
    to = DateFormat('yyyy-MM-dd').format(end);
  }

  return ref
      .watch(reportsRepositoryProvider)
      .fetchProfitReport(from: from, to: to);
});
