import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../domain/worker_models.dart';

final workerPaymentsRepositoryProvider = Provider<WorkerPaymentsRepository>((
  ref,
) {
  return WorkerPaymentsRepository(ref.watch(dioProvider));
});

class WorkerPaymentsRepository {
  WorkerPaymentsRepository(this._dio);

  final Dio _dio;

  Future<WorkerPaymentItemModel> createPayment({
    required int workerId,
    int? siteId,
    required int amountPaise,
    required String date,
    required String type,
    required String mode,
    String? note,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/worker-payments',
        data: {
          'workerId': workerId,
          'siteId': siteId,
          'amountPaise': amountPaise,
          'date': date,
          'type': type,
          'mode': mode,
          'note': (note == null || note.trim().isEmpty) ? null : note.trim(),
        },
      );
      return WorkerPaymentItemModel.fromJson(
        res.data!['payment'] as Map<String, dynamic>,
      );
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<WorkerPaymentItemModel> updatePayment({
    required int paymentId,
    required int workerId,
    int? siteId,
    required int amountPaise,
    required String date,
    required String type,
    required String mode,
    String? note,
  }) async {
    try {
      final res = await _dio.put<Map<String, dynamic>>(
        '/worker-payments/$paymentId',
        data: {
          'workerId': workerId,
          'siteId': siteId,
          'amountPaise': amountPaise,
          'date': date,
          'type': type,
          'mode': mode,
          'note': (note == null || note.trim().isEmpty) ? null : note.trim(),
        },
      );
      return WorkerPaymentItemModel.fromJson(
        res.data!['payment'] as Map<String, dynamic>,
      );
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<void> deletePayment(int paymentId) async {
    try {
      await _dio.delete<Map<String, dynamic>>('/worker-payments/$paymentId');
    } catch (e) {
      throw mapDioError(e);
    }
  }
}
