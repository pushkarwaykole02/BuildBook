class SiteModel {
  const SiteModel({
    required this.id,
    required this.clientName,
    required this.clientPhone,
    required this.address,
    required this.contractAmountPaise,
    required this.startDate,
    this.endDate,
    required this.status,
    this.receivedPaise = 0,
    this.balancePaise = 0,
    this.totalExpensesPaise = 0,
    this.totalWagesPaise = 0,
    this.actualProfitPaise = 0,
    this.expectedProfitPaise = 0,
    this.workersAssignedCount = 0,
  });

  final int id;
  final String clientName;
  final String clientPhone;
  final String address;
  final int contractAmountPaise;
  final String startDate;
  final String? endDate;
  final String status; // ONGOING | COMPLETED
  final int receivedPaise;
  final int balancePaise;
  final int totalExpensesPaise;
  final int totalWagesPaise;
  final int actualProfitPaise;
  final int expectedProfitPaise;
  final int workersAssignedCount;

  bool get isOngoing => status == 'ONGOING';

  factory SiteModel.fromJson(Map<String, dynamic> json) {
    return SiteModel(
      id: (json['id'] as num).toInt(),
      clientName: json['clientName'] as String,
      clientPhone: json['clientPhone'] as String,
      address: json['address'] as String,
      contractAmountPaise: (json['contractAmountPaise'] as num).toInt(),
      startDate: json['startDate'] as String,
      endDate: json['endDate'] as String?,
      status: json['status'] as String,
      receivedPaise: (json['receivedPaise'] as num?)?.toInt() ?? 0,
      balancePaise: (json['balancePaise'] as num?)?.toInt() ?? 0,
      totalExpensesPaise: (json['totalExpensesPaise'] as num?)?.toInt() ?? 0,
      totalWagesPaise: (json['totalWagesPaise'] as num?)?.toInt() ?? 0,
      actualProfitPaise: (json['actualProfitPaise'] as num?)?.toInt() ?? 0,
      expectedProfitPaise: (json['expectedProfitPaise'] as num?)?.toInt() ?? 0,
      workersAssignedCount:
          (json['workersAssignedCount'] as num?)?.toInt() ?? 0,
    );
  }
}

class ClientPaymentModel {
  const ClientPaymentModel({
    required this.id,
    required this.siteId,
    required this.amountPaise,
    required this.date,
    required this.mode,
    this.note,
  });

  final int id;
  final int siteId;
  final int amountPaise;
  final String date;
  final String mode; // CASH | UPI | CHEQUE
  final String? note;

  factory ClientPaymentModel.fromJson(Map<String, dynamic> json) {
    return ClientPaymentModel(
      id: (json['id'] as num).toInt(),
      siteId: (json['siteId'] as num).toInt(),
      amountPaise: (json['amountPaise'] as num).toInt(),
      date: json['date'] as String,
      mode: json['mode'] as String,
      note: json['note'] as String?,
    );
  }
}

class SiteWorkerSummaryModel {
  const SiteWorkerSummaryModel({
    required this.workerId,
    required this.name,
    required this.phone,
    required this.role,
    required this.dailyWagePaise,
    required this.totalDaysWorked,
    required this.wagesEarnedPaise,
    this.lastWorkedDate,
  });

  final int workerId;
  final String name;
  final String phone;
  final String role;
  final int dailyWagePaise;
  final double totalDaysWorked;
  final int wagesEarnedPaise;
  final String? lastWorkedDate;

  factory SiteWorkerSummaryModel.fromJson(Map<String, dynamic> json) {
    return SiteWorkerSummaryModel(
      workerId: (json['workerId'] as num).toInt(),
      name: json['name'] as String,
      phone: json['phone'] as String,
      role: json['role'] as String,
      dailyWagePaise: (json['dailyWagePaise'] as num).toInt(),
      totalDaysWorked: (json['totalDaysWorked'] as num).toDouble(),
      wagesEarnedPaise: (json['wagesEarnedPaise'] as num).toInt(),
      lastWorkedDate: json['lastWorkedDate'] as String?,
    );
  }
}

class SiteExpenseSummaryModel {
  const SiteExpenseSummaryModel({
    required this.id,
    required this.siteId,
    required this.itemName,
    required this.amountPaise,
    required this.date,
    required this.shopName,
    required this.category,
  });

  final int id;
  final int siteId;
  final String itemName;
  final int amountPaise;
  final String date;
  final String shopName;
  final String category;

  factory SiteExpenseSummaryModel.fromJson(Map<String, dynamic> json) {
    return SiteExpenseSummaryModel(
      id: (json['id'] as num).toInt(),
      siteId: (json['siteId'] as num).toInt(),
      itemName: json['itemName'] as String,
      amountPaise: (json['amountPaise'] as num).toInt(),
      date: json['date'] as String,
      shopName: json['shopName'] as String,
      category: json['category'] as String,
    );
  }
}

class SiteSummaryModel {
  const SiteSummaryModel({
    required this.site,
    required this.contractAmountPaise,
    required this.receivedPaise,
    required this.balancePaise,
    required this.totalMaterialExpensesPaise,
    required this.totalWagesPaise,
    required this.actualProfitPaise,
    required this.expectedProfitPaise,
    required this.workersAssignedCount,
    required this.workersAssigned,
    required this.clientPayments,
    required this.expenses,
  });

  final SiteModel site;
  final int contractAmountPaise;
  final int receivedPaise;
  final int balancePaise;
  final int totalMaterialExpensesPaise;
  final int totalWagesPaise;
  final int actualProfitPaise;
  final int expectedProfitPaise;
  final int workersAssignedCount;
  final List<SiteWorkerSummaryModel> workersAssigned;
  final List<ClientPaymentModel> clientPayments;
  final List<SiteExpenseSummaryModel> expenses;

  int get totalOutflowPaise => totalWagesPaise + totalMaterialExpensesPaise;

  factory SiteSummaryModel.fromJson(Map<String, dynamic> json) {
    return SiteSummaryModel(
      site: SiteModel.fromJson(json['site'] as Map<String, dynamic>),
      contractAmountPaise: (json['contractAmountPaise'] as num).toInt(),
      receivedPaise: (json['receivedPaise'] as num).toInt(),
      balancePaise: (json['balancePaise'] as num).toInt(),
      totalMaterialExpensesPaise: (json['totalMaterialExpensesPaise'] as num)
          .toInt(),
      totalWagesPaise: (json['totalWagesPaise'] as num).toInt(),
      actualProfitPaise: (json['actualProfitPaise'] as num).toInt(),
      expectedProfitPaise: (json['expectedProfitPaise'] as num).toInt(),
      workersAssignedCount: (json['workersAssignedCount'] as num).toInt(),
      workersAssigned: (json['workersAssigned'] as List<dynamic>)
          .map(
            (e) => SiteWorkerSummaryModel.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      clientPayments: (json['clientPayments'] as List<dynamic>)
          .map((e) => ClientPaymentModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      expenses: (json['expenses'] as List<dynamic>)
          .map(
            (e) => SiteExpenseSummaryModel.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}
