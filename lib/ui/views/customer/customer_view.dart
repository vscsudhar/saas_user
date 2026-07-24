import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';
import 'customer_viewmodel.dart';
import 'widgets/add_edit_customer_dialog.dart';
import 'widgets/customer_history_dialog.dart';
import 'package:saas_user/repositories/customer_repository.dart';

class CustomerView extends StatelessWidget {
  const CustomerView({Key? key}) : super(key: key);

  void _openAddEditCustomer(BuildContext context, CustomerViewModel viewModel,
      {CustomerModel? customer}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AddEditCustomerDialog(
        customer: customer,
        onSave: viewModel.saveCustomer,
      ),
    );
  }

  void _openCustomerDetails(BuildContext context, CustomerModel customer) {
    showDialog(
      context: context,
      builder: (_) => CustomerHistoryDialog(customer: customer),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isWide = MediaQuery.of(context).size.width > 900;

    return ViewModelBuilder<CustomerViewModel>.reactive(
      viewModelBuilder: () => CustomerViewModel(),
      onViewModelReady: (viewModel) => viewModel.init(),
      builder: (context, viewModel, child) {
        return Scaffold(
          backgroundColor: const Color(0xFF131416),
          body: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Customer CRM',
                          style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Manage POS client profiles, segments, credit limits, outstanding balances, and purchase records.',
                          style: TextStyle(fontSize: 13, color: Colors.grey),
                        ),
                      ],
                    ),
                    ElevatedButton.icon(
                      onPressed: () => _openAddEditCustomer(context, viewModel),
                      icon: const Icon(Icons.add, size: 20),
                      label: const Text('Add Customer'),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Receivables & Segmentation Stats Card Row
                _buildStatsGrid(context, viewModel, theme),
                const SizedBox(height: 24),

                // Filters and Search Row
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          hintText:
                              'Search customers by Name, Phone, or Email...',
                          prefixIcon: Icon(Icons.search, color: Colors.grey),
                        ),
                        onChanged: viewModel.setSearch,
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Dropdown Group filter
                    Container(
                      height: 48,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E2024),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFF2C2F36)),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          dropdownColor: const Color(0xFF1E2024),
                          value: viewModel.groupFilter.isEmpty
                              ? null
                              : viewModel.groupFilter,
                          hint: const Text('Filter by Group',
                              style:
                                  TextStyle(color: Colors.grey, fontSize: 13)),
                          style: const TextStyle(
                              color: Colors.white, fontSize: 13),
                          items: const [
                            DropdownMenuItem<String>(
                                value: null,
                                child: Text('All Customer Groups')),
                            DropdownMenuItem<String>(
                                value: 'retail', child: Text('Retail Clients')),
                            DropdownMenuItem<String>(
                                value: 'wholesale',
                                child: Text('Wholesale Clients')),
                            DropdownMenuItem<String>(
                                value: 'vip', child: Text('VIP Clients')),
                          ],
                          onChanged: (val) =>
                              viewModel.setGroupFilter(val ?? ''),
                        ),
                      ),
                    ),
                    if (viewModel.search.isNotEmpty ||
                        viewModel.groupFilter.isNotEmpty) ...[
                      const SizedBox(width: 12),
                      TextButton.icon(
                        onPressed: viewModel.resetFilters,
                        icon: const Icon(Icons.clear,
                            size: 16, color: Colors.grey),
                        label: const Text('Reset',
                            style: TextStyle(color: Colors.grey, fontSize: 13)),
                      )
                    ]
                  ],
                ),
                const SizedBox(height: 24),

                // Customer Data Table
                Expanded(
                  child: viewModel.isBusy
                      ? const Center(child: CircularProgressIndicator())
                      : viewModel.customers.isEmpty
                          ? _buildEmptyState()
                          : isWide
                              ? _buildWideTable(context, viewModel, theme)
                              : _buildNarrowList(context, viewModel, theme),
                ),

                // Pagination
                if (viewModel.customers.isNotEmpty && !viewModel.isBusy) ...[
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Showing ${viewModel.customers.length} of ${viewModel.total} Customer profiles',
                        style:
                            const TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.chevron_left,
                                color: Colors.white),
                            onPressed: viewModel.page > 1
                                ? () => viewModel.changePage(-1)
                                : null,
                          ),
                          Text(
                            'Page ${viewModel.page} of ${viewModel.totalPages}',
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13),
                          ),
                          IconButton(
                            icon: const Icon(Icons.chevron_right,
                                color: Colors.white),
                            onPressed: viewModel.page < viewModel.totalPages
                                ? () => viewModel.changePage(1)
                                : null,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_alt_outlined, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'No Customers Found',
            style: TextStyle(
                color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            'Create customer directories to assign invoices, manage store credits, and trace purchases.',
            style: TextStyle(color: Colors.grey, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(
      BuildContext context, CustomerViewModel viewModel, ThemeData theme) {
    final width = MediaQuery.of(context).size.width;
    final isWide = width > 800;

    final stats = [
      _StatItem(
        title: 'Total Customers',
        value: viewModel.totalCustomersCount.toString(),
        icon: Icons.people_alt_rounded,
        color: theme.primaryColor,
      ),
      _StatItem(
        title: 'Receivables Outstanding',
        value: '\$${viewModel.totalOutstandingReceivables.toStringAsFixed(2)}',
        icon: Icons.monetization_on_outlined,
        color: Colors.redAccent,
      ),
      _StatItem(
        title: 'Retail Segment',
        value: viewModel.retailCustomersCount.toString(),
        icon: Icons.person_outline,
        color: Colors.blueAccent,
      ),
      _StatItem(
        title: 'Wholesale Segment',
        value: viewModel.wholesaleCustomersCount.toString(),
        icon: Icons.storefront_outlined,
        color: Colors.tealAccent,
      ),
      _StatItem(
        title: 'VIP Segment',
        value: viewModel.vipCustomersCount.toString(),
        icon: Icons.workspace_premium_outlined,
        color: Colors.amberAccent,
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

    return SizedBox(
      height: 90,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: stats.length,
        itemBuilder: (context, index) {
          return Container(
            width: 170,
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
                      fontSize: 16,
                      fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWideTable(
      BuildContext context, CustomerViewModel viewModel, ThemeData theme) {
    return Card(
      color: const Color(0xFF1E2024),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFF2C2F36)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: DataTable(
          headingTextStyle: const TextStyle(
              fontWeight: FontWeight.bold, color: Colors.white, fontSize: 12),
          dataTextStyle: const TextStyle(color: Colors.grey, fontSize: 13),
          columns: const [
            DataColumn(label: Text('Customer Name')),
            DataColumn(label: Text('Phone & Email')),
            DataColumn(label: Text('Customer Group')),
            DataColumn(label: Text('Outstanding Credit')),
            DataColumn(label: Text('Credit Limit')),
            DataColumn(label: Text('Total Revenue')),
            DataColumn(label: Text('Actions')),
          ],
          rows: viewModel.customers.map((customer) {
            final isVIP = customer.group == 'vip';
            final isWholesale = customer.group == 'wholesale';
            final hasDebt = customer.outstanding > 0;

            return DataRow(
              cells: [
                DataCell(
                  InkWell(
                    onTap: () => _openCustomerDetails(context, customer),
                    child: Text(
                      customer.name,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.underline),
                    ),
                  ),
                ),
                DataCell(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(customer.phone,
                          style: const TextStyle(color: Colors.white)),
                      if (customer.email.isNotEmpty)
                        Text(customer.email,
                            style: const TextStyle(
                                fontSize: 10, color: Colors.grey)),
                    ],
                  ),
                ),
                DataCell(
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: isVIP
                          ? Colors.amber.withOpacity(0.1)
                          : isWholesale
                              ? Colors.teal.withOpacity(0.1)
                              : Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: isVIP
                            ? Colors.amber.withOpacity(0.2)
                            : isWholesale
                                ? Colors.teal.withOpacity(0.2)
                                : Colors.white.withOpacity(0.1),
                      ),
                    ),
                    child: Text(
                      customer.group.toUpperCase(),
                      style: TextStyle(
                        color: isVIP
                            ? Colors.amber
                            : isWholesale
                                ? Colors.tealAccent
                                : Colors.grey,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                DataCell(
                  Text(
                    '\$${customer.outstanding.toStringAsFixed(2)}',
                    style: TextStyle(
                      color: hasDebt ? Colors.redAccent : Colors.greenAccent,
                      fontWeight: hasDebt ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ),
                DataCell(Text('\$${customer.creditLimit.toStringAsFixed(2)}')),
                DataCell(Text(
                    '\$${customer.totalPurchaseAmount.toStringAsFixed(2)}')),
                DataCell(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.info_outline,
                            color: Colors.greenAccent, size: 18),
                        onPressed: () =>
                            _openCustomerDetails(context, customer),
                        tooltip: 'View Purchase History',
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit_outlined,
                            color: Colors.blueAccent, size: 18),
                        onPressed: () => _openAddEditCustomer(
                            context, viewModel,
                            customer: customer),
                        tooltip: 'Edit Profile',
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline,
                            color: Colors.redAccent, size: 18),
                        onPressed: () =>
                            _confirmDelete(context, viewModel, customer),
                        tooltip: 'Delete Profile',
                      ),
                    ],
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildNarrowList(
      BuildContext context, CustomerViewModel viewModel, ThemeData theme) {
    return ListView.builder(
      itemCount: viewModel.customers.length,
      itemBuilder: (context, index) {
        final customer = viewModel.customers[index];
        final isVIP = customer.group == 'vip';
        final isWholesale = customer.group == 'wholesale';
        final hasDebt = customer.outstanding > 0;

        return Card(
          color: const Color(0xFF1E2024),
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: const BorderSide(color: Color(0xFF2C2F36)),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    customer.name,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: isVIP
                        ? Colors.amber.withOpacity(0.1)
                        : isWholesale
                            ? Colors.teal.withOpacity(0.1)
                            : Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    customer.group.toUpperCase(),
                    style: TextStyle(
                      color: isVIP
                          ? Colors.amber
                          : isWholesale
                              ? Colors.tealAccent
                              : Colors.grey,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
              ],
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Text('Phone: ${customer.phone}',
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 13)),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Outstanding: \$${customer.outstanding.toStringAsFixed(2)}',
                      style: TextStyle(
                        color: hasDebt ? Colors.redAccent : Colors.greenAccent,
                        fontWeight:
                            hasDebt ? FontWeight.bold : FontWeight.normal,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      'Limit: \$${customer.creditLimit.toStringAsFixed(2)}',
                      style: const TextStyle(color: Colors.grey, fontSize: 13),
                    )
                  ],
                ),
              ],
            ),
            trailing: PopupMenuButton<String>(
              color: const Color(0xFF1E2024),
              icon: const Icon(Icons.more_vert, color: Colors.grey),
              itemBuilder: (context) => [
                const PopupMenuItem(
                    value: 'details',
                    child: Text('Purchase Profile',
                        style: TextStyle(color: Colors.white))),
                const PopupMenuItem(
                    value: 'edit',
                    child: Text('Edit Customer',
                        style: TextStyle(color: Colors.white))),
                const PopupMenuItem(
                    value: 'delete',
                    child: Text('Delete Customer',
                        style: TextStyle(color: Colors.redAccent))),
              ],
              onSelected: (value) {
                if (value == 'details') {
                  _openCustomerDetails(context, customer);
                } else if (value == 'edit') {
                  _openAddEditCustomer(context, viewModel, customer: customer);
                } else if (value == 'delete') {
                  _confirmDelete(context, viewModel, customer);
                }
              },
            ),
          ),
        );
      },
    );
  }

  void _confirmDelete(BuildContext context, CustomerViewModel viewModel,
      CustomerModel customer) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E2024),
          title: const Text('Delete Customer Profile',
              style: TextStyle(color: Colors.white)),
          content: Text(
            'Are you sure you want to delete client record "${customer.name}"? Active outstanding balance protections will block this if debt exists.',
            style: const TextStyle(color: Colors.grey),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () {
                viewModel.deleteCustomer(customer.id);
                Navigator.pop(context);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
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
