import 'package:saas_user/ui/bottom_sheets/notice/notice_sheet.dart';
import 'package:saas_user/ui/dialogs/info_alert/info_alert_dialog.dart';
import 'package:saas_user/ui/views/home/home_view.dart';
import 'package:saas_user/ui/views/startup/startup_view.dart';
import 'package:saas_user/ui/views/login/login_view.dart';
import 'package:saas_user/ui/views/register_company/register_company_view.dart';
import 'package:saas_user/ui/views/forgot_password/forgot_password_view.dart';
import 'package:saas_user/ui/views/reset_password/reset_password_view.dart';

import 'package:saas_user/services/api_client.dart';
import 'package:saas_user/services/auth_service.dart';
import 'package:saas_user/services/theme_service.dart';

import 'package:saas_user/repositories/company_repository.dart';
import 'package:saas_user/repositories/user_repository.dart';
import 'package:saas_user/repositories/device_repository.dart';
import 'package:saas_user/repositories/inventory_repository.dart';
import 'package:saas_user/repositories/customer_repository.dart';
import 'package:saas_user/repositories/sale_repository.dart';
import 'package:saas_user/repositories/dashboard_repository.dart';
import 'package:saas_user/repositories/report_repository.dart';
import 'package:saas_user/repositories/settings_repository.dart';
import 'package:saas_user/repositories/support_repository.dart';

import 'package:stacked/stacked_annotations.dart';
import 'package:stacked_services/stacked_services.dart';
// @stacked-import

@StackedApp(
  routes: [
    MaterialRoute(page: HomeView),
    MaterialRoute(page: StartupView),
    MaterialRoute(page: LoginView),
    MaterialRoute(page: RegisterCompanyView),
    MaterialRoute(page: ForgotPasswordView),
    MaterialRoute(page: ResetPasswordView),
    // @stacked-route
  ],
  dependencies: [
    LazySingleton(classType: BottomSheetService),
    LazySingleton(classType: DialogService),
    LazySingleton(classType: NavigationService),

    LazySingleton(classType: ApiClient),
    LazySingleton(classType: AuthService),
    LazySingleton(classType: ThemeService),

    LazySingleton(classType: CompanyRepository),
    LazySingleton(classType: UserRepository),
    LazySingleton(classType: DeviceRepository),
    LazySingleton(classType: InventoryRepository),
    LazySingleton(classType: CustomerRepository),
    LazySingleton(classType: SaleRepository),
    LazySingleton(classType: DashboardRepository),
    LazySingleton(classType: ReportRepository),
    LazySingleton(classType: SettingsRepository),
    LazySingleton(classType: SupportRepository),
    // @stacked-service
  ],
  bottomsheets: [
    StackedBottomsheet(classType: NoticeSheet),
    // @stacked-bottom-sheet
  ],
  dialogs: [
    StackedDialog(classType: InfoAlertDialog),
    // @stacked-dialog
  ],
)
class App {}
