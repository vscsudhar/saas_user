import 'dart:io';

Future<void> saveAndDownloadFile(String filename, String content, {String mimeType = 'text/plain'}) async {
  try {
    final file = File(filename);
    await file.writeAsString(content);
  } catch (e) {
    print('Failed to save file on mobile: $e');
  }
}
