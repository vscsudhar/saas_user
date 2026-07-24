import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';
import 'home_viewmodel.dart';
import 'widgets/dashboard_overview_widget.dart';
import '../company_profile/company_profile_view.dart';
import '../user_management/user_management_view.dart';
import '../device_registration/device_registration_view.dart';
import '../user_profile/user_profile_view.dart';
import '../inventory/inventory_view.dart';
import '../customer/customer_view.dart';
import '../pos/pos_view.dart';
import '../reports/reports_view.dart';
import '../settings/settings_view.dart';
import '../subscription/subscription_view.dart';
import '../support/support_view.dart';

class HomeView extends StackedView<HomeViewModel> {
  const HomeView({Key? key}) : super(key: key);

  @override
  Widget builder(
    BuildContext context,
    HomeViewModel viewModel,
    Widget? child,
  ) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;
    final isWide = size.width > 800;

    return Scaffold(
      body: Row(
        children: [
          if (isWide) _buildSidebar(context, viewModel),
          Expanded(
            child: Scaffold(
              appBar: !isWide
                  ? AppBar(
                      title: Text(viewModel.companyName),
                      actions: [
                        IconButton(
                          icon: const Icon(Icons.logout),
                          onPressed: viewModel.logout,
                        ),
                      ],
                    )
                  : null,
              body: SafeArea(
                child: _getActiveBody(viewModel.currentIndex, viewModel),
              ),
              bottomNavigationBar: !isWide
                  ? BottomNavigationBar(
                      type: BottomNavigationBarType.fixed,
                      currentIndex: () {
                        final items = viewModel.bottomBarItems;
                        final idx = items.indexWhere(
                            (item) => item['index'] == viewModel.currentIndex);
                        return idx >= 0 ? idx : 0;
                      }(),
                      onTap: (navIndex) {
                        final targetIdx =
                            viewModel.bottomBarItems[navIndex]['index'] as int;
                        viewModel.setIndex(targetIdx);
                      },
                      selectedItemColor: theme.primaryColor,
                      unselectedItemColor: Colors.grey,
                      items: viewModel.bottomBarItems.map((item) {
                        return BottomNavigationBarItem(
                          icon: Icon(item['icon'] as IconData),
                          label: item['title'] as String,
                        );
                      }).toList(),
                    )
                  : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _getActiveBody(int index, HomeViewModel viewModel) {
    switch (index) {
      case 0:
        return const DashboardOverviewWidget();
      case 1:
        return const PosView();
      case 2:
        return InventoryView(
          onNavigateToSubscription: () => viewModel.setIndex(10),
        );
      case 3:
        return const CustomerView();
      case 4:
        return const CompanyProfileView();
      case 5:
        return const UserManagementView();
      case 6:
        return const DeviceRegistrationView();
      case 7:
        return const UserProfileView();
      case 8:
        return const ReportsView();
      case 9:
        return const SettingsView();
      case 10:
        return const SubscriptionView();
      case 11:
        return const SupportView();
      default:
        return const DashboardOverviewWidget();
    }
  }

  Widget _buildSidebar(BuildContext context, HomeViewModel viewModel) {
    final theme = Theme.of(context);
    return Container(
      width: 260,
      decoration: const BoxDecoration(
        color: Color(0xFF1E2024),
        border: Border(right: BorderSide(color: Color(0xFF2C2F36), width: 1)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 32),
          // Logo & Name
          if (viewModel.companyLogo.isNotEmpty)
            Image.network(
              viewModel.companyLogo,
              height: 48,
              errorBuilder: (_, __, ___) =>
                  Icon(Icons.storefront, size: 48, color: theme.primaryColor),
            )
          else
            Icon(Icons.storefront, size: 48, color: theme.primaryColor),
          const SizedBox(height: 12),
          Text(
            viewModel.companyName,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),

          // Menu items
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: viewModel.sidebarItems.map((item) {
                  final idx = item['index'] as int;
                  return _buildSidebarItem(
                    icon: item['icon'] as IconData,
                    title: item['title'] as String,
                    isSelected: viewModel.currentIndex == idx,
                    onTap: () => viewModel.setIndex(idx),
                  );
                }).toList(),
              ),
            ),
          ),

          const Divider(color: Color(0xFF2C2F36)),
          _buildSidebarItem(
            icon: Icons.logout,
            title: 'Log Out',
            isSelected: false,
            onTap: viewModel.logout,
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildSidebarItem({
    required IconData icon,
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: isSelected ? Colors.white : Colors.grey),
      title: Text(
        title,
        style: TextStyle(
          color: isSelected ? Colors.white : Colors.grey,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      selected: isSelected,
      onTap: onTap,
      hoverColor: Colors.white.withOpacity(0.05),
    );
  }

  @override
  HomeViewModel viewModelBuilder(BuildContext context) => HomeViewModel();

  @override
  void onViewModelReady(HomeViewModel viewModel) {
    viewModel.init();
  }
}
