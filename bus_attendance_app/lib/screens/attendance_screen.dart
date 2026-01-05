import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/student.dart';
import '../models/attendance.dart';

class AttendanceScreen extends StatefulWidget {
  final String token;
  final int routeId;
  final VoidCallback onLogout;

  AttendanceScreen({required this.token, required this.routeId, required this.onLogout});

  @override
  _AttendanceScreenState createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  List<Student> students = [];
  List<Attendance> attendanceRecords = [];
  bool isLoading = true;
  String session = 'Morning';
  String date = DateTime.now().toIso8601String().split('T')[0];

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => isLoading = true);
    try {
      // Fetch students
      final studentsResponse = await http.get(
        Uri.parse('http://127.0.0.1/bus_attendance_api/api/get_students.php?route_id=${widget.routeId}'),
        headers: {'Authorization': 'Bearer ${widget.token}'},
      );
      print('Students Status: ${studentsResponse.statusCode}');
      print('Students Body: ${studentsResponse.body}');
      if (studentsResponse.statusCode == 200) {
        final List<dynamic> data = jsonDecode(studentsResponse.body);
        students = data.map((json) => Student.fromJson(json)).toList();
      } else {
        throw Exception('Failed to fetch students: ${studentsResponse.body}');
      }

      // Fetch attendance
      final attendanceResponse = await http.get(
        Uri.parse('http://127.0.0.1/bus_attendance_api/api/get_attendance.php?date=$date'),
        headers: {'Authorization': 'Bearer ${widget.token}'},
      );
      print('Attendance Status: ${attendanceResponse.statusCode}');
      print('Attendance Body: ${attendanceResponse.body}');
      if (attendanceResponse.statusCode == 200) {
        final List<dynamic> data = jsonDecode(attendanceResponse.body);
        attendanceRecords = data.map((json) => Attendance.fromJson(json)).toList();
      } else {
        throw Exception('Failed to fetch attendance: ${attendanceResponse.body}');
      }
    } catch (e, stackTrace) {
      print('Fetch error: $e');
      print('Stack trace: $stackTrace');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _markAttendance(int studentId, String status) async {
    try {
      final response = await http.post(
        Uri.parse('http://127.0.0.1/bus_attendance_api/api/mark_attendance.php'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${widget.token}',
        },
        body: jsonEncode({
          'student_id': studentId,
          'status': status,
          'session': session,
        }),
      );
      print('Mark Status: ${response.statusCode}');
      print('Mark Body: ${response.body}');
      if (response.statusCode == 201) {
        _fetchData(); // Refresh
      } else {
        throw Exception('Failed to mark: ${response.body}');
      }
    } catch (e, stackTrace) {
      print('Mark error: $e');
      print('Stack trace: $stackTrace');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Attendance'),
        actions: [
          DropdownButton<String>(
            value: session,
            items: ['Morning', 'Evening'].map((String value) {
              return DropdownMenuItem<String>(value: value, child: Text(value));
            }).toList(),
            onChanged: (value) => setState(() => session = value!),
          ),
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: widget.onLogout,
          ),
        ],
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
        itemCount: students.length,
        itemBuilder: (context, index) {
          final student = students[index];
          final record = attendanceRecords.firstWhere(
                (r) => r.studentId == student.id && r.session == session,
            orElse: () => Attendance(
              id: 0,
              studentId: student.id,
              studentName: student.name,
              rollNo: student.rollNo,
              date: date,
              time: '',
              status: 'N/A',
              session: session,
            ),
          );
          return ListTile(
            title: Text(student.name),
            subtitle: Text('${student.rollNo} - ${record.status ?? 'N/A'}'),
            trailing: record.status == 'N/A'
                ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(Icons.check, color: Colors.green),
                  onPressed: () => _markAttendance(student.id, 'Present'),
                ),
                IconButton(
                  icon: Icon(Icons.close, color: Colors.red),
                  onPressed: () => _markAttendance(student.id, 'Absent'),
                ),
              ],
            )
                : null,
          );
        },
      ),
    );
  }
}