import 'package:flutter/material.dart';
import 'package:scl/components/pages/login.dart';
import 'package:scl/components/dashboards/admin_dashboard.dart';
import 'package:scl/components/dashboards/teacher_dashboard.dart';
import 'package:scl/components/dashboards/student_dashboard.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SchoolSync',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'incSans'
      ),
      home: const LoginScreen(),
      routes: {
        '/admin_dashboard': (context) => const AdminDashboard(),
        '/teacher_dashboard': (context) => const TeacherDashboard(),
        '/student_dashboard': (context) => const StudentDashboard(),
      },
    );
  }
}
