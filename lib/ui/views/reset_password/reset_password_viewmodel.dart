import 'package:stacked/stacked.dart';
import 'package:saas_user/app/app.locator.dart';
import 'package:saas_user/app/app.router.dart';
import 'package:saas_user/services/auth_service.dart';
import 'package:stacked_services/stacked_services.dart';

class ResetPasswordViewModel extends BaseViewModel {
  final _authService = locator<AuthService>();
  final _navigationService = locator<NavigationService>();
  final _dialogService = locator<DialogService>();

  String _resetToken = '';
  String _newPassword = '';
  String? _errorMessage;

  String get resetToken => _resetToken;
  String get newPassword => _newPassword;
  String? get errorMessage => _errorMessage;

  void setResetToken(String value) {
    _resetToken = value;
    _errorMessage = null;
    notifyListeners();
  }

  void setNewPassword(String value) {
    _newPassword = value;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> submit() async {
    if (_resetToken.isEmpty || _newPassword.isEmpty) {
      _errorMessage = 'Reset PIN and New Password are required';
      notifyListeners();
      return;
    }

    if (_newPassword.length < 6) {
      _errorMessage = 'Password must be at least 6 characters long';
      notifyListeners();
      return;
    }

    setBusy(true);
    _errorMessage = null;
    notifyListeners();

    try {
      await _authService.resetPassword(_resetToken, _newPassword);

      await _dialogService.showDialog(
        title: 'Success',
        description:
            'Your password has been reset successfully. Please log in with your new password.',
      );

      _navigationService.replaceWithLoginView();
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
