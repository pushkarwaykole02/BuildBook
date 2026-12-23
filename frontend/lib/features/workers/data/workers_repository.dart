import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../domain/worker_models.dart';

final workersRepositoryProvider = Provider<WorkersRepository>((ref) {
  return WorkersRepository(ref.watch(dioProvider));
});

class WorkersRepository {
  WorkersRepository(this._dio);

  final Dio _dio;

  Future<List<WorkerModel>> fetchWorkers({
    bool? isActive,
    String? role,
    String? search,
  }) async {
    try {
      final query = <String, dynamic>{};
      if (isActive != null) query['isActive'] = isActive;
      if (role != null && role.trim().isNotEmpty) query['role'] = role.trim();
      if (search != null && search.trim().isNotEmpty) {
        query['search'] = search.trim();
      }
      final res = await _dio.get<Map<String, dynamic>>(
        '/workers',
        queryParameters: query.isEmpty ? null : query,
      );
      final list = res.data!['workers'] as List<dynamic>;
      return list
          .map((e) => WorkerModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<WorkerDetailModel> fetchWorkerDetail(int workerId) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/workers/$workerId');
      return WorkerDetailModel.fromJson(
        res.data!['worker'] as Map<String, dynamic>,
      );
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<WorkerModel> createWorker({
    required String name,
    required String phone,
    required String role,
    required int dailyWagePaise,
    required bool isActive,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/workers',
        data: {
          'name': name.trim(),
          'phone': phone.trim(),
          'role': role.trim(),
          'dailyWagePaise': dailyWagePaise,
          'isActive': isActive,
        },
      );
      return WorkerModel.fromJson(res.data!['worker'] as Map<String, dynamic>);
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<WorkerModel> updateWorker({
    required int workerId,
    required String name,
    required String phone,
    required String role,
    required int dailyWagePaise,
    required bool isActive,
  }) async {
    try {
      final res = await _dio.put<Map<String, dynamic>>(
        '/workers/$workerId',
        data: {
          'name': name.trim(),
          'phone': phone.trim(),
          'role': role.trim(),
          'dailyWagePaise': dailyWagePaise,
          'isActive': isActive,
        },
      );
      return WorkerModel.fromJson(res.data!['worker'] as Map<String, dynamic>);
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<void> deleteWorker(int workerId) async {
    try {
      await _dio.delete<Map<String, dynamic>>('/workers/$workerId');
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<WorkerStatementModel> fetchWorkerStatement({
    required int workerId,
    required String month,
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/workers/$workerId/statement',
        queryParameters: {'month': month},
      );
      return WorkerStatementModel.fromJson(res.data!);
    } catch (e) {
      throw mapDioError(e);
    }
  }
}
