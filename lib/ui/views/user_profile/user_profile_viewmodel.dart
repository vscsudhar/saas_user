import 'package:stacked/stacked.dart';
import 'package:saas_user/app/app.locator.dart';
import 'package:saas_user/services/auth_service.dart';
import 'package:saas_user/repositories/user_repository.dart';
import 'package:stacked_services/stacked_services.dart';

class UserProfileViewModel extends BaseViewModel {
  final _authService = locator<AuthService>();
  final _userRepository = locator<UserRepository>();
  final _dialogService = locator<DialogService>();

  String name = '';
  String email = '';

  String oldPassword = '';
  String newPassword = '';
  String confirmPassword = '';

  String? profileErrorMessage;
  String? passwordErrorMessage;

  bool isSavingProfile = false;
  bool isSavingPassword = false;

  void init() {
    final user = _authService.currentUser;
    if (user != null) {
      name = user.name;
      email = user.email;
    }
  }

  void updateField(String fieldName, String value) {
    profileErrorMessage = null;
    passwordErrorMessage = null;
    switch (fieldName) {
      case 'name':
        name = value;
        break;
      case 'email':
        email = value;
        break;
      case 'oldPassword':
        oldPassword = value;
        break;
      case 'newPassword':
        newPassword = value;
        break;
      case 'confirmPassword':
        confirmPassword = value;
        break;
    }
    notifyListeners();
  }

  Future<void> saveProfile() async {
    if (name.isEmpty || email.isEmpty) {
      profileErrorMessage = 'Name and Email are required';
      notifyListeners();
      return;
    }

    isSavingProfile = true;
    profileErrorMessage = null;
    notifyListeners();

    try {
      await _userRepository.updateProfile(name, email);

      await _dialogService.showDialog(
        title: 'Success',
        description: 'Your profile has been updated successfully.',
      );
    } catch (e) {
      profileErrorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      isSavingProfile = false;
      notifyListeners();
    }
  }

  Future<void> changePassword() async {
    if (oldPassword.isEmpty || newPassword.isEmpty || confirmPassword.isEmpty) {
      passwordErrorMessage = 'All fields are required';
      notifyListeners();
      return;
    }

    if (newPassword.length < 6) {
      passwordErrorMessage = 'New password must be at least 6 characters';
      notifyListeners();
      return;
    }

    if (newPassword != confirmPassword) {
      passwordErrorMessage = 'Passwords do not match';
      notifyListeners();
      return;
    }

    isSavingPassword = true;
    passwordErrorMessage = null;
    notifyListeners();

    try {
      await _authService.changePassword(oldPassword, newPassword);

      oldPassword = '';
      newPassword = '';
      confirmPassword = '';

      await _dialogService.showDialog(
        title: 'Success',
        description: 'Your password has been changed successfully.',
      );
    } catch (e) {
      passwordErrorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      isSavingPassword = false;
      notifyListeners();
    }
  }
}
