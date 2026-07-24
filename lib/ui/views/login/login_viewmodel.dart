import 'package:stacked/stacked.dart';
import 'package:saas_user/app/app.locator.dart';
import 'package:saas_user/app/app.router.dart';
import 'package:saas_user/services/auth_service.dart';
import 'package:saas_user/services/theme_service.dart';
import 'package:saas_user/services/api_client.dart';
import 'package:stacked_services/stacked_services.dart';

class LoginViewModel extends BaseViewModel {
  final _authService = locator<AuthService>();
  final _themeService = locator<ThemeService>();
  final _navigationService = locator<NavigationService>();
  final _dialogService = locator<DialogService>();
  final _apiClient = locator<ApiClient>();

  String get baseUrl => _apiClient.baseUrl;

  Future<void> updateBaseUrl(String newUrl) async {
    await _apiClient.saveBaseUrl(newUrl);
    notifyListeners();
  }

  String _email = '';
  String _password = '';
  String? _errorMessage;

  String get email => _email;
  String get password => _password;
  String? get errorMessage => _errorMessage;

  void setEmail(String value) {
    _email = value;
    _errorMessage = null;
    notifyListeners();
  }

  void setPassword(String value) {
    _password = value;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> login() async {
    if (_email.isEmpty || _password.isEmpty) {
      _errorMessage = 'Email and Password are required';
      notifyListeners();
      return;
    }

    setBusy(true);
    _errorMessage = null;
    notifyListeners();

    try {
      await _authService.login(_email, _password);

      // Update dynamic theme color based on company profile color
      if (_authService.currentCompany?.themeColor != null) {
        _themeService.updateThemeColor(_authService.currentCompany!.themeColor);
      }

      _navigationService.replaceWithHomeView();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      setBusy(false);
      notifyListeners();
    }
  }

  void navigateToRegisterCompany() {
    _navigationService.navigateToRegisterCompanyView();
  }

  void navigateToForgotPassword() {
    _navigationService.navigateToForgotPasswordView();
  }
}
