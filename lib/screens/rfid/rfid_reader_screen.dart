import 'package:assetsyncpro/fragments/export/export_fragment.dart';
import 'package:assetsyncpro/fragments/rfid/rfid_settings_fragment.dart';
import 'package:assetsyncpro/fragments/rfid/tag_manage_fragment.dart';
import 'package:assetsyncpro/fragments/rfid/tag_scan_fragment.dart';
import 'package:flutter/material.dart';

class RFIDReaderScreen extends StatefulWidget {
  const RFIDReaderScreen({Key? key}) : super(key: key);

  @override
  _RFIDReaderScreenState createState() => _RFIDReaderScreenState();
}

class _RFIDReaderScreenState extends State<RFIDReaderScreen> {
  int _currentIndex = 0;

  final List<Widget> _fragments = [
    TagScanFragment(),
    TagManageFragment(),
    RFIDSettingsFragment(),
    ExportFragment(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('RFID Reader')),
      body: _fragments[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.scanner),
            label: 'Scan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.manage_accounts),
            label: 'Manage Tags',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.download_for_offline),
            label: 'Export Data',
          ),
        ],
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}
