import 'dart:math'; // Import the dart:math library for Random

import 'package:assetsyncpro/models/rfid/tag_scan_model.dart';
import 'package:faker/faker.dart'; // Import the faker package
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class TagScanFragment extends StatefulWidget {
  final bool Function() isReading;

  const TagScanFragment({Key? key, required this.isReading}) : super(key: key);

  @override
  _TagScanFragmentState createState() => _TagScanFragmentState();
}

class _TagScanFragmentState extends State<TagScanFragment> {
  List<TagScanModel> _rfidResults = [];
  int totalTags = 0;
  int uniqueTags = 0;
  String _statusMessage = '';
  bool _isTestMode = false; // Track if test mode is enabled

  static const platform = MethodChannel('com.example.rfid/usdk');

  @override
  void initState() {
    super.initState();
    _setupMethodCallHandler();
    _initRfid();
  }

  void _setupMethodCallHandler() {
    platform.setMethodCallHandler((call) async {
      print("Method call received: ${call.method}");
      switch (call.method) {
        case 'statusUpdate':
          setState(() {
            _statusMessage = call.arguments;
          });
          print("Status update: $_statusMessage");
          break;
        case 'onTagRead':
          _onRFIDRead(TagScanModel(
            epc: call.arguments['epc'] ?? '',
            rssi: int.tryParse(call.arguments['rssi'] ?? '0') ?? 0,
            count: 1,
          ));
          break;
      }
    });
  }

  Future<void> _initRfid() async {
    try {
      print("Initializing RFID...");
      final bool result = await platform.invokeMethod('initRfid');
      print('RFID Initialization result: $result');
    } on PlatformException catch (e) {
      print("Failed to init RFID: '${e.message}'.");
      //_showErrorDialog("Failed to init RFID: ${e.message}");
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (widget.isReading()) {
          _showStopReadingDialog(context);
          return false; // Prevent navigation
        }
        return true; // Allow navigation
      },
      child: Scaffold(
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
                Text('Status: $_statusMessage'),
                const SizedBox(height: 20),
                SwitchListTile(
                  title: const Text('Test Mode Simulation'),
                  value: _isTestMode,
                  onChanged: (value) {
                    setState(() {
                      _isTestMode = value;
                    });
                  },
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
      ),
    );
  }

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

  Widget _buildControlButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        ElevatedButton(
          onPressed: widget.isReading() ? null : _startScanning,
          style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
          child: const Text('Start Scanning'),
        ),
        ElevatedButton(
          onPressed: widget.isReading() ? _stopScanning : null,
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          child: const Text('Stop Scanning'),
        ),
      ],
    );
  }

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
                DataRow(cells: [
                  DataCell(Text('No RFID tags found')),
                  DataCell(Text('-')),
                  DataCell(Text('-')),
                ])
              ]
            : _rfidResults
                .map((tag) => DataRow(cells: [
                      DataCell(Text(tag.epc)),
                      DataCell(Text('${tag.count}')),
                      DataCell(Text('${tag.rssi}')),
                    ]))
                .toList(),
      ),
    );
  }

  Future<void> _startScanning() async {
    setState(() {
      _rfidResults.clear();
      totalTags = 0;
      uniqueTags = 0;
    });

    if (_isTestMode) {
      _populateTestData();
      return;
    }

    try {
      print("Starting RFID reading...");
      await platform.invokeMethod('startReading');
    } on PlatformException catch (e) {
      print("Failed to start RFID reading: '${e.message}'.");
      //_showErrorDialog("Failed to start RFID reading: ${e.message}");
    }
  }

  void _stopScanning() {
    print("Stopping RFID reading...");
    platform.invokeMethod('stopReading');
  }

  void _onRFIDRead(TagScanModel tag) {
    setState(() {
      int existingIndex = _rfidResults.indexWhere((t) => t.epc == tag.epc);
      if (existingIndex != -1) {
        _rfidResults[existingIndex].count++;
      } else {
        _rfidResults.add(tag);
        uniqueTags++;
      }
      totalTags++;
    });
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
                _stopScanning();
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void _populateTestData() {
    final faker = Faker();
    final random = Random();
    final int numberOfTags =
        random.nextInt(10) + 1; // Random number of tags between 1 and 10

    setState(() {
      _rfidResults = List.generate(numberOfTags, (index) {
        final epc = faker.randomGenerator
            .fromPatternToHex(['##########']); // Generate a realistic EPC value
        final rssi =
            -random.nextInt(100); // Random RSSI value between -1 and -99
        final count =
            random.nextInt(5) + 1; // Random count value between 1 and 5
        return TagScanModel(epc: epc, rssi: rssi, count: count);
      });
      totalTags = _rfidResults.fold(0, (sum, tag) => sum + tag.count);
      uniqueTags = _rfidResults.length;
    });
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Error'),
          content: Text(message),
          actions: <Widget>[
            TextButton(
              child: Text('OK'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }
}
