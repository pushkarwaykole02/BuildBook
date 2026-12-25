class AttendanceRecordModel {
  const AttendanceRecordModel({
    required this.id,
    required this.workerId,
    required this.siteId,
    required this.date,
    required this.dayValue,
  });

  final int id;
  final int workerId;
  final int siteId;
  final String date;
  final double dayValue; // 0 to 3 in 0.5 steps

  factory AttendanceRecordModel.fromJson(Map<String, dynamic> json) {
    return AttendanceRecordModel(
      id: (json['id'] as num).toInt(),
      workerId: (json['workerId'] as num).toInt(),
      siteId: (json['siteId'] as num).toInt(),
      date: json['date'] as String,
      dayValue: (json['dayValue'] as num).toDouble(),
    );
  }
}

class BulkAttendanceEntry {
  const BulkAttendanceEntry({
    required this.workerId,
    required this.siteId,
    required this.dayValue,
  });

  final int workerId;
  final int siteId;
  final double dayValue;

  Map<String, dynamic> toJson() => {
    'workerId': workerId,
    'siteId': siteId,
    'dayValue': dayValue,
  };
}
