import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'record_details_screen.dart'; // Import the new screen

class CrudScreen extends StatefulWidget {
  const CrudScreen({super.key});

  @override
  _CrudScreenState createState() => _CrudScreenState();
}

class _CrudScreenState extends State<CrudScreen> {
  final String baseUrl = 'http://13.74.133.79:3000/api';
  List<dynamic> records = [];
  int totalRecords = 0;
  int currentPage = 1;
  int pageSize = 5; // Update to fetch 5 records each time

  Future<void> fetchRecords(int page) async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/fetchAll?page=$page&limit=$pageSize'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          records = data['records'];
          totalRecords = data['totalRecords'];
          currentPage = page;
        });
      } else {
        throw Exception('Failed to load records');
      }
    } catch (e) {
      // Handle the error, e.g., show a snackbar or dialog
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<void> createRecord() async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/create'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, String>{
          'AssetId': '21',
          'QR_Serial': '11122',
          'Description': 'New Desk',
          'DescriptionAR': 'مكتب جديد',
        }),
      );
      if (response.statusCode == 200) {
        fetchRecords(currentPage);
      } else {
        throw Exception('Failed to create record');
      }
    } catch (e) {
      // Handle the error, e.g., show a snackbar or dialog
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<void> updateRecord(String id) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/update'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, String>{
          '_id': id,
          'Description': 'Updated Desk',
          'DescriptionAR': 'مكتب محدث',
        }),
      );
      if (response.statusCode == 200) {
        fetchRecords(currentPage);
      } else {
        throw Exception('Failed to update record');
      }
    } catch (e) {
      // Handle the error, e.g., show a snackbar or dialog
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<void> deleteRecord(String id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/delete'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, String>{
          '_id': id,
        }),
      );
      if (response.statusCode == 200) {
        fetchRecords(currentPage);
      } else {
        throw Exception('Failed to delete record');
      }
    } catch (e) {
      // Handle the error, e.g., show a snackbar or dialog
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CRUD Operations'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () => fetchRecords(1),
                  child: const Text('Fetch All'),
                ),
                ElevatedButton(
                  onPressed: createRecord,
                  child: const Text('Create'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text('Total Records: $totalRecords'),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: records.length,
                itemBuilder: (context, index) {
                  final record = records[index];
                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              RecordDetailsScreen(record: record),
                        ),
                      );
                    },
                    child: Card(
                      child: ListTile(
                        title: Text(record['Description'] ?? 'No Description'),
                        subtitle: Text(
                            record['DescriptionAR'] ?? 'No Description AR'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () => updateRecord(record['_id']),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () => deleteRecord(record['_id']),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: currentPage > 1
                      ? () => fetchRecords(currentPage - 1)
                      : null,
                  child: const Text('Previous'),
                ),
                ElevatedButton(
                  onPressed: currentPage * pageSize < totalRecords
                      ? () => fetchRecords(currentPage + 1)
                      : null,
                  child: const Text('Next'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
