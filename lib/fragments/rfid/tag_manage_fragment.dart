import 'package:flutter/material.dart';

class TagManageFragment extends StatelessWidget {
  const TagManageFragment({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              'Manage RFID Tags',
              style: TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: 10, // Simulated tag count
                itemBuilder: (context, index) {
                  return ListTile(
                    title: Text('Tag $index'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () {
                        // Handle tag removal
                      },
                    ),
                  );
                },
              ),
            ),
            ElevatedButton(
              onPressed: () {
                // Handle adding new tag
              },
              child: const Text('Add New Tag'),
            ),
          ],
        ),
      ),
    );
  }
}
