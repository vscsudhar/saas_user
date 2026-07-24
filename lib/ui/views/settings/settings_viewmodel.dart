import 'dart:convert';
import 'package:stacked/stacked.dart';
import 'package:saas_user/app/app.locator.dart';
import 'package:saas_user/repositories/settings_repository.dart';
import 'package:saas_user/utils/file_saver.dart';
import 'package:stacked_services/stacked_services.dart';

class SettingsViewModel extends BaseViewModel {
  final _settingsRepo = locator<SettingsRepository>();
  final _dialogService = locator<DialogService>();

  CompanySettingsModel? _settings;
  CompanySettingsModel? get settings => _settings;

  // Local configs
  String _activeLanguage = 'en';
  String get activeLanguage => _activeLanguage;

  String _activeTheme = 'dark';
  String get activeTheme => _activeTheme;

  String _printerPort = 'Network Port (TCP 9100)';
  String get printerPort => _printerPort;

  String _invoiceTemplate = 'thermal';
  String get invoiceTemplate => _invoiceTemplate;

  Future<void> init() async {
    setBusy(true);
    await loadSettings();
    setBusy(false);
  }

  Future<void> loadSettings() async {
    try {
      _settings = await _settingsRepo.getSettings();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> updateCompanyProfile({
    required String name,
    required String email,
    required String phone,
    required String address,
    required String gst,
    required String currency,
  }) async {
    setBusy(true);
    try {
      final updated = await _settingsRepo.updateSettings({
        'name': name,
        'email': email,
        'phone': phone,
        'address': address,
        'gst': gst,
        'currency': currency,
      });
      _settings = updated;
      _dialogService.showDialog(
        title: 'Settings Saved',
        description: 'Company profile configuration updated successfully.',
      );
    } catch (e) {
      _dialogService.showDialog(
        title: 'Failed to Save',
        description: e.toString().replaceAll('Exception:', '').trim(),
      );
    } finally {
      setBusy(false);
    }
  }

  void updateDeviceSettings({
    String? language,
    String? theme,
    String? printer,
    String? template,
  }) {
    if (language != null) _activeLanguage = language;
    if (theme != null) _activeTheme = theme;
    if (printer != null) _printerPort = printer;
    if (template != null) _invoiceTemplate = template;
    notifyListeners();

    _dialogService.showDialog(
      title: 'Local Preferences Updated',
      description: 'System cache updated successfully.',
    );
  }

  // --- DATABASE BACKUP & RESTORE ---

  Future<void> triggerBackupExport() async {
    setBusy(true);
    try {
      final backup = await _settingsRepo.exportBackupData();
      if (backup.isEmpty) {
        _dialogService.showDialog(
          title: 'Backup Failed',
          description: 'No data exists to export. The backup file is empty.',
        );
        return;
      }
      final String jsonStr = jsonEncode(backup);
      await saveAndDownloadFile(
        'saas_backup_${DateTime.now().millisecondsSinceEpoch}.json',
        jsonStr,
        mimeType: 'application/json',
      );

      _dialogService.showDialog(
        title: 'Backup Created Successfully',
        description:
            'Database tables categories, products, customers, and transactions packed. Backup JSON Length: ${jsonStr.length} characters.',
      );
    } catch (e) {
      _dialogService.showDialog(
        title: 'Backup Failed',
        description: e.toString(),
      );
    } finally {
      setBusy(false);
    }
  }

  Future<void> triggerBackupRestore(String jsonRaw) async {
    if (jsonRaw.trim().isEmpty) return;
    setBusy(true);

    try {
      final Map<String, dynamic> backupPayload = jsonDecode(jsonRaw.trim());
      await _settingsRepo.restoreBackupData(backupPayload);

      _dialogService.showDialog(
        title: 'Restore Completed',
        description:
            'Multi-tenant database tables restored successfully! System is synced.',
      );
      await loadSettings();
    } catch (e) {
      _dialogService.showDialog(
        title: 'Restore Failed',
        description: 'Invalid JSON backup format: $e',
      );
    } finally {
      setBusy(false);
    }
  }
}
