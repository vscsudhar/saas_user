import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:saas_user/app/app.locator.dart';
import 'package:saas_user/app/app.router.dart';
import 'package:saas_user/services/auth_service.dart';
import 'package:saas_user/ui/views/home/home_viewmodel.dart';

import '../helpers/test_helpers.dart';

void main() {
  HomeViewModel getModel() => HomeViewModel();

  group('HomeViewmodelTest -', () {
    setUp(() => registerServices());
    tearDown(() => locator.reset());

    group('currentIndex -', () {
      test('When initialized, should be 0', () {
        final model = getModel();
        expect(model.currentIndex, 0);
      });

      test('When setIndex called, should update currentIndex', () {
        final model = getModel();
        model.setIndex(2);
        expect(model.currentIndex, 2);
      });
    });

    group('company details -', () {
      test(
          'When currentCompany is null, companyName should default to SaaS Company',
          () {
        getAndRegisterAuthService(currentCompany: null);
        final model = getModel();
        expect(model.companyName, 'SaaS Company');
      });

      test(
          'When currentCompany is present, companyName should return the company name',
          () {
        final mockCompany = CompanyProfile(
          id: '1',
          name: 'My Company',
          code: 'MC',
          logo: 'logo.png',
          themeColor: '#FFFFFF',
          gst: 'GST',
          currency: 'INR',
          address: 'Address',
          phone: '123',
          email: 'test@company.com',
          subscriptionType: 'basic',
          productLimit: 500,
          userLimit: 3,
          deviceLimit: 2,
        );
        getAndRegisterAuthService(currentCompany: mockCompany);
        final model = getModel();
        expect(model.companyName, 'My Company');
        expect(model.companyLogo, 'logo.png');
      });
    });

    group('user details -', () {
      test(
          'When currentUser is null, userName should default to User and role to cashier',
          () {
        getAndRegisterAuthService(currentUser: null);
        final model = getModel();
        expect(model.userName, 'User');
        expect(model.userRole, 'cashier');
      });

      test(
          'When currentUser is present, should return correct user name and role',
          () {
        final mockUser = CompanyUser(
          id: '1',
          name: 'John Doe',
          email: 'john@example.com',
          role: 'admin',
          permissions: ['all'],
        );
        getAndRegisterAuthService(currentUser: mockUser);
        final model = getModel();
        expect(model.userName, 'John Doe');
        expect(model.userRole, 'admin');
      });
    });

    group('logout -', () {
      test(
          'When logout is called, should call authService logout and navigate to login view',
          () async {
        final navigationService = getAndRegisterNavigationService();
        final authService = getAndRegisterAuthService();

        final model = getModel();
        await model.logout();

        expect(authService.logoutCalled, true);
        verify(navigationService.replaceWithLoginView());
      });
    });
  });
}
