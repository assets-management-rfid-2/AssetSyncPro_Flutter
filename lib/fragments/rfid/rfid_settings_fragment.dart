import 'package:flutter/material.dart';

class RFIDSettingsFragment extends StatelessWidget {
  const RFIDSettingsFragment({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              'RFID Reader Settings',
              style: TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 16),
            TextField(
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Output Power',
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                // Save settings logic here
              },
              child: const Text('Save Settings'),
            ),
          ],
        ),
      ),
    );
  }
}
