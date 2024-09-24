import 'dart:io'; // Required for file handling

import 'package:assetsyncpro/services/rfid/rfid_service.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // For timestamp formatting
import 'package:permission_handler/permission_handler.dart'; // Permission handler for storage access
import 'package:shared_preferences/shared_preferences.dart';

class ExportFragment extends StatefulWidget {
  @override
  _ExportFragmentState createState() => _ExportFragmentState();
}

class _ExportFragmentState extends State<ExportFragment> {
  final TextEditingController _fileNameController = TextEditingController();
  Uri? _selectedFolderUri;
  String _exportedFilePath = '';
  int _recordCount = 0;
  bool _isExportEnabled = false; // Track if the Export button should be enabled
  String? _defaultSaveLocation;

  @override
  void initState() {
    super.initState();
    _loadDefaultSaveLocation();
  }

  // Load default save location from shared preferences
  Future<void> _loadDefaultSaveLocation() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _defaultSaveLocation = prefs.getString('defaultSaveLocation') ??
          '/storage/emulated/0/Download'; // Default to Downloads if not set
      _selectedFolderUri = Uri.parse(_defaultSaveLocation!);
    });
    _checkIfExportEnabled();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        // Wrap the content in a scrollable widget to prevent overflow
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Export RFID Data',
                style:
                    TextStyle(fontSize: 20, backgroundColor: Colors.blueAccent),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              _buildInstructions(),
              const SizedBox(height: 16),
              _buildFileNameInput(),
              const SizedBox(height: 16),
              _buildFolderSelection(),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ElevatedButton(
                    onPressed: _browseFolder,
                    child: const Text('Browse Folder'),
                  ),
                  ElevatedButton(
                    onPressed: _isExportEnabled ? _exportToExcel : null,
                    style:
                        ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    child: const Text('Export to Excel'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (_exportedFilePath.isNotEmpty)
                _buildFileInfo(), // Display metadata of created file
            ],
          ),
        ),
      ),
    );
  }

  // Instructions for the user
  Widget _buildInstructions() {
    return const Text(
      '1. Enter the file name.\n2. Browse to select the folder.\n3. Click "Export to Excel" to save the file.',
      style: TextStyle(fontSize: 16),
    );
  }

  // Input for file name
  Widget _buildFileNameInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Enter file name:', style: TextStyle(fontSize: 16)),
        TextField(
          controller: _fileNameController,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            hintText: 'Enter Excel file name',
          ),
          onTap: () {
            if (_fileNameController.text == 'Enter Excel file name') {
              _fileNameController.clear(); // Clear placeholder when clicked
            }
          },
          onChanged: (text) {
            _checkIfExportEnabled();
          },
          onEditingComplete: () {
            if (_fileNameController.text.isEmpty) {
              _fileNameController.text =
                  'Enter Excel file name'; // Restore placeholder
            }
          },
        ),
      ],
    );
  }

  // Folder selection for exporting the file
  Widget _buildFolderSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Select folder to save the file:',
            style: TextStyle(fontSize: 16)),
        Text(
          _selectedFolderUri?.toString() ?? 'No folder selected',
          style: const TextStyle(fontSize: 14, color: Colors.grey),
        ),
      ],
    );
  }

  // Metadata display of exported file
  Widget _buildFileInfo() {
    File file = File(_exportedFilePath);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(thickness: 2), // Add line separator
        const SizedBox(height: 8),
        const Text(
          'File Information:',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text('File Path: $_exportedFilePath',
            style: const TextStyle(fontSize: 14)),
        const SizedBox(height: 4),
        Text('File Size: ${file.lengthSync()} bytes',
            style: const TextStyle(fontSize: 14)),
        const SizedBox(height: 4),
        Text('Number of records exported: $_recordCount',
            style: const TextStyle(fontSize: 14)),
      ],
    );
  }

  // Browse for folder
  Future<void> _browseFolder() async {
    String? uri = await FilePicker.platform.getDirectoryPath();
    if (uri != null) {
      setState(() {
        _selectedFolderUri = Uri.parse(uri);
      });
      _checkIfExportEnabled();
    }
  }

  // Check if Export button should be enabled
  void _checkIfExportEnabled() {
    setState(() {
      _isExportEnabled =
          _fileNameController.text.isNotEmpty && _selectedFolderUri != null;
    });
  }

  // Export to Excel
  Future<void> _exportToExcel() async {
    String fileName = _fileNameController.text.trim();
    if (fileName.isEmpty || _selectedFolderUri == null) {
      // ToDo: Logging support
      //_showErrorDialog('Please enter a file name and select a folder.');
      return;
    }

    // Request storage permission
    PermissionStatus status = await Permission.storage.request();

    if (status.isGranted) {
      try {
        fileName = fileName.replaceAll(RegExp(r'\W+'), '_');
        String timestamp = DateFormat('yyyyMMdd_HHmmss')
            .format(DateTime.now()); // Format the current time
        String fullFileName = 'RFID_${fileName}_$timestamp.xlsx';

        // Define the full path for the file
        String fullPath =
            Uri.decodeFull(_selectedFolderUri!.path) + '/$fullFileName';

        // Use the existing RFIDService to export the data
        await RFIDService.exportToExcelUri(_selectedFolderUri!, fullFileName);

        setState(() {
          _exportedFilePath = fullPath;
          _recordCount =
              RFIDService.rfidResults.length; // Track number of records
        });

        _showSuccessDialog('RFID data successfully exported to $fullPath.');
      } catch (e) {
        // ToDo: Logging support
        //_showErrorDialog('Failed to export data: $e');
      }
    } else {
      // ToDo: Logging support
      //_showErrorDialog('Storage permission is required to export the file.');
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context), child: const Text('OK')),
        ],
      ),
    );
  }

  void _showSuccessDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Success'),
        content: Text(message),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context), child: const Text('OK')),
        ],
      ),
    );
  }
}
