import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';
import 'reports_viewmodel.dart';

class ReportsView extends StatelessWidget {
  const ReportsView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isWide = MediaQuery.of(context).size.width > 900;

    return ViewModelBuilder<ReportsViewModel>.reactive(
      viewModelBuilder: () => ReportsViewModel(),
      builder: (context, viewModel, child) {
        return Scaffold(
          backgroundColor: const Color(0xFF131416),
          body: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Business Reports Terminal',
                      style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Export database tables, sales invoices, stock valuation indexes, and profit-loss statements in multiple formats.',
                      style: TextStyle(fontSize: 13, color: Colors.grey),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Expanded(
                  child: GridView.count(
                    crossAxisCount: isWide ? 2 : 1,
                    childAspectRatio: isWide ? 1.6 : 1.3,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    children: [
                      _buildReportCard(
                        title: 'Sales & Invoices Report',
                        desc:
                            'Export completed sales transactions, invoices, cashier tracking, flat discounts, tax rates, and split payment modes.',
                        type: 'sales',
                        viewModel: viewModel,
                        theme: theme,
                      ),
                      _buildReportCard(
                        title: 'Inventory & Stock Valuation',
                        desc:
                            'Export inventory stock counts, unit rates, purchase pricing, category mappings, storage racks, and total stock valuations.',
                        type: 'inventory',
                        viewModel: viewModel,
                        theme: theme,
                      ),
                      _buildReportCard(
                        title: 'Customer CRM & Outstanding Debt',
                        desc:
                            'Export registered customer phone numbers, segment group profiles, total order frequency, outstanding balances, and credit limits.',
                        type: 'customer',
                        viewModel: viewModel,
                        theme: theme,
                      ),
                      _buildReportCard(
                        title: 'Profit & Loss Statement',
                        desc:
                            'Export monthly profit breakdowns, cost of goods (COGS) aggregates, damage expenses, overheads, and final net profit margins.',
                        type: 'profit',
                        viewModel: viewModel,
                        theme: theme,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildReportCard({
    required String title,
    required String desc,
    required String type,
    required ReportsViewModel viewModel,
    required ThemeData theme,
  }) {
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
            Text(
              title,
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.white),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Text(
                desc,
                style: const TextStyle(
                    color: Colors.grey, fontSize: 13, height: 1.4),
              ),
            ),
            const Divider(color: Color(0xFF2C2F36), height: 24),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.primaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: viewModel.isBusy
                        ? null
                        : () => viewModel.runExport(type: type, format: 'pdf'),
                    icon: const Icon(Icons.picture_as_pdf, size: 16),
                    label: const Text('Export PDF',
                        style: TextStyle(fontSize: 11)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      side: const BorderSide(color: Color(0xFF2C2F36)),
                    ),
                    onPressed: viewModel.isBusy
                        ? null
                        : () =>
                            viewModel.runExport(type: type, format: 'excel'),
                    icon: const Icon(Icons.table_chart,
                        size: 16, color: Colors.greenAccent),
                    label: const Text('Excel',
                        style: TextStyle(fontSize: 11, color: Colors.white)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      side: const BorderSide(color: Color(0xFF2C2F36)),
                    ),
                    onPressed: viewModel.isBusy
                        ? null
                        : () => viewModel.runExport(type: type, format: 'csv'),
                    icon: const Icon(Icons.article_outlined,
                        size: 16, color: Colors.blueAccent),
                    label: const Text('CSV',
                        style: TextStyle(fontSize: 11, color: Colors.white)),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white.withOpacity(0.02),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: const BorderSide(color: Color(0xFF2C2F36)),
                    ),
                  ),
                  icon: const Icon(Icons.print, size: 16, color: Colors.grey),
                  onPressed: viewModel.isBusy
                      ? null
                      : () => viewModel.runExport(type: type, format: 'print'),
                  tooltip: 'Print Report',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
