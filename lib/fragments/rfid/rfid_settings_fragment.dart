import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RFIDSettingsFragment extends StatefulWidget {
  const RFIDSettingsFragment({Key? key}) : super(key: key);

  @override
  _RFIDSettingsFragmentState createState() => _RFIDSettingsFragmentState();
}

class _RFIDSettingsFragmentState extends State<RFIDSettingsFragment> {
  final TextEditingController _saveLocationController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadDefaultSaveLocation();
  }

  // Load the saved default save location from shared preferences
  Future<void> _loadDefaultSaveLocation() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? savedLocation = prefs.getString('defaultSaveLocation');
    if (savedLocation != null) {
      setState(() {
        _saveLocationController.text = savedLocation;
      });
    } else {
      // Set default location to Downloads if none is set
      _saveLocationController.text = '/storage/emulated/0/Download';
    }
  }

  // Save the default save location to shared preferences
  Future<void> _saveDefaultSaveLocation() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('defaultSaveLocation', _saveLocationController.text);
  }

  // Browse for a folder and update the text field
  Future<void> _browseFolder() async {
    String? uri = await FilePicker.platform.getDirectoryPath();
    if (uri != null) {
      setState(() {
        _saveLocationController.text = uri;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'RFID Reader Settings',
                style: TextStyle(fontSize: 20),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _saveLocationController,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'Default Save Location',
                      ),
                    ),
                  ),
                  const SizedBox(
                      width: 8), // Space between text field and button
                  ElevatedButton(
                    onPressed: _browseFolder, // Browse folder function
                    child: const Text('Browse'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () async {
                  await _saveDefaultSaveLocation();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Settings Saved')),
                  );
                },
                child: const Text('Save Settings'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
