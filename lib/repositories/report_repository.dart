import 'package:saas_user/app/app.locator.dart';
import 'package:saas_user/services/api_client.dart';

class ReportRepository {
  final _apiClient = locator<ApiClient>();

  Future<Map<String, dynamic>> exportReport(String type) async {
    final response =
        await _apiClient.get('/customer/reports/export?type=$type');
    if (response['success'] == true) {
      return {
        'filename': response['filename'] ?? 'report.csv',
        'csv': response['csv'] ?? '',
      };
    } else {
      throw Exception(response['message'] ?? 'Failed to export reports');
    }
  }
}
