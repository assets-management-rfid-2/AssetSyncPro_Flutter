import 'dart:io';

import 'package:excel/excel.dart';
import 'package:path/path.dart';

class RFIDService {
  static List<String> rfidResults = [];

  // Simulate start reading
  static Future<void> startReading(Function(String) onTagRead) async {
    rfidResults = ['EPC1234567890', 'EPC0987654321', 'EPC5678901234'];
    for (var tag in rfidResults) {
      onTagRead(tag);
    }
  }

  static Future<void> stopReading() async {
    // Add stop reading logic if needed
  }

  // Export RFID data to Excel
  static Future<void> exportToExcelUri(
      Uri folderUri, String fileName, List<String> rfidResults) async {
    var excel = Excel.createExcel();
    var sheet = excel['Sheet1'];

    sheet.appendRow(
        [TextCellValue('EPC'), TextCellValue('Count'), TextCellValue('RSSI')]);

    for (var tag in rfidResults) {
      sheet.appendRow([TextCellValue(tag), IntCellValue(1), IntCellValue(70)]);
    }

    String path = Uri.decodeFull(folderUri.path);
    String filePath = join(path, fileName);

    List<int>? fileBytes = excel.save();
    if (fileBytes != null) {
      File(filePath).writeAsBytesSync(fileBytes);
    }
  }
}
