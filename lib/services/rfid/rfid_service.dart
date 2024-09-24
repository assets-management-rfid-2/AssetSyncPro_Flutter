import 'dart:async';
import 'dart:io';

import 'package:assetsyncpro/models/rfid/tag_scan_model.dart';
import 'package:excel/excel.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart';

class RFIDService {
  static const platform = MethodChannel('com.example.rfid/usdk');
  static List<TagScanModel> rfidResults = [];
  static bool isReading = false;

  static Future<void> initRfid() async {
    try {
      final bool result = await platform.invokeMethod('initRfid');
      print('RFID Initialization: $result');
    } on PlatformException catch (e) {
      print("Failed to init RFID: '${e.message}'.");
      throw Exception('Failed to initialize RFID');
    }
  }

  static Future<void> startReading(Function(TagScanModel) onTagRead) async {
    if (isReading) return;

    isReading = true;
    rfidResults.clear();

    try {
      await platform.invokeMethod('startReading');
      platform.setMethodCallHandler((call) async {
        if (call.method == 'onTagRead') {
          final String epc = call.arguments['epc'];
          final int rssi = call.arguments['rssi'];
          final tagScan = TagScanModel(epc: epc, count: 1, rssi: rssi);
          rfidResults.add(tagScan);
          onTagRead(tagScan);
        }
      });
    } on PlatformException catch (e) {
      print("Failed to start RFID reading: '${e.message}'.");
      isReading = false;
      throw Exception('Failed to start RFID reading');
    }
  }

  static Future<void> stopReading() async {
    if (!isReading) return;

    try {
      await platform.invokeMethod('stopReading');
      isReading = false;
      platform.setMethodCallHandler(null);
    } on PlatformException catch (e) {
      print("Failed to stop RFID reading: '${e.message}'.");
      throw Exception('Failed to stop RFID reading');
    }
  }

  static Future<void> exportToExcelUri(Uri folderUri, String fileName) async {
    var excel = Excel.createExcel();
    var sheet = excel['Sheet1'];

    sheet.appendRow(
        [TextCellValue('EPC'), TextCellValue('Count'), TextCellValue('RSSI')]);

    for (var tag in rfidResults) {
      sheet.appendRow([
        TextCellValue(tag.epc),
        IntCellValue(tag.count),
        IntCellValue(tag.rssi)
      ]);
    }

    String path = Uri.decodeFull(folderUri.path);
    String filePath = join(path, fileName);

    List<int>? fileBytes = excel.save();
    if (fileBytes != null) {
      File(filePath).writeAsBytesSync(fileBytes);
    } else {
      throw Exception('Failed to generate Excel file');
    }
  }
}
