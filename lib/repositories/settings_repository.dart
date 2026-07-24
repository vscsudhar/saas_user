import 'package:saas_user/app/app.locator.dart';
import 'package:saas_user/services/api_client.dart';

class CompanySettingsModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String address;
  final String logo;
  final String themeColor;
  final String gst;
  final String currency;

  CompanySettingsModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.logo,
    required this.themeColor,
    required this.gst,
    required this.currency,
  });

  factory CompanySettingsModel.fromJson(Map<String, dynamic> json) {
    return CompanySettingsModel(
      id: json['id'] ?? json['_id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      address: json['address'] ?? '',
      logo: json['logo'] ?? '',
      themeColor: json['themeColor'] ?? '#9600FF',
      gst: json['gst'] ?? '',
      currency: json['currency'] ?? 'USD',
    );
  }
}

class SettingsRepository {
  final _apiClient = locator<ApiClient>();

  Future<CompanySettingsModel> getSettings() async {
    final response = await _apiClient.get('/customer/company');
    if (response['success'] == true) {
      return CompanySettingsModel.fromJson(response['data']);
    } else {
      throw Exception(
          response['message'] ?? 'Failed to load company profile settings');
    }
  }

  Future<CompanySettingsModel> updateSettings(
      Map<String, dynamic> settingsData) async {
    final response = await _apiClient.put('/customer/company', settingsData);
    if (response['success'] == true) {
      return CompanySettingsModel.fromJson(response['data']);
    } else {
      throw Exception(
          response['message'] ?? 'Failed to update company settings');
    }
  }

  // --- BACKUP & RESTORE ---

  Future<Map<String, dynamic>> exportBackupData() async {
    final response = await _apiClient.get('/customer/backup/export');
    if (response['success'] == true) {
      return response['data'] ?? {};
    } else {
      throw Exception(
          response['message'] ?? 'Failed to compile database backup');
    }
  }

  Future<void> restoreBackupData(Map<String, dynamic> backupPayload) async {
    final response =
        await _apiClient.post('/customer/backup/restore', backupPayload);
    if (response['success'] != true) {
      throw Exception(
          response['message'] ?? 'Failed to restore database backup');
    }
  }
}
