import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';
import 'inventory_viewmodel.dart';
import 'widgets/product_list_widget.dart';
import 'widgets/category_list_widget.dart';
import 'widgets/rack_list_widget.dart';
import 'widgets/stock_ledger_list_widget.dart';

class InventoryView extends StatelessWidget {
  final VoidCallback? onNavigateToSubscription;

  const InventoryView({Key? key, this.onNavigateToSubscription})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ViewModelBuilder<InventoryViewModel>.reactive(
      viewModelBuilder: () => InventoryViewModel(),
      onViewModelReady: (viewModel) => viewModel.init(),
      builder: (context, viewModel, child) {
        return Scaffold(
          backgroundColor: const Color(0xFF131416),
          body: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header Title
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Inventory Master',
                          style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Manage products, categories, SKU/barcodes, and warehouse storage locations.',
                          style: TextStyle(fontSize: 13, color: Colors.grey),
                        ),
                      ],
                    ),
                    if (viewModel.isBusy)
                      const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      ),
                  ],
                ),
                const SizedBox(height: 24),

                // Premium Statistics Bar
                _buildStatsGrid(context, viewModel, theme),
                const SizedBox(height: 24),

                // Tab Switcher and Main Panels
                Expanded(
                  child: DefaultTabController(
                    length: 4,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Custom premium styled TabBar
                        Container(
                          decoration: const BoxDecoration(
                            border: Border(
                                bottom: BorderSide(
                                    color: Color(0xFF2C2F36), width: 1)),
                          ),
                          child: TabBar(
                            isScrollable: true,
                            indicatorColor: theme.primaryColor,
                            indicatorWeight: 3,
                            labelColor: Colors.white,
                            unselectedLabelColor: Colors.grey,
                            labelStyle: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 14),
                            unselectedLabelStyle: const TextStyle(
                                fontWeight: FontWeight.normal, fontSize: 14),
                            tabs: const [
                              Tab(
                                child: Row(
                                  children: [
                                    Icon(Icons.inventory_2_outlined, size: 16),
                                    SizedBox(width: 8),
                                    Text('Products List'),
                                  ],
                                ),
                              ),
                              Tab(
                                child: Row(
                                  children: [
                                    Icon(Icons.category_outlined, size: 16),
                                    SizedBox(width: 8),
                                    Text('Categories'),
                                  ],
                                ),
                              ),
                              Tab(
                                child: Row(
                                  children: [
                                    Icon(Icons.shelves, size: 16),
                                    SizedBox(width: 8),
                                    Text('Rack Management'),
                                  ],
                                ),
                              ),
                              Tab(
                                child: Row(
                                  children: [
                                    Icon(Icons.history_edu, size: 16),
                                    SizedBox(width: 8),
                                    Text('Stock Ledger'),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Tab Views
                        Expanded(
                          child: TabBarView(
                            physics:
                                const NeverScrollableScrollPhysics(), // Prevent swipe to make tables scrolling reliable
                            children: [
                              ProductListWidget(
                                viewModel: viewModel,
                                onNavigateToSubscription:
                                    onNavigateToSubscription,
                              ),
                              CategoryListWidget(viewModel: viewModel),
                              RackListWidget(viewModel: viewModel),
                              StockLedgerListWidget(viewModel: viewModel),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatsGrid(
      BuildContext context, InventoryViewModel viewModel, ThemeData theme) {
    final width = MediaQuery.of(context).size.width;
    final isWide = width > 800;

    final stats = [
      _StatItem(
        title: 'Total Products',
        value: viewModel.totalProductsCount.toString(),
        icon: Icons.inventory_2,
        color: theme.primaryColor,
      ),
      _StatItem(
        title: 'Low Stock Alert',
        value: viewModel.lowStockCount.toString(),
        icon: Icons.warning_amber_rounded,
        color: Colors.orangeAccent,
      ),
      _StatItem(
        title: 'Out of Stock',
        value: viewModel.outOfStockCount.toString(),
        icon: Icons.cancel_outlined,
        color: Colors.redAccent,
      ),
      _StatItem(
        title: 'Categories',
        value: viewModel.totalCategoriesCount.toString(),
        icon: Icons.category,
        color: Colors.blueAccent,
      ),
      _StatItem(
        title: 'Warehouse Racks',
        value: viewModel.totalRacksCount.toString(),
        icon: Icons.grid_view_rounded,
        color: Colors.tealAccent,
      ),
    ];

    if (isWide) {
      return Row(
        children: stats.map((stat) {
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: stat == stats.last ? 0 : 12),
              child: _buildStatCard(stat),
            ),
          );
        }).toList(),
      );
    }

    // Scrollable stats bar for mobile/tablet screens
    return SizedBox(
      height: 90,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: stats.length,
        itemBuilder: (context, index) {
          return Container(
            width: 160,
            margin: const EdgeInsets.only(right: 12),
            child: _buildStatCard(stats[index]),
          );
        },
      ),
    );
  }

  Widget _buildStatCard(_StatItem stat) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E2024),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2C2F36)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: stat.color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(stat.icon, color: stat.color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  stat.title,
                  style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 11,
                      fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  stat.value,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatItem {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  _StatItem({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });
}
