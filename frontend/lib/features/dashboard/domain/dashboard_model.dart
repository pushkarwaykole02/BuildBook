class DashboardModel {
  const DashboardModel({
    required this.todayDate,
    required this.month,
    required this.workersWorkingToday,
    required this.presentToday,
    required this.halfDayToday,
    required this.totalPendingFromClientsPaise,
    required this.totalOwedToWorkersPaise,
    required this.totalAdvanceGivenToWorkersPaise,
    required this.thisMonthReceivedPaise,
    required this.thisMonthWagesPaise,
    required this.thisMonthExpensesPaise,
    required this.thisMonthProfitPaise,
    required this.ongoingSitesCount,
    required this.totalSitesCount,
    required this.activeWorkersCount,
    required this.totalWorkersCount,
  });

  final String todayDate;
  final String month;
  final int workersWorkingToday;
  final int presentToday;
  final int halfDayToday;
  final int totalPendingFromClientsPaise;
  final int totalOwedToWorkersPaise;
  final int totalAdvanceGivenToWorkersPaise;
  final int thisMonthReceivedPaise;
  final int thisMonthWagesPaise;
  final int thisMonthExpensesPaise;
  final int thisMonthProfitPaise;
  final int ongoingSitesCount;
  final int totalSitesCount;
  final int activeWorkersCount;
  final int totalWorkersCount;

  factory DashboardModel.fromJson(Map<String, dynamic> json) {
    return DashboardModel(
      todayDate: json['todayDate'] as String? ?? '',
      month: json['month'] as String? ?? '',
      workersWorkingToday: (json['workersWorkingToday'] as num?)?.toInt() ?? 0,
      presentToday: (json['presentToday'] as num?)?.toInt() ?? 0,
      halfDayToday: (json['halfDayToday'] as num?)?.toInt() ?? 0,
      totalPendingFromClientsPaise:
          (json['totalPendingFromClientsPaise'] as num?)?.toInt() ?? 0,
      totalOwedToWorkersPaise:
          (json['totalOwedToWorkersPaise'] as num?)?.toInt() ?? 0,
      totalAdvanceGivenToWorkersPaise:
          (json['totalAdvanceGivenToWorkersPaise'] as num?)?.toInt() ?? 0,
      thisMonthReceivedPaise:
          (json['thisMonthReceivedPaise'] as num?)?.toInt() ?? 0,
      thisMonthWagesPaise: (json['thisMonthWagesPaise'] as num?)?.toInt() ?? 0,
      thisMonthExpensesPaise:
          (json['thisMonthExpensesPaise'] as num?)?.toInt() ?? 0,
      thisMonthProfitPaise:
          (json['thisMonthProfitPaise'] as num?)?.toInt() ?? 0,
      ongoingSitesCount: (json['ongoingSitesCount'] as num?)?.toInt() ?? 0,
      totalSitesCount: (json['totalSitesCount'] as num?)?.toInt() ?? 0,
      activeWorkersCount: (json['activeWorkersCount'] as num?)?.toInt() ?? 0,
      totalWorkersCount: (json['totalWorkersCount'] as num?)?.toInt() ?? 0,
    );
  }
}
