import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../domain/profit_report_model.dart';

final reportsRepositoryProvider = Provider<ReportsRepository>((ref) {
  return ReportsRepository(ref.watch(dioProvider));
});

class ReportsRepository {
  ReportsRepository(this._dio);

  final Dio _dio;

  Future<ProfitReportModel> fetchProfitReport({
    String? from,
    String? to,
  }) async {
    try {
      final query = <String, dynamic>{};
      if (from != null && from.isNotEmpty) query['from'] = from;
      if (to != null && to.isNotEmpty) query['to'] = to;
      final res = await _dio.get<Map<String, dynamic>>(
        '/reports/profit',
        queryParameters: query.isEmpty ? null : query,
      );
      return ProfitReportModel.fromJson(res.data!);
    } catch (e) {
      throw mapDioError(e);
    }
  }
}
