class WorkerModel {
  const WorkerModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.role,
    required this.dailyWagePaise,
    required this.isActive,
    this.presentDays = 0,
    this.halfDays = 0,
    this.absentDays = 0,
    this.totalDaysWorked = 0,
    this.totalEarnedPaise = 0,
    this.totalPaidPaise = 0,
    this.remainingPaise = 0,
    this.isAdvanceGiven = false,
    this.salaryToPayPaise = 0,
    this.advanceGivenPaise = 0,
  });

  final int id;
  final String name;
  final String phone;
  final String role;
  final int dailyWagePaise;
  final bool isActive;
  final int presentDays;
  final int halfDays;
  final int absentDays;
  final double totalDaysWorked;
  final int totalEarnedPaise;
  final int totalPaidPaise;
  final int remainingPaise;
  final bool isAdvanceGiven;
  final int salaryToPayPaise;
  final int advanceGivenPaise;

  factory WorkerModel.fromJson(Map<String, dynamic> json) {
    return WorkerModel(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      phone: json['phone'] as String,
      role: json['role'] as String,
      dailyWagePaise: (json['dailyWagePaise'] as num).toInt(),
      isActive: json['isActive'] as bool? ?? true,
      presentDays: (json['presentDays'] as num?)?.toInt() ?? 0,
      halfDays: (json['halfDays'] as num?)?.toInt() ?? 0,
      absentDays: (json['absentDays'] as num?)?.toInt() ?? 0,
      totalDaysWorked: (json['totalDaysWorked'] as num?)?.toDouble() ?? 0,
      totalEarnedPaise: (json['totalEarnedPaise'] as num?)?.toInt() ?? 0,
      totalPaidPaise: (json['totalPaidPaise'] as num?)?.toInt() ?? 0,
      remainingPaise: (json['remainingPaise'] as num?)?.toInt() ?? 0,
      isAdvanceGiven: json['isAdvanceGiven'] as bool? ?? false,
      salaryToPayPaise: (json['salaryToPayPaise'] as num?)?.toInt() ?? 0,
      advanceGivenPaise: (json['advanceGivenPaise'] as num?)?.toInt() ?? 0,
    );
  }
}

class WorkerPaymentItemModel {
  const WorkerPaymentItemModel({
    required this.id,
    required this.workerId,
    this.siteId,
    this.siteName,
    required this.amountPaise,
    required this.date,
    required this.type,
    required this.mode,
    this.note,
  });

  final int id;
  final int workerId;
  final int? siteId;
  final String? siteName;
  final int amountPaise;
  final String date;
  final String type; // ADVANCE | SALARY | BONUS
  final String mode; // CASH | UPI
  final String? note;

  factory WorkerPaymentItemModel.fromJson(Map<String, dynamic> json) {
    return WorkerPaymentItemModel(
      id: (json['id'] as num).toInt(),
      workerId: (json['workerId'] as num).toInt(),
      siteId: (json['siteId'] as num?)?.toInt(),
      siteName: json['siteName'] as String?,
      amountPaise: (json['amountPaise'] as num).toInt(),
      date: json['date'] as String,
      type: json['type'] as String,
      mode: json['mode'] as String,
      note: json['note'] as String?,
    );
  }
}

class WorkerAttendanceItemModel {
  const WorkerAttendanceItemModel({
    required this.id,
    required this.workerId,
    required this.siteId,
    this.siteName,
    required this.date,
    required this.dayValue,
  });

  final int id;
  final int workerId;
  final int siteId;
  final String? siteName;
  final String date;
  final double dayValue; // 0 to 3 in 0.5 steps

  factory WorkerAttendanceItemModel.fromJson(Map<String, dynamic> json) {
    return WorkerAttendanceItemModel(
      id: (json['id'] as num).toInt(),
      workerId: (json['workerId'] as num).toInt(),
      siteId: (json['siteId'] as num).toInt(),
      siteName: json['siteName'] as String?,
      date: json['date'] as String,
      dayValue: (json['dayValue'] as num).toDouble(),
    );
  }
}

class WorkerDetailModel {
  const WorkerDetailModel({
    required this.worker,
    required this.payments,
    required this.recentAttendance,
  });

  final WorkerModel worker;
  final List<WorkerPaymentItemModel> payments;
  final List<WorkerAttendanceItemModel> recentAttendance;

  factory WorkerDetailModel.fromJson(Map<String, dynamic> json) {
    return WorkerDetailModel(
      worker: WorkerModel.fromJson(json),
      payments: (json['payments'] as List<dynamic>? ?? const [])
          .map(
            (e) => WorkerPaymentItemModel.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      recentAttendance: (json['recentAttendance'] as List<dynamic>? ?? const [])
          .map(
            (e) =>
                WorkerAttendanceItemModel.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}

class WorkerStatementModel {
  const WorkerStatementModel({
    required this.worker,
    required this.month,
    required this.presentDays,
    required this.halfDays,
    required this.absentDays,
    required this.totalDaysWorked,
    required this.absentDates,
    required this.openingBalancePaise,
    required this.carryForwardAdvancePaise,
    required this.previousUnpaidPaise,
    required this.earnedPaise,
    required this.totalAdvancesPaise,
    required this.totalSalaryPaise,
    required this.totalBonusPaise,
    required this.totalPaidPaise,
    required this.advances,
    required this.payments,
    required this.remainingPaise,
    required this.isAdvanceGiven,
    required this.salaryToPayPaise,
    required this.advanceGivenPaise,
  });

  final WorkerModel worker;
  final String month;
  final int presentDays;
  final int halfDays;
  final int absentDays;
  final double totalDaysWorked;
  final List<String> absentDates;
  final int openingBalancePaise;
  final int carryForwardAdvancePaise;
  final int previousUnpaidPaise;
  final int earnedPaise;
  final int totalAdvancesPaise;
  final int totalSalaryPaise;
  final int totalBonusPaise;
  final int totalPaidPaise;
  final List<WorkerPaymentItemModel> advances;
  final List<WorkerPaymentItemModel> payments;
  final int remainingPaise;
  final bool isAdvanceGiven;
  final int salaryToPayPaise;
  final int advanceGivenPaise;

  factory WorkerStatementModel.fromJson(Map<String, dynamic> json) {
    return WorkerStatementModel(
      worker: WorkerModel.fromJson(json['worker'] as Map<String, dynamic>),
      month: json['month'] as String,
      presentDays: (json['presentDays'] as num).toInt(),
      halfDays: (json['halfDays'] as num).toInt(),
      absentDays: (json['absentDays'] as num).toInt(),
      totalDaysWorked: (json['totalDaysWorked'] as num).toDouble(),
      absentDates: (json['absentDates'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      openingBalancePaise: (json['openingBalancePaise'] as num).toInt(),
      carryForwardAdvancePaise: (json['carryForwardAdvancePaise'] as num)
          .toInt(),
      previousUnpaidPaise: (json['previousUnpaidPaise'] as num).toInt(),
      earnedPaise: (json['earnedPaise'] as num).toInt(),
      totalAdvancesPaise: (json['totalAdvancesPaise'] as num).toInt(),
      totalSalaryPaise: (json['totalSalaryPaise'] as num).toInt(),
      totalBonusPaise: (json['totalBonusPaise'] as num).toInt(),
      totalPaidPaise: (json['totalPaidPaise'] as num).toInt(),
      advances: (json['advances'] as List<dynamic>)
          .map(
            (e) => WorkerPaymentItemModel.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      payments: (json['payments'] as List<dynamic>)
          .map(
            (e) => WorkerPaymentItemModel.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      remainingPaise: (json['remainingPaise'] as num).toInt(),
      isAdvanceGiven: json['isAdvanceGiven'] as bool,
      salaryToPayPaise: (json['salaryToPayPaise'] as num).toInt(),
      advanceGivenPaise: (json['advanceGivenPaise'] as num).toInt(),
    );
  }
}
