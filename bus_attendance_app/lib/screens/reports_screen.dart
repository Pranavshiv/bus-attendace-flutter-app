import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/attendance.dart';

class ReportsScreen extends StatefulWidget {
  final String token;
  final VoidCallback onLogout;

  ReportsScreen({required this.token, required this.onLogout});

  @override
  _ReportsScreenState createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  List<Map<String, dynamic>> routes = [];
  List<Attendance> report = [];
  bool isLoading = true;
  int? selectedRouteId;
  String date = DateTime.now().toIso8601String().split('T')[0];

  @override
  void initState() {
    super.initState();
    _fetchRoutes();
  }

  Future<void> _fetchRoutes() async {
    setState(() => isLoading = true);
    try {
      final response = await http.get(
        Uri.parse('http://127.0.0.1/bus_attendance_api/api/get_routes.php'),
        headers: {'Authorization': 'Bearer ${widget.token}'},
      );
      print('Routes Status: ${response.statusCode}');
      print('Routes Body: ${response.body}');
      if (response.statusCode == 200) {
        routes = List<Map<String, dynamic>>.from(jsonDecode(response.body));
        selectedRouteId = routes.isNotEmpty ? routes[0]['id'] : null;
        if (selectedRouteId != null) _fetchReport();
      } else {
        throw Exception('Failed to fetch routes: ${response.body}');
      }
    } catch (e, stackTrace) {
      print('Routes error: $e');
      print('Stack trace: $stackTrace');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _fetchReport() async {
    setState(() => isLoading = true);
    try {
      final response = await http.get(
        Uri.parse('http://127.0.0.1/bus_attendance_api/api/generate_report.php?route_id=$selectedRouteId&date=$date'),
        headers: {'Authorization': 'Bearer ${widget.token}'},
      );
      print('Report Status: ${response.statusCode}');
      print('Report Body: ${response.body}');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        report = data.map((json) => Attendance.fromJson(json)).toList();
      } else if (response.statusCode == 404) {
        report = [];
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No attendance data found for this route/date')),
        );
      } else {
        throw Exception('Failed to fetch report: ${response.body}');
      }
    } catch (e, stackTrace) {
      print('Report error: $e');
      print('Stack trace: $stackTrace');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Reports'),
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: widget.onLogout,
          ),
        ],
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : Column(
        children: [
          DropdownButton<int>(
            value: selectedRouteId,
            items: routes.map((route) {
              return DropdownMenuItem<int>(
                value: route['id'],
                child: Text(route['route_name']),
              );
            }).toList(),
            onChanged: (value) {
              setState(() => selectedRouteId = value);
              _fetchReport();
            },
          ),
          Expanded(
            child: report.isEmpty
                ? Center(child: Text('No attendance records available'))
                : ListView.builder(
              itemCount: report.length,
              itemBuilder: (context, index) {
                final record = report[index];
                return ListTile(
                  title: Text(record.studentName ?? 'Unknown'),
                  subtitle: Text('${record.rollNo ?? 'N/A'} - ${record.status ?? 'N/A'} (${record.session ?? 'N/A'})'),
                  trailing: Text('${record.date ?? 'N/A'} ${record.time ?? 'N/A'}'),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}