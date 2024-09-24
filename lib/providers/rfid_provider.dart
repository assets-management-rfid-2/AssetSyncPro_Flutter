import 'package:assetsyncpro/models/rfid/tag_scan_model.dart';
import 'package:assetsyncpro/services/rfid/rfid_service.dart';
import 'package:flutter/foundation.dart';

class RfidProvider with ChangeNotifier {
  final List<TagScanModel> _tags = [];
  bool _isReading = false;
  String? _error;

  List<TagScanModel> get tags => _tags;
  bool get isReading => _isReading;
  String? get error => _error;

  Future<void> initRfid() async {
    try {
      await RFIDService.initRfid();
    } catch (e) {
      _error = 'Failed to initialize RFID: $e';
      notifyListeners();
    }
  }

  Future<void> startReading() async {
    _isReading = true;
    _tags.clear();
    _error = null;
    notifyListeners();

    try {
      await RFIDService.startReading((tag) {
        _addTag(tag);
      });
    } catch (e) {
      _error = 'Error during RFID reading: $e';
      _isReading = false;
      notifyListeners();
    }
  }

  Future<void> stopReading() async {
    try {
      await RFIDService.stopReading();
    } catch (e) {
      _error = 'Error stopping RFID reading: $e';
    } finally {
      _isReading = false;
      notifyListeners();
    }
  }

  void _addTag(TagScanModel newTag) {
    final existingTagIndex = _tags.indexWhere((tag) => tag.epc == newTag.epc);
    if (existingTagIndex != -1) {
      _tags[existingTagIndex].count++;
    } else {
      _tags.add(newTag);
    }
    notifyListeners();
  }
}
