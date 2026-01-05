import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/user.dart';

class AuthProvider with ChangeNotifier {
  String? _token;
  User? _user;
  bool get isLoggedIn => _token != null;
  String? get role => _user?.role;
  int? get routeId => _user?.routeId;
  String? get token => _token;

  Future<void> login(String email, String password) async {
    const url = 'http://127.0.0.1:5000/bus_attendance_api/api/login.php';
    try {
      print('Attempting login at: $url');
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );
      print('Status: ${response.statusCode}');
      print('Body: ${response.body}');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _token = data['jwt'];
        _user = User(
          id: data['id'] ?? 0,
          email: email,
          role: data['role'],
          routeId: data['route_id'],
        );
        notifyListeners();
      } else {
        throw Exception('Failed: ${response.statusCode} - ${response.body}');
      }
    } catch (e, stackTrace) {
      print('Login error: $e');
      print('Stack trace: $stackTrace');
      rethrow;
    }
  }

  void logout() {
    _token = null;
    _user = null;
    notifyListeners();
  }
}