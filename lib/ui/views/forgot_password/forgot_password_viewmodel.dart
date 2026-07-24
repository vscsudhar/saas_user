import 'package:stacked/stacked.dart';
import 'package:saas_user/app/app.locator.dart';
import 'package:saas_user/app/app.router.dart';
import 'package:saas_user/services/auth_service.dart';
import 'package:stacked_services/stacked_services.dart';

class ForgotPasswordViewModel extends BaseViewModel {
  final _authService = locator<AuthService>();
  final _navigationService = locator<NavigationService>();
  final _dialogService = locator<DialogService>();

  String _email = '';
  String? _errorMessage;

  String get email => _email;
  String? get errorMessage => _errorMessage;

  void setEmail(String value) {
    _email = value;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> submit() async {
    if (_email.isEmpty) {
      _errorMessage = 'Email address is required';
      notifyListeners();
      return;
    }

    setBusy(true);
    _errorMessage = null;
    notifyListeners();

    try {
      final resetToken = await _authService.forgotPassword(_email);

      // Since it's a demo mock, we display the generated PIN directly to the user
      await _dialogService.showDialog(
        title: 'Reset PIN Generated',
        description:
            'Mock Email Service: Password reset PIN is "$resetToken". Please enter this on the next screen.',
      );

      _navigationService.navigateToResetPasswordView();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      setBusy(false);
      notifyListeners();
    }
  }

  void navigateToLogin() {
    _navigationService.replaceWithLoginView();
  }
}
