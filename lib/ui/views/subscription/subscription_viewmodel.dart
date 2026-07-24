import 'package:stacked/stacked.dart';
import 'package:saas_user/app/app.locator.dart';
import 'package:saas_user/repositories/company_repository.dart';
import 'package:saas_user/services/auth_service.dart';

class SubscriptionViewModel extends BaseViewModel {
  final _companyRepo = locator<CompanyRepository>();
  final _authService = locator<AuthService>();

  String get currentPlan => _authService.currentCompany?.subscriptionType ?? 'free';
  String get companyName => _authService.currentCompany?.name ?? '';
  String get companyCurrency => _authService.currentCompany?.currency ?? 'USD';

  List<PricingPlan> _plans = [];
  List<PricingPlan> get plans => _plans;

  bool _loading = false;
  bool get loading => _loading;

  String? errorMessage;

  Future<void> init() async {
    setBusy(true);
    errorMessage = null;
    try {
      await _companyRepo.getCompanyProfile();
      _plans = await _companyRepo.getPricingPlans();
      notifyListeners();
    } catch (e) {
      errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      setBusy(false);
    }
  }

  Future<bool> processUpgrade(String planType) async {
    setBusy(true);
    errorMessage = null;
    notifyListeners();

    try {
      await _companyRepo.upgradeSubscription(planType);
      setBusy(false);
      notifyListeners();
      return true;
    } catch (e) {
      errorMessage = e.toString().replaceAll('Exception: ', '');
      setBusy(false);
      notifyListeners();
      return false;
    }
  }
}
