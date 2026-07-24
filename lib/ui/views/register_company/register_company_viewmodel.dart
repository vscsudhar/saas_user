import 'package:stacked/stacked.dart';
import 'package:saas_user/app/app.locator.dart';
import 'package:saas_user/app/app.router.dart';
import 'package:saas_user/services/auth_service.dart';
import 'package:saas_user/services/theme_service.dart';
import 'package:stacked_services/stacked_services.dart';

class RegisterCompanyViewModel extends BaseViewModel {
  final _authService = locator<AuthService>();
  final _themeService = locator<ThemeService>();
  final _navigationService = locator<NavigationService>();

  String companyName = '';
  String companyCode = '';
  String companyEmail = '';
  String companyPhone = '';
  String companyAddress = '';
  String gst = '';
  String currency = 'USD';
  String themeColor = '#9600FF';
  String logo = '';

  String adminName = '';
  String adminEmail = '';
  String adminPassword = '';

  String? errorMessage;

  void updateField(String fieldName, String value) {
    errorMessage = null;
    switch (fieldName) {
      case 'companyName':
        companyName = value;
        break;
      case 'companyCode':
        companyCode = value.toUpperCase();
        break;
      case 'companyEmail':
        companyEmail = value;
        break;
      case 'companyPhone':
        companyPhone = value;
        break;
      case 'companyAddress':
        companyAddress = value;
        break;
      case 'gst':
        gst = value;
        break;
      case 'currency':
        currency = value;
        break;
      case 'themeColor':
        themeColor = value;
        break;
      case 'logo':
        logo = value;
        break;
      case 'adminName':
        adminName = value;
        break;
      case 'adminEmail':
        adminEmail = value;
        break;
      case 'adminPassword':
        adminPassword = value;
        break;
    }
    notifyListeners();
  }

  Future<void> register() async {
    if (companyName.isEmpty ||
        companyCode.isEmpty ||
        companyEmail.isEmpty ||
        adminName.isEmpty ||
        adminEmail.isEmpty ||
        adminPassword.isEmpty) {
      errorMessage = 'Please fill out all required fields';
      notifyListeners();
      return;
    }

    setBusy(true);
    errorMessage = null;
    notifyListeners();

    try {
      final payload = {
        'name': companyName,
        'code': companyCode,
        'email': companyEmail,
        'phone': companyPhone,
        'address': companyAddress,
        'gst': gst,
        'currency': currency,
        'themeColor': themeColor,
        'logo': logo,
        'adminName': adminName,
        'adminEmail': adminEmail,
        'adminPassword': adminPassword,
      };

      await _authService.registerCompany(payload);

      // Update dynamic UI color
      _themeService.updateThemeColor(themeColor);

      _navigationService.replaceWithHomeView();
    } catch (e) {
      errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      setBusy(false);
      notifyListeners();
    }
  }

  void navigateToLogin() {
    _navigationService.replaceWithLoginView();
  }
}
