import 'package:stacked/stacked.dart';
import 'package:saas_user/app/app.locator.dart';
import 'package:saas_user/repositories/dashboard_repository.dart';
import 'package:saas_user/services/auth_service.dart';

class DashboardOverviewViewModel extends BaseViewModel {
  final _dashboardRepo = locator<DashboardRepository>();
  final _authService = locator<AuthService>();

  DashboardStatsModel? _stats;
  DashboardStatsModel? get stats => _stats;

  String get companyName => _authService.currentCompany?.name ?? 'SaaS Company';
  String get userName => _authService.currentUser?.name ?? 'User';
  String get userRole => _authService.currentUser?.role ?? 'Staff';

  Future<void> init() async {
    setBusy(true);
    try {
      _stats = await _dashboardRepo.getStats();
      notifyListeners();
    } catch (_) {}
    setBusy(false);
  }
}
