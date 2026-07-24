import 'package:flutter/material.dart';
import 'package:saas_user/repositories/dashboard_repository.dart';
import 'package:stacked/stacked.dart';
import 'dashboard_overview_viewmodel.dart';

class DashboardOverviewWidget extends StatelessWidget {
  const DashboardOverviewWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ViewModelBuilder<DashboardOverviewViewModel>.reactive(
      viewModelBuilder: () => DashboardOverviewViewModel(),
      onViewModelReady: (viewModel) => viewModel.init(),
      builder: (context, viewModel, child) {
        if (viewModel.isBusy) {
          return const Center(child: CircularProgressIndicator());
        }

        final stats = viewModel.stats;
        if (stats == null) {
          return const Center(
            child: Text(
              'Failed to load dashboard metrics. Ensure backend server is running.',
              style: TextStyle(color: Colors.grey),
            ),
          );
        }

        final isWide = MediaQuery.of(context).size.width > 900;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Greeting Header
              Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: theme.primaryColor.withOpacity(0.15),
                    child: Text(
                      viewModel.userName.substring(0, 1).toUpperCase(),
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: theme.primaryColor),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome back, ${viewModel.userName}!',
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 20),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Role: ${viewModel.userRole.toUpperCase()} | Store: ${viewModel.companyName}',
                        style:
                            const TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // KPI Stats Grid
              LayoutBuilder(
                builder: (context, constraints) {
                  return GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: isWide ? 4 : 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: isWide ? 1.6 : 1.3,
                    children: [
                      _buildKpiCard(
                        title: "Today's Sales",
                        value: '\$${stats.sales.today.toStringAsFixed(2)}',
                        icon: Icons.today_outlined,
                        color: theme.primaryColor,
                      ),
                      _buildKpiCard(
                        title: 'Monthly Revenue',
                        value: '\$${stats.revenue.toStringAsFixed(2)}',
                        icon: Icons.monetization_on_outlined,
                        color: Colors.greenAccent,
                      ),
                      _buildKpiCard(
                        title: 'Monthly Profit',
                        value: '\$${stats.profit.toStringAsFixed(2)}',
                        icon: Icons.trending_up_outlined,
                        color: Colors.tealAccent,
                      ),
                      _buildKpiCard(
                        title: 'Stock Asset Value',
                        value: '\$${stats.stockValue.toStringAsFixed(2)}',
                        icon: Icons.inventory_2_outlined,
                        color: Colors.amberAccent,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),

              // Inventory status alerts row
              Row(
                children: [
                  Expanded(
                    child: _buildAlertBox(
                      title: 'Low Stock Items',
                      value: '${stats.lowStockCount} items',
                      icon: Icons.warning_amber_outlined,
                      color: stats.lowStockCount > 0
                          ? Colors.redAccent
                          : Colors.grey,
                      hasWarning: stats.lowStockCount > 0,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildAlertBox(
                      title: 'Damaged Returns',
                      value: '${stats.damageStockCount} logs',
                      icon: Icons.broken_image_outlined,
                      color: stats.damageStockCount > 0
                          ? Colors.orangeAccent
                          : Colors.grey,
                      hasWarning: false,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildAlertBox(
                      title: 'Over Stock Alerts',
                      value: '${stats.overStockCount} items',
                      icon: Icons.warehouse_outlined,
                      color: Colors.blueAccent,
                      hasWarning: false,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Main charts layouts
              if (isWide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                        flex: 6,
                        child: _buildSalesLineChart(stats.salesLine, theme)),
                    const SizedBox(width: 16),
                    Expanded(
                        flex: 4,
                        child:
                            _buildCategoryValueGraph(stats.categoryBar, theme)),
                  ],
                )
              else ...[
                _buildSalesLineChart(stats.salesLine, theme),
                const SizedBox(height: 16),
                _buildCategoryValueGraph(stats.categoryBar, theme),
              ],
              const SizedBox(height: 24),

              // Lists grid
              if (isWide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                        child: _buildTopProductsList(stats.topProducts, theme)),
                    const SizedBox(width: 16),
                    Expanded(
                        child:
                            _buildTopCustomersList(stats.topCustomers, theme)),
                  ],
                )
              else ...[
                _buildTopProductsList(stats.topProducts, theme),
                const SizedBox(height: 16),
                _buildTopCustomersList(stats.topCustomers, theme),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildKpiCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      color: const Color(0xFF1E2024),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFF2C2F36)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 11,
                      fontWeight: FontWeight.bold),
                ),
                Icon(icon, color: color, size: 20),
              ],
            ),
            Text(
              value,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlertBox({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required bool hasWarning,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color:
            hasWarning ? Colors.red.withOpacity(0.05) : const Color(0xFF1E2024),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: hasWarning
              ? Colors.redAccent.withOpacity(0.3)
              : const Color(0xFF2C2F36),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 10,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 2),
                Text(value,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Premium horizontal bar graphics showing category asset values
  Widget _buildCategoryValueGraph(
      List<CategoryGraphPoint> points, ThemeData theme) {
    double maxVal = 0.0;
    for (var p in points) {
      if (p.value > maxVal) maxVal = p.value;
    }
    if (maxVal == 0) maxVal = 1.0;

    return Card(
      color: const Color(0xFF1E2024),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFF2C2F36)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Stock Value by Category',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: Colors.white),
            ),
            const Divider(color: Color(0xFF2C2F36), height: 20),
            if (points.isEmpty)
              const SizedBox(
                height: 160,
                child: Center(
                    child: Text('No categories data available',
                        style: TextStyle(color: Colors.grey, fontSize: 12))),
              )
            else
              Column(
                children: points.map((p) {
                  final pct = p.value / maxVal;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(p.category,
                                style: const TextStyle(
                                    color: Colors.white70, fontSize: 12)),
                            Text('\$${p.value.toStringAsFixed(2)}',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: pct,
                            backgroundColor: Colors.white.withOpacity(0.05),
                            valueColor: AlwaysStoppedAnimation<Color>(
                                theme.primaryColor.withOpacity(0.8)),
                            minHeight: 6,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }

  // Visual sales history vertical bar charts
  Widget _buildSalesLineChart(List<GraphPoint> points, ThemeData theme) {
    double maxAmt = 0.0;
    for (var p in points) {
      if (p.amount > maxAmt) maxAmt = p.amount;
    }
    if (maxAmt == 0) maxAmt = 1.0;

    return Card(
      color: const Color(0xFF1E2024),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFF2C2F36)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Weekly Sales Performance',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: Colors.white),
            ),
            const Divider(color: Color(0xFF2C2F36), height: 20),
            Container(
              height: 180,
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: points.map((p) {
                  final htPct = p.amount / maxAmt;

                  return Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text('\$${p.amount.toInt()}',
                          style:
                              const TextStyle(color: Colors.grey, fontSize: 9)),
                      const SizedBox(height: 6),
                      Container(
                        width: 32,
                        height: 120 * htPct,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              theme.primaryColor,
                              theme.primaryColor.withOpacity(0.4)
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(p.day,
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 11)),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopProductsList(List<TopItem> products, ThemeData theme) {
    return Card(
      color: const Color(0xFF1E2024),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFF2C2F36)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Top Selling Products (Last 30 Days)',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontSize: 13)),
            const Divider(color: Color(0xFF2C2F36), height: 20),
            if (products.isEmpty)
              const SizedBox(
                  height: 120,
                  child: Center(
                      child: Text('No sales logs found.',
                          style: TextStyle(color: Colors.grey, fontSize: 12))))
            else
              ...products.map((item) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.name,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12)),
                            Text('SKU: ${item.sku}',
                                style: const TextStyle(
                                    color: Colors.grey, fontSize: 10)),
                          ],
                        ),
                      ),
                      Text(
                        '${item.qty} sold (\$${item.revenue.toStringAsFixed(0)})',
                        style: const TextStyle(
                            color: Colors.greenAccent,
                            fontSize: 12,
                            fontWeight: FontWeight.bold),
                      )
                    ],
                  ),
                );
              }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopCustomersList(
      List<TopCustomerItem> customers, ThemeData theme) {
    return Card(
      color: const Color(0xFF1E2024),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFF2C2F36)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Top Customers by Spending',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontSize: 13)),
            const Divider(color: Color(0xFF2C2F36), height: 20),
            if (customers.isEmpty)
              const SizedBox(
                  height: 120,
                  child: Center(
                      child: Text('No customer invoices found.',
                          style: TextStyle(color: Colors.grey, fontSize: 12))))
            else
              ...customers.map((item) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(item.name,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12)),
                      Text(
                        '${item.count} orders (\$${item.spent.toStringAsFixed(0)})',
                        style: TextStyle(
                            color: theme.primaryColor,
                            fontSize: 12,
                            fontWeight: FontWeight.bold),
                      )
                    ],
                  ),
                );
              }).toList(),
          ],
        ),
      ),
    );
  }
}
