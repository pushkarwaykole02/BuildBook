import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../domain/attendance_models.dart';

final attendanceRepositoryProvider = Provider<AttendanceRepository>((ref) {
  return AttendanceRepository(ref.watch(dioProvider));
});

class AttendanceRepository {
  AttendanceRepository(this._dio);

  final Dio _dio;

  Future<List<AttendanceRecordModel>> fetchAttendance({
    String? date,
    int? siteId,
  }) async {
    try {
      final query = <String, dynamic>{};
      if (date != null && date.isNotEmpty) query['date'] = date;
      if (siteId != null) query['siteId'] = siteId;
      final res = await _dio.get<Map<String, dynamic>>(
        '/attendance',
        queryParameters: query.isEmpty ? null : query,
      );
      final list = res.data!['records'] as List<dynamic>;
      return list
          .map((e) => AttendanceRecordModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<int> bulkMarkAttendance({
    required String date,
    required List<BulkAttendanceEntry> entries,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/attendance/bulk',
        data: {
          'date': date,
          'entries': entries.map((e) => e.toJson()).toList(),
        },
      );
      return (res.data!['count'] as num).toInt();
    } catch (e) {
      throw mapDioError(e);
    }
  }
}
