import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/student.dart';
import '../models/attendance.dart';

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:5000/bus_attendance_api/api';

  Future<List<Student>> getStudentsByRoute(int routeId, String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/get_students.php?route_id=$routeId'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Student.fromJson(json)).toList();
    } else {
      throw Exception(jsonDecode(response.body)['message']);
    }
  }

  Future<void> markAttendance(int studentId, String status, String session, String token) async {
    final response = await http.post(
      Uri.parse('$baseUrl/mark_attendance.php'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'student_id': studentId,
        'status': status,
        'session': session,
      }),
    );
    if (response.statusCode != 201) {
      throw Exception(jsonDecode(response.body)['message']);
    }
  }

  Future<List<Attendance>> getAttendance(int routeId, String date, String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/get_attendance.php?date=$date'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Attendance.fromJson(json)).toList();
    } else {
      throw Exception(jsonDecode(response.body)['message']);
    }
  }

  Future<List<Map<String, dynamic>>> getRoutes(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/get_routes.php'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(jsonDecode(response.body));
    } else {
      throw Exception(jsonDecode(response.body)['message']);
    }
  }

  Future<List<Attendance>> generateReport(int routeId, String date, String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/generate_report.php?route_id=$routeId&date=$date'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Attendance.fromJson(json)).toList();
    } else {
      throw Exception(jsonDecode(response.body)['message']);
    }
  }
}