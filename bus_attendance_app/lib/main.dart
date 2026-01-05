import 'package:flutter/material.dart';
import 'screens/login_screen.dart';
import 'screens/attendance_screen.dart';
import 'screens/reports_screen.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  String? token; // Stores JWT after login
  String? role;  // 'admin' or 'incharge'
  int? routeId;  // For in-charge, null for admin

  // Callback to set login state after successful login
  void setLoginState(String newToken, String newRole, int? newRouteId) {
    setState(() {
      token = newToken;
      role = newRole;
      routeId = newRouteId;
    });
  }

  // Callback to logout and reset state
  void logout() {
    setState(() {
      token = null;
      role = null;
      routeId = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bus Attendance',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: token == null
          ? LoginScreen(onLogin: setLoginState) // Show login if not logged in
          : role == 'incharge'
          ? AttendanceScreen(
        token: token!,
        routeId: routeId!,
        onLogout: logout,
      ) // In-charge screen
          : ReportsScreen(
        token: token!,
        onLogout: logout,
      ), // Admin screen
    );
  }
}