class AttendanceRecordModel {
  const AttendanceRecordModel({
    required this.id,
    required this.workerId,
    required this.siteId,
    required this.date,
    required this.status,
  });

  final int id;
  final int workerId;
  final int siteId;
  final String date;
  final String status; // PRESENT | HALF_DAY | ABSENT

  factory AttendanceRecordModel.fromJson(Map<String, dynamic> json) {
    return AttendanceRecordModel(
      id: (json['id'] as num).toInt(),
      workerId: (json['workerId'] as num).toInt(),
      siteId: (json['siteId'] as num).toInt(),
      date: json['date'] as String,
      status: json['status'] as String,
    );
  }
}

class BulkAttendanceEntry {
  const BulkAttendanceEntry({
    required this.workerId,
    required this.siteId,
    required this.status,
  });

  final int workerId;
  final int siteId;
  final String status;

  Map<String, dynamic> toJson() => {
    'workerId': workerId,
    'siteId': siteId,
    'status': status,
  };
}
