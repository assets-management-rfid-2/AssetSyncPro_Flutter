import 'package:assetsyncpro/database/database_helper.dart'; // Correct import style
import 'package:assetsyncpro/fragments/export/export_fragment.dart';
import 'package:assetsyncpro/fragments/rfid/rfid_settings_fragment.dart';
import 'package:assetsyncpro/fragments/rfid/tag_manage_fragment.dart';
import 'package:assetsyncpro/fragments/rfid/tag_scan_fragment.dart';
import 'package:assetsyncpro/models/rfid/tag_scan_model.dart';
import 'package:assetsyncpro/providers/rfid_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Import for MethodChannel
import 'package:provider/provider.dart';

class RFIDReaderScreen extends StatefulWidget {
  const RFIDReaderScreen({Key? key}) : super(key: key);

  @override
  _RFIDReaderScreenState createState() => _RFIDReaderScreenState();
}

class _RFIDReaderScreenState extends State<RFIDReaderScreen> {
  int _currentIndex = 0;
  bool _isReading = false; // Track if RFID reading is in progress
  List<TagScanModel> _rfidResults = []; // Store the scanned RFID tags
  bool _hasShownNavigationConfirmation =
      false; // Track if the navigation confirmation dialog has been shown

  late List<Widget> _fragments; // Initialize the fragments list in initState

  final DatabaseHelper _databaseHelper = DatabaseHelper();

  @override
  void initState() {
    super.initState();
    _fragments = [
      TagScanFragment(isReading: () => _isReading, rfidResults: _rfidResults),
      TagManageFragment(),
      RFIDSettingsFragment(),
      ExportFragment(),
    ];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<RfidProvider>(context, listen: false).initRfid();
    });

    // Listen for status updates
    const channel = MethodChannel('com.example.rfid/usdk');
    channel.setMethodCallHandler((call) async {
      if (call.method == 'statusUpdate') {
        final message = call.arguments as String;
        print("Status update: $message");
      } else if (call.method == 'startReading') {
        setState(() {
          _isReading = true;
          print("RFID reading started: $_isReading");
        });
      } else if (call.method == 'stopReading') {
        setState(() {
          _isReading = false;
          print("RFID reading stopped: $_isReading");
        });
      }
    });
  }

  Future<void> _saveData() async {
    if (_rfidResults.isNotEmpty) {
      for (var tag in _rfidResults) {
        await _databaseHelper.insertData({'data': tag.toJson().toString()});
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data saved successfully!')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No data to save!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (_isReading) {
          _showStopReadingDialog(context);
          return false; // Prevent navigation
        }
        return true; // Allow navigation
      },
      child: Scaffold(
        appBar: AppBar(title: Text('RFID Reader')),
        body: _fragments[_currentIndex],
        bottomNavigationBar: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          currentIndex: _currentIndex,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.scanner), label: 'Scan'),
            BottomNavigationBarItem(
                icon: Icon(Icons.manage_accounts), label: 'Manage Tags'),
            BottomNavigationBarItem(
                icon: Icon(Icons.settings), label: 'Settings'),
            BottomNavigationBarItem(
                icon: Icon(Icons.download_for_offline), label: 'Export Data'),
          ],
          onTap: (index) {
            if (_isReading) {
              _showStopReadingDialog(context);
            } else {
              if (!_hasShownNavigationConfirmation) {
                _showNavigationConfirmationDialog(context, index);
              } else {
                setState(() {
                  _currentIndex = index;
                });
              }
            }
          },
        ),
        floatingActionButton: _currentIndex == 0
            ? FloatingActionButton(
                onPressed: _isReading ? null : _saveData,
                backgroundColor: Colors.green, // Suitable color
                child: const Icon(Icons.save),
              )
            : null,
      ),
    );
  }

  void _showStopReadingDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Stop Reading?'),
          content: const Text(
              'You are currently reading RFID tags. Do you want to stop reading?'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Stop'),
              onPressed: () {
                _stopReading();
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void _stopReading() {
    const channel = MethodChannel('com.example.rfid/usdk');
    channel.invokeMethod('stopReading');
    setState(() {
      _isReading = false;
      print("RFID reading stopped: $_isReading");
    });
  }

  void _showNavigationConfirmationDialog(BuildContext context, int index) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Navigate Away?'),
          content: const Text(
              'Do you want to clear the scanned data or keep it in the table?'),
          actions: <Widget>[
            TextButton(
              child: const Text('Clear'),
              onPressed: () {
                _clearTable();
                setState(() {
                  _currentIndex = index;
                  _hasShownNavigationConfirmation = true;
                });
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Keep'),
              onPressed: () {
                setState(() {
                  _currentIndex = index;
                  _hasShownNavigationConfirmation = true;
                });
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void _clearTable() {
    setState(() {
      _rfidResults.clear();
    });
  }
}
