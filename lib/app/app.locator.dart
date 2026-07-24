// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// StackedLocatorGenerator
// **************************************************************************

// ignore_for_file: public_member_api_docs, implementation_imports, depend_on_referenced_packages

import 'package:stacked_services/src/bottom_sheet/bottom_sheet_service.dart';
import 'package:stacked_services/src/dialog/dialog_service.dart';
import 'package:stacked_services/src/navigation/navigation_service.dart';
import 'package:stacked_shared/stacked_shared.dart';

import '../repositories/company_repository.dart';
import '../repositories/customer_repository.dart';
import '../repositories/dashboard_repository.dart';
import '../repositories/device_repository.dart';
import '../repositories/inventory_repository.dart';
import '../repositories/report_repository.dart';
import '../repositories/sale_repository.dart';
import '../repositories/settings_repository.dart';
import '../repositories/support_repository.dart';
import '../repositories/user_repository.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../services/theme_service.dart';

final locator = StackedLocator.instance;

Future<void> setupLocator(
    {String? environment, EnvironmentFilter? environmentFilter}) async {
// Register environments
  locator.registerEnvironment(
      environment: environment, environmentFilter: environmentFilter);

// Register dependencies
  locator.registerLazySingleton(() => BottomSheetService());
  locator.registerLazySingleton(() => DialogService());
  locator.registerLazySingleton(() => NavigationService());
  locator.registerLazySingleton(() => ApiClient());
  locator.registerLazySingleton(() => AuthService());
  locator.registerLazySingleton(() => ThemeService());
  locator.registerLazySingleton(() => CompanyRepository());
  locator.registerLazySingleton(() => UserRepository());
  locator.registerLazySingleton(() => DeviceRepository());
  locator.registerLazySingleton(() => InventoryRepository());
  locator.registerLazySingleton(() => CustomerRepository());
  locator.registerLazySingleton(() => SaleRepository());
  locator.registerLazySingleton(() => DashboardRepository());
  locator.registerLazySingleton(() => ReportRepository());
  locator.registerLazySingleton(() => SettingsRepository());
  locator.registerLazySingleton(() => SupportRepository());
}
