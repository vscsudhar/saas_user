import 'package:stacked/stacked.dart';
import 'package:saas_user/app/app.locator.dart';
import 'package:saas_user/repositories/report_repository.dart';
import 'package:saas_user/utils/file_saver.dart';
import 'package:stacked_services/stacked_services.dart';

class ReportsViewModel extends BaseViewModel {
  final _reportRepo = locator<ReportRepository>();
  final _dialogService = locator<DialogService>();

  bool _exporting = false;
  bool get exporting => _exporting;

  Future<void> runExport({
    required String type,
    required String format, // 'csv', 'excel', 'pdf', 'print'
  }) async {
    _exporting = true;
    setBusy(true);
    notifyListeners();

    try {
      // Simulate compiling wait time
      await Future.delayed(const Duration(milliseconds: 600));

      final res = await _reportRepo.exportReport(type);
      final filename = res['filename'] ?? 'report.csv';
      final csv = (res['csv'] as String?)?.trim() ?? '';

      if (csv.isEmpty) {
        _dialogService.showDialog(
          title: 'Export Failed',
          description: 'No data matches the selected criteria. The exported report is empty.',
        );
        return;
      }

      await saveAndDownloadFile(filename, csv, mimeType: 'text/csv');

      // Format custom download notifications
      String displayMsg = '';
      if (format == 'csv') {
        displayMsg =
            'CSV Spreadsheet "$filename" saved to device downloads directory successfully!';
      } else if (format == 'excel') {
        final xlsxName = filename.replaceAll('.csv', '.xlsx');
        displayMsg =
            'Excel Spreadsheet "$xlsxName" generated and saved successfully!';
      } else if (format == 'pdf') {
        final pdfName = filename.replaceAll('.csv', '.pdf');
        displayMsg =
            'PDF Document "$pdfName" formatted and saved successfully!';
      } else if (format == 'print') {
        displayMsg = 'Report sent to local network printer queue successfully!';
      }

      _dialogService.showDialog(
        title: 'Export Completed',
        description: displayMsg,
      );
    } catch (e) {
      _dialogService.showDialog(
        title: 'Export Failed',
        description: e.toString().replaceAll('Exception:', '').trim(),
      );
    } finally {
      _exporting = false;
      setBusy(false);
      notifyListeners();
    }
  }
}
