import 'dart:async';
import 'dart:math';

import 'package:assetsyncpro/services/rfid/rfid_service.dart';
import 'package:flutter/material.dart';

class TagScanFragment extends StatefulWidget {
  @override
  _TagScanFragmentState createState() => _TagScanFragmentState();
}

class _TagScanFragmentState extends State<TagScanFragment> {
  List<String> _rfidResults = RFIDService.rfidResults;
  int totalTags = 0;
  int uniqueTags = 0;
  bool _isReading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              const Text(
                'RFID Tag Scanning',
                style: TextStyle(fontSize: 20),
              ),
              const SizedBox(height: 20),
              _buildControlButtons(),
              const SizedBox(height: 20),
              _buildInfoCards(),
              const SizedBox(height: 20),
              _buildTagTable(),
            ],
          ),
        ),
      ),
    );
  }

  // Info Cards for Total and Unique Tags
  Widget _buildInfoCards() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildCard('Total Tags', totalTags.toString()),
        _buildCard('Unique Tags', uniqueTags.toString()),
      ],
    );
  }

  Widget _buildCard(String title, String value) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(title, style: const TextStyle(fontSize: 18)),
            Text(value,
                style:
                    const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  // Control Buttons (Start and Stop in a Row)
  Widget _buildControlButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        ElevatedButton(
          onPressed: _isReading ? null : _startScanning,
          style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
          child: const Text('Start Scanning'),
        ),
        ElevatedButton(
          onPressed: _isReading ? _stopScanning : null,
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          child: const Text('Stop Scanning'),
        ),
      ],
    );
  }

  // Tag Table
  Widget _buildTagTable() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: const [
          DataColumn(label: Text('EPC')),
          DataColumn(label: Text('Count')),
          DataColumn(label: Text('RSSI')),
        ],
        rows: _rfidResults.isEmpty
            ? [
                // Add a single row indicating no data is available
                DataRow(cells: [
                  DataCell(Text('No RFID tags found')),
                  DataCell(Text('-')),
                  DataCell(Text('-')),
                ])
              ]
            : _rfidResults
                .map((tag) => DataRow(cells: [
                      DataCell(Text(tag)),
                      DataCell(Text('${_getTagCount(tag)}')),
                      DataCell(Text('${_getRSSI()}')),
                    ]))
                .toList(),
      ),
    );
  }

  // Simulate Start Scanning
  Future<void> _startScanning() async {
    setState(() {
      _isReading = true;
      _rfidResults.clear();
      totalTags = 0;
      uniqueTags = 0;
    });

    Random random = Random();
    int numTags = random.nextInt(101) + 100; // 100 to 200 tags
    int scanDuration = random.nextInt(41) + 20; // 20 to 60 seconds
    int delayBetweenTags = (scanDuration * 1000) ~/ numTags;

    Set<String> uniqueTagSet = {}; // Keep track of unique tags

    for (int i = 0; i < numTags; i++) {
      if (!_isReading) break;

      String tag = 'EPC${random.nextInt(999999999)}'; // Generate random EPC
      _onRFIDRead(tag);

      // Ensure some duplicate tags to simulate realistic scanning
      if (i % 5 != 0 || uniqueTagSet.length < numTags / 2) {
        uniqueTagSet.add(tag);
      } else {
        tag = uniqueTagSet.elementAt(random.nextInt(uniqueTagSet.length));
      }

      await Future.delayed(Duration(milliseconds: delayBetweenTags));
    }

    _stopScanning();
  }

  // Simulate RFID Tag Reading
  void _onRFIDRead(String tag) {
    setState(() {
      _rfidResults.add(tag);
      totalTags++;
      uniqueTags = _rfidResults.toSet().length;
    });
  }

  // Stop Scanning
  void _stopScanning() {
    setState(() {
      _isReading = false;
    });
    RFIDService.stopReading();
    //RFIDService.rfidResults = _rfidResults;
  }

  // Get tag count for specific tag
  int _getTagCount(String tag) {
    return _rfidResults.where((t) => t == tag).length;
  }

  // Simulate RSSI value
  int _getRSSI() {
    return 70 + _rfidResults.length % 10;
  }
}
