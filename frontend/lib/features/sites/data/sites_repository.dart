import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../domain/site_models.dart';

final sitesRepositoryProvider = Provider<SitesRepository>((ref) {
  return SitesRepository(ref.watch(dioProvider));
});

class SitesRepository {
  SitesRepository(this._dio);

  final Dio _dio;

  Future<List<SiteModel>> fetchSites({String? status, String? search}) async {
    try {
      final query = <String, dynamic>{};
      if (status != null && status.isNotEmpty) query['status'] = status;
      if (search != null && search.trim().isNotEmpty) {
        query['search'] = search.trim();
      }
      final res = await _dio.get<Map<String, dynamic>>(
        '/sites',
        queryParameters: query.isEmpty ? null : query,
      );
      final list = res.data!['sites'] as List<dynamic>;
      return list
          .map((e) => SiteModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<SiteSummaryModel> fetchSiteSummary(int siteId) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/sites/$siteId/summary',
      );
      return SiteSummaryModel.fromJson(res.data!);
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<SiteModel> createSite({
    required String clientName,
    required String clientPhone,
    required String address,
    required int contractAmountPaise,
    required String startDate,
    String? endDate,
    required String status,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/sites',
        data: {
          'clientName': clientName.trim(),
          'clientPhone': clientPhone.trim(),
          'address': address.trim(),
          'contractAmountPaise': contractAmountPaise,
          'startDate': startDate,
          'endDate': endDate,
          'status': status,
        },
      );
      return SiteModel.fromJson(res.data!['site'] as Map<String, dynamic>);
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<SiteModel> updateSite({
    required int siteId,
    required String clientName,
    required String clientPhone,
    required String address,
    required int contractAmountPaise,
    required String startDate,
    String? endDate,
    required String status,
  }) async {
    try {
      final res = await _dio.put<Map<String, dynamic>>(
        '/sites/$siteId',
        data: {
          'clientName': clientName.trim(),
          'clientPhone': clientPhone.trim(),
          'address': address.trim(),
          'contractAmountPaise': contractAmountPaise,
          'startDate': startDate,
          'endDate': endDate,
          'status': status,
        },
      );
      return SiteModel.fromJson(res.data!['site'] as Map<String, dynamic>);
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<void> deleteSite(int siteId) async {
    try {
      await _dio.delete<Map<String, dynamic>>('/sites/$siteId');
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<ClientPaymentModel> createClientPayment({
    required int siteId,
    required int amountPaise,
    required String date,
    required String mode,
    String? note,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/client-payments',
        data: {
          'siteId': siteId,
          'amountPaise': amountPaise,
          'date': date,
          'mode': mode,
          'note': (note == null || note.trim().isEmpty) ? null : note.trim(),
        },
      );
      return ClientPaymentModel.fromJson(
        res.data!['payment'] as Map<String, dynamic>,
      );
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<ClientPaymentModel> updateClientPayment({
    required int paymentId,
    required int siteId,
    required int amountPaise,
    required String date,
    required String mode,
    String? note,
  }) async {
    try {
      final res = await _dio.put<Map<String, dynamic>>(
        '/client-payments/$paymentId',
        data: {
          'siteId': siteId,
          'amountPaise': amountPaise,
          'date': date,
          'mode': mode,
          'note': (note == null || note.trim().isEmpty) ? null : note.trim(),
        },
      );
      return ClientPaymentModel.fromJson(
        res.data!['payment'] as Map<String, dynamic>,
      );
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<void> deleteClientPayment(int paymentId) async {
    try {
      await _dio.delete<Map<String, dynamic>>('/client-payments/$paymentId');
    } catch (e) {
      throw mapDioError(e);
    }
  }
}
