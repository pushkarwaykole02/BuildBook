class ExpenseModel {
  const ExpenseModel({
    required this.id,
    required this.siteId,
    this.siteName,
    required this.itemName,
    required this.amountPaise,
    required this.date,
    required this.shopName,
    required this.category,
    this.billPhotoUrl,
  });

  final int id;
  final int siteId;
  final String? siteName;
  final String itemName;
  final int amountPaise;
  final String date;
  final String shopName;
  final String category;
  final String? billPhotoUrl;

  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    return ExpenseModel(
      id: (json['id'] as num).toInt(),
      siteId: (json['siteId'] as num).toInt(),
      siteName: json['siteName'] as String?,
      itemName: json['itemName'] as String,
      amountPaise: (json['amountPaise'] as num).toInt(),
      date: json['date'] as String,
      shopName: json['shopName'] as String,
      category: json['category'] as String,
      billPhotoUrl: json['billPhotoUrl'] as String?,
    );
  }
}
