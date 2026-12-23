class SiteProfitBreakdownModel {
  const SiteProfitBreakdownModel({
    required this.siteId,
    required this.clientName,
    required this.address,
    required this.status,
    required this.contractAmountPaise,
    required this.receivedPaise,
    required this.wagesPaise,
    required this.expensesPaise,
    required this.actualProfitPaise,
    required this.expectedProfitPaise,
    required this.balancePaise,
  });

  final int siteId;
  final String clientName;
  final String address;
  final String status;
  final int contractAmountPaise;
  final int receivedPaise;
  final int wagesPaise;
  final int expensesPaise;
  final int actualProfitPaise;
  final int expectedProfitPaise;
  final int balancePaise;

  int get totalSpentPaise => wagesPaise + expensesPaise;

  factory SiteProfitBreakdownModel.fromJson(Map<String, dynamic> json) {
    return SiteProfitBreakdownModel(
      siteId: (json['siteId'] as num).toInt(),
      clientName: json['clientName'] as String,
      address: json['address'] as String,
      status: json['status'] as String,
      contractAmountPaise: (json['contractAmountPaise'] as num).toInt(),
      receivedPaise: (json['receivedPaise'] as num).toInt(),
      wagesPaise: (json['wagesPaise'] as num).toInt(),
      expensesPaise: (json['expensesPaise'] as num).toInt(),
      actualProfitPaise: (json['actualProfitPaise'] as num).toInt(),
      expectedProfitPaise: (json['expectedProfitPaise'] as num).toInt(),
      balancePaise: (json['balancePaise'] as num).toInt(),
    );
  }
}

class ProfitReportModel {
  const ProfitReportModel({
    this.from,
    this.to,
    required this.totalContractPaise,
    required this.totalReceivedPaise,
    required this.totalWagesPaise,
    required this.totalExpensesPaise,
    required this.overallActualProfitPaise,
    required this.overallExpectedProfitPaise,
    required this.sites,
  });

  final String? from;
  final String? to;
  final int totalContractPaise;
  final int totalReceivedPaise;
  final int totalWagesPaise;
  final int totalExpensesPaise;
  final int overallActualProfitPaise;
  final int overallExpectedProfitPaise;
  final List<SiteProfitBreakdownModel> sites;

  int get totalOutflowPaise => totalWagesPaise + totalExpensesPaise;

  double? get marginPercent {
    if (totalReceivedPaise <= 0) return null;
    return (overallActualProfitPaise / totalReceivedPaise) * 100.0;
  }

  factory ProfitReportModel.fromJson(Map<String, dynamic> json) {
    return ProfitReportModel(
      from: json['from'] as String?,
      to: json['to'] as String?,
      totalContractPaise: (json['totalContractPaise'] as num).toInt(),
      totalReceivedPaise: (json['totalReceivedPaise'] as num).toInt(),
      totalWagesPaise: (json['totalWagesPaise'] as num).toInt(),
      totalExpensesPaise: (json['totalExpensesPaise'] as num).toInt(),
      overallActualProfitPaise: (json['overallActualProfitPaise'] as num)
          .toInt(),
      overallExpectedProfitPaise: (json['overallExpectedProfitPaise'] as num)
          .toInt(),
      sites: (json['sites'] as List<dynamic>)
          .map(
            (e) => SiteProfitBreakdownModel.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}
