import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../domain/dashboard_model.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return DashboardRepository(ref.watch(dioProvider));
});

class DashboardRepository {
  DashboardRepository(this._dio);

  final Dio _dio;

  Future<DashboardModel> fetchDashboard() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/dashboard');
      return DashboardModel.fromJson(res.data!);
    } catch (e) {
      throw mapDioError(e);
    }
  }
}
