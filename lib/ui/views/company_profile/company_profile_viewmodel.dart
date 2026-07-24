import 'package:stacked/stacked.dart';
import 'package:saas_user/app/app.locator.dart';
import 'package:saas_user/services/auth_service.dart';
import 'package:saas_user/services/theme_service.dart';
import 'package:saas_user/repositories/company_repository.dart';
import 'package:stacked_services/stacked_services.dart';

class CompanyProfileViewModel extends BaseViewModel {
  final _authService = locator<AuthService>();
  final _themeService = locator<ThemeService>();
  final _companyRepository = locator<CompanyRepository>();
  final _dialogService = locator<DialogService>();

  String name = '';
  String email = '';
  String phone = '';
  String address = '';
  String logo = '';
  String themeColor = '#9600FF';
  String gst = '';
  String currency = 'USD';

  String? errorMessage;
  bool isSaving = false;

  void init() {
    final company = _authService.currentCompany;
    if (company != null) {
      name = company.name;
      email = company.email;
      phone = company.phone;
      address = company.address;
      logo = company.logo;
      themeColor = company.themeColor;
      gst = company.gst;
      currency = company.currency;
    }
  }

  void updateField(String fieldName, String value) {
    errorMessage = null;
    switch (fieldName) {
      case 'name':
        name = value;
        break;
      case 'email':
        email = value;
        break;
      case 'phone':
        phone = value;
        break;
      case 'address':
        address = value;
        break;
      case 'logo':
        logo = value;
        break;
      case 'themeColor':
        themeColor = value;
        break;
      case 'gst':
        gst = value;
        break;
      case 'currency':
        currency = value;
        break;
    }
    notifyListeners();
  }

  Future<void> save() async {
    if (name.isEmpty || email.isEmpty) {
      errorMessage = 'Company Name and Email are required';
      notifyListeners();
      return;
    }

    isSaving = true;
    errorMessage = null;
    notifyListeners();

    try {
      final payload = {
        'name': name,
        'email': email,
        'phone': phone,
        'address': address,
        'gst': gst,
        'currency': currency,
        'themeColor': themeColor,
        'logo': logo,
      };

      final updatedCompany =
          await _companyRepository.updateCompanyProfile(payload);

      // Instantly apply theme updates
      _themeService.updateThemeColor(updatedCompany.themeColor);

      await _dialogService.showDialog(
        title: 'Success',
        description: 'Company profile updated successfully.',
      );
    } catch (e) {
      errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }
}
