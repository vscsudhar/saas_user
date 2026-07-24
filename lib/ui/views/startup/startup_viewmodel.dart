import 'package:stacked/stacked.dart';
import 'package:saas_user/app/app.locator.dart';
import 'package:saas_user/app/app.router.dart';
import 'package:saas_user/services/auth_service.dart';
import 'package:saas_user/services/theme_service.dart';
import 'package:stacked_services/stacked_services.dart';

class StartupViewModel extends BaseViewModel {
  final _navigationService = locator<NavigationService>();
  final _authService = locator<AuthService>();
  final _themeService = locator<ThemeService>();

  Future runStartupLogic() async {
    await Future.delayed(const Duration(seconds: 1));

    final hasSession = await _authService.checkSession();

    if (hasSession) {
      if (_authService.currentCompany?.themeColor != null) {
        _themeService.updateThemeColor(_authService.currentCompany!.themeColor);
      }
      _navigationService.replaceWithHomeView();
    } else {
      _navigationService.replaceWithLoginView();
    }
  }
}
