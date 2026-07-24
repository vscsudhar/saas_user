import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';
import 'package:saas_user/app/app.locator.dart';
import 'package:saas_user/app/app.router.dart';
import 'package:saas_user/services/auth_service.dart';
import 'package:stacked_services/stacked_services.dart';

class HomeViewModel extends BaseViewModel {
  final _authService = locator<AuthService>();
  final _navigationService = locator<NavigationService>();

  int _currentIndex = 0;
  int get currentIndex => _currentIndex;

  String get companyName => _authService.currentCompany?.name ?? 'SaaS Company';
  String get companyLogo => _authService.currentCompany?.logo ?? '';
  String get userName => _authService.currentUser?.name ?? 'User';
  String get userRole => _authService.currentUser?.role ?? 'cashier';

  bool get canAccessManagement =>
      userRole == 'admin' ||
      userRole == 'manager' ||
      (_authService.currentUser?.permissions.contains('all') ?? false);

  void init() {
    if (canAccessManagement) {
      if (_authService.currentCompany?.subscriptionType == 'free') {
        _currentIndex = 10;
      }
    }
  }

  List<Map<String, dynamic>> get sidebarItems {
    final all = [
      {'index': 0, 'title': 'Overview', 'icon': Icons.dashboard_outlined},
      {
        'index': 1,
        'title': 'POS Terminal',
        'icon': Icons.shopping_cart_outlined
      },
      {
        'index': 2,
        'title': 'Inventory Master',
        'icon': Icons.inventory_2_outlined,
        'restricted': true
      },
      {'index': 3, 'title': 'Customer CRM', 'icon': Icons.people_alt_outlined},
      {
        'index': 4,
        'title': 'Company Settings',
        'icon': Icons.business_outlined,
        'restricted': true
      },
      {
        'index': 5,
        'title': 'User Accounts',
        'icon': Icons.people_outline,
        'restricted': true
      },
      {
        'index': 6,
        'title': 'Device Registration',
        'icon': Icons.tablet_android_outlined
      },
      {'index': 7, 'title': 'My Profile', 'icon': Icons.person_outline},
      {
        'index': 8,
        'title': 'Reports & Analytics',
        'icon': Icons.analytics_outlined
      },
      {
        'index': 9,
        'title': 'Settings & Backup',
        'icon': Icons.settings_outlined,
        'restricted': true
      },
      {
        'index': 10,
        'title': 'Upgrade Plan',
        'icon': Icons.card_membership_outlined,
        'restricted': true
      },
      {
        'index': 11,
        'title': 'Help & Support',
        'icon': Icons.help_outline_outlined
      },
    ];

    if (canAccessManagement) {
      return all;
    } else {
      return all.where((item) => item['restricted'] != true).toList();
    }
  }

  List<Map<String, dynamic>> get bottomBarItems {
    final all = [
      {'index': 0, 'title': 'Overview', 'icon': Icons.dashboard},
      {'index': 1, 'title': 'POS', 'icon': Icons.shopping_cart},
      {
        'index': 2,
        'title': 'Inventory',
        'icon': Icons.inventory_2,
        'restricted': true
      },
      {'index': 3, 'title': 'Customers', 'icon': Icons.people_alt},
      {'index': 7, 'title': 'Account', 'icon': Icons.person},
    ];

    if (canAccessManagement) {
      return all;
    } else {
      return all.where((item) => item['restricted'] != true).toList();
    }
  }

  void setIndex(int index) {
    _currentIndex = index;
    notifyListeners();
  }

  Future<void> logout() async {
    await _authService.logout();
    _navigationService.replaceWithLoginView();
  }
}
