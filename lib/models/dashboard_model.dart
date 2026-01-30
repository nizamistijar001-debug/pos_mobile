class DashboardModel {
  final int totalProducts;
  final int totalTransactions;
  final double totalRevenue;

  DashboardModel({
    required this.totalProducts,
    required this.totalTransactions,
    required this.totalRevenue,
  });

  factory DashboardModel.fromJson(Map<String, dynamic> json) {
    return DashboardModel(
      totalProducts: json['totalProducts'] ?? 0,
      totalTransactions: json['totalTransactions'] ?? 0,
      totalRevenue: (json['totalRevenue'] ?? 0).toDouble(),
    );
  }
}

class WeeklySales {
  final String day;
  final double revenue;

  WeeklySales({required this.day, required this.revenue});

  factory WeeklySales.fromJson(Map<String, dynamic> json) {
    return WeeklySales(
      day: json['day'] ?? '',
      revenue: (json['revenue'] ?? 0).toDouble(),
    );
  }
}
