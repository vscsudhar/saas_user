import 'package:saas_user/app/app.locator.dart';
import 'package:saas_user/services/api_client.dart';

class DashboardSalesStats {
  final double today;
  final double yesterday;
  final double monthly;
  final double yearly;

  DashboardSalesStats({
    required this.today,
    required this.yesterday,
    required this.monthly,
    required this.yearly,
  });
}

class TopItem {
  final String name;
  final String sku;
  final int qty;
  final double revenue;

  TopItem(
      {required this.name,
      required this.sku,
      required this.qty,
      required this.revenue});
}

class TopCustomerItem {
  final String name;
  final int count;
  final double spent;

  TopCustomerItem(
      {required this.name, required this.count, required this.spent});
}

class GraphPoint {
  final String day;
  final double amount;

  GraphPoint({required this.day, required this.amount});
}

class CategoryGraphPoint {
  final String category;
  final double value;

  CategoryGraphPoint({required this.category, required this.value});
}

class DashboardStatsModel {
  final DashboardSalesStats sales;
  final double revenue;
  final double profit;
  final double expenses;
  final int productsCount;
  final int categoriesCount;
  final int customersCount;
  final int lowStockCount;
  final int damageStockCount;
  final int overStockCount;
  final double stockValue;
  final List<TopItem> topProducts;
  final List<TopCustomerItem> topCustomers;
  final List<GraphPoint> salesLine;
  final List<CategoryGraphPoint> categoryBar;

  DashboardStatsModel({
    required this.sales,
    required this.revenue,
    required this.profit,
    required this.expenses,
    required this.productsCount,
    required this.categoriesCount,
    required this.customersCount,
    required this.lowStockCount,
    required this.damageStockCount,
    required this.overStockCount,
    required this.stockValue,
    required this.topProducts,
    required this.topCustomers,
    required this.salesLine,
    required this.categoryBar,
  });

  factory DashboardStatsModel.fromJson(Map<String, dynamic> json) {
    final sJson = json['sales'] ?? {};
    final counts = json['counts'] ?? {};
    final inv = json['inventory'] ?? {};

    final List topProdsRaw = json['topProducts'] ?? [];
    final List topCustsRaw = json['topCustomers'] ?? [];
    final List graphsLineRaw = (json['graphs'] ?? {})['salesLine'] ?? [];
    final List graphsBarRaw = (json['graphs'] ?? {})['categoryBar'] ?? [];

    return DashboardStatsModel(
      sales: DashboardSalesStats(
        today: (sJson['today'] ?? 0).toDouble(),
        yesterday: (sJson['yesterday'] ?? 0).toDouble(),
        monthly: (sJson['monthly'] ?? 0).toDouble(),
        yearly: (sJson['yearly'] ?? 0).toDouble(),
      ),
      revenue: (json['revenue'] ?? 0).toDouble(),
      profit: (json['profit'] ?? 0).toDouble(),
      expenses: (json['expenses'] ?? 0).toDouble(),
      productsCount: (counts['products'] ?? 0).toInt(),
      categoriesCount: (counts['categories'] ?? 0).toInt(),
      customersCount: (counts['customers'] ?? 0).toInt(),
      lowStockCount: (inv['lowStock'] ?? 0).toInt(),
      damageStockCount: (inv['damageStock'] ?? 0).toInt(),
      overStockCount: (inv['overStock'] ?? 0).toInt(),
      stockValue: (inv['stockValue'] ?? 0).toDouble(),
      topProducts: topProdsRaw
          .map((e) => TopItem(
                name: e['name'] ?? '',
                sku: e['sku'] ?? '',
                qty: (e['qty'] ?? 0).toInt(),
                revenue: (e['revenue'] ?? 0).toDouble(),
              ))
          .toList(),
      topCustomers: topCustsRaw
          .map((e) => TopCustomerItem(
                name: e['name'] ?? '',
                count: (e['count'] ?? 0).toInt(),
                spent: (e['spent'] ?? 0).toDouble(),
              ))
          .toList(),
      salesLine: graphsLineRaw
          .map((e) => GraphPoint(
                day: e['day'] ?? '',
                amount: (e['amount'] ?? 0).toDouble(),
              ))
          .toList(),
      categoryBar: graphsBarRaw
          .map((e) => CategoryGraphPoint(
                category: e['category'] ?? '',
                value: (e['value'] ?? 0).toDouble(),
              ))
          .toList(),
    );
  }
}

class DashboardRepository {
  final _apiClient = locator<ApiClient>();

  Future<DashboardStatsModel> getStats() async {
    final response = await _apiClient.get('/customer/dashboard/stats');
    if (response['success'] == true) {
      return DashboardStatsModel.fromJson(response['data']);
    } else {
      throw Exception(
          response['message'] ?? 'Failed to load dashboard metrics');
    }
  }
}
