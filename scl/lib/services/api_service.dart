import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// ── Base URL ───────────────────────────────────────────────────────────────
// Use 127.0.0.1:8000 for Windows/Linux/macOS desktop
// Use 10.0.2.2:8000  for Android emulator
// Use 192.168.100.152:8000 for Physical Device on local Wi-Fi
const String baseUrl = "http://192.168.100.152:8000";

// ── Auth Session (global singleton) ───────────────────────────────────────
class AuthSession extends ChangeNotifier {
  static final AuthSession _instance = AuthSession._internal();
  factory AuthSession() => _instance;
  AuthSession._internal();

  String? token;
  String? role;
  String? name;
  String? extra; // subject (teacher) or class (student)
  int? userId;
  String? schoolName;
  String? schoolAddress;
  String? principalName;

  void setSession({
    required String token,
    required String role,
    required String name,
    String? extra,
    int? userId,
    String? schoolName,
    String? schoolAddress,
    String? principalName,
  }) {
    this.token = token;
    this.role = role;
    this.name = name;
    this.extra = extra;
    this.userId = userId;
    this.schoolName = schoolName;
    this.schoolAddress = schoolAddress;
    this.principalName = principalName;
    notifyListeners();
  }

  void clear() {
    token = null;
    role = null;
    name = null;
    extra = null;
    userId = null;
    schoolName = null;
    schoolAddress = null;
    principalName = null;
    notifyListeners();
  }

  Map<String, String> get authHeaders => {
        "Content-Type": "application/json",
        if (token != null) "Authorization": "Bearer $token",
      };
}

// ── Auth ──────────────────────────────────────────────────────────────────
Future<Map<String, dynamic>> loginUser(String username, String password) async {
  final response = await http.post(
    Uri.parse("$baseUrl/auth/login"),
    headers: {"Content-Type": "application/json"},
    body: jsonEncode({"username": username, "password": password}),
  );
  final body = jsonDecode(response.body) as Map<String, dynamic>;
  return {"statusCode": response.statusCode, ...body};
}

// ── Students ──────────────────────────────────────────────────────────────
Future<List<dynamic>> getStudents() async {
  final session = AuthSession();
  final response = await http.get(
    Uri.parse("$baseUrl/students/"),
    headers: session.authHeaders,
  );
  if (response.statusCode == 200) return jsonDecode(response.body) as List;
  throw Exception("Failed to load students");
}

Future<Map<String, dynamic>> addStudent(Map<String, String> data) async {
  final session = AuthSession();
  final response = await http.post(
    Uri.parse("$baseUrl/students/"),
    headers: session.authHeaders,
    body: jsonEncode(data),
  );
  return {"statusCode": response.statusCode, ...jsonDecode(response.body)};
}

Future<Map<String, dynamic>> updateStudent(int id, Map<String, dynamic> data) async {
  final session = AuthSession();
  final response = await http.put(
    Uri.parse("$baseUrl/students/$id"),
    headers: session.authHeaders,
    body: jsonEncode(data),
  );
  return {"statusCode": response.statusCode, ...jsonDecode(response.body)};
}

Future<Map<String, dynamic>> deleteStudent(int id) async {
  final session = AuthSession();
  final response = await http.delete(
    Uri.parse("$baseUrl/students/$id"),
    headers: session.authHeaders,
  );
  return {"statusCode": response.statusCode, ...jsonDecode(response.body)};
}

// ── Teachers ──────────────────────────────────────────────────────────────
Future<List<dynamic>> getTeachers() async {
  final session = AuthSession();
  final response = await http.get(
    Uri.parse("$baseUrl/teachers/"),
    headers: session.authHeaders,
  );
  if (response.statusCode == 200) return jsonDecode(response.body) as List;
  throw Exception("Failed to load teachers");
}

Future<Map<String, dynamic>> addTeacher(Map<String, String> data) async {
  final session = AuthSession();
  final response = await http.post(
    Uri.parse("$baseUrl/teachers/"),
    headers: session.authHeaders,
    body: jsonEncode(data),
  );
  return {"statusCode": response.statusCode, ...jsonDecode(response.body)};
}

Future<Map<String, dynamic>> updateTeacher(int id, Map<String, dynamic> data) async {
  final session = AuthSession();
  final response = await http.put(
    Uri.parse("$baseUrl/teachers/$id"),
    headers: session.authHeaders,
    body: jsonEncode(data),
  );
  return {"statusCode": response.statusCode, ...jsonDecode(response.body)};
}

Future<Map<String, dynamic>> deleteTeacher(int id) async {
  final session = AuthSession();
  final response = await http.delete(
    Uri.parse("$baseUrl/teachers/$id"),
    headers: session.authHeaders,
  );
  return {"statusCode": response.statusCode, ...jsonDecode(response.body)};
}

// ── Admins (For Super Admin) ──────────────────────────────────────────────
Future<List<dynamic>> getAdmins() async {
  final session = AuthSession();
  final response = await http.get(
    Uri.parse("$baseUrl/superadmin/admins"),
    headers: session.authHeaders,
  );
  if (response.statusCode == 200) return jsonDecode(response.body) as List;
  throw Exception("Failed to load admins");
}

Future<Map<String, dynamic>> addAdmin(Map<String, String> data) async {
  final session = AuthSession();
  final response = await http.post(
    Uri.parse("$baseUrl/superadmin/admins"),
    headers: session.authHeaders,
    body: jsonEncode(data),
  );
  return {"statusCode": response.statusCode, ...jsonDecode(response.body)};
}

Future<Map<String, dynamic>> deleteAdmin(int id) async {
  final session = AuthSession();
  final response = await http.delete(
    Uri.parse("$baseUrl/superadmin/admins/$id"),
    headers: session.authHeaders,
  );
  return {"statusCode": response.statusCode, ...jsonDecode(response.body)};
}

// ── Teacher Assignments ───────────────────────────────────────────────────
Future<List<dynamic>> getTeacherAssignments(int teacherId) async {
  final session = AuthSession();
  final response = await http.get(
    Uri.parse("$baseUrl/teachers/$teacherId/assignments"),
    headers: session.authHeaders,
  );
  if (response.statusCode == 200) return jsonDecode(response.body) as List;
  return [];
}

Future<Map<String, dynamic>> addTeacherAssignment(int teacherId, String className) async {
  final session = AuthSession();
  final response = await http.post(
    Uri.parse("$baseUrl/teachers/$teacherId/assignments"),
    headers: session.authHeaders,
    body: jsonEncode({"teacher_id": teacherId, "class_name": className}),
  );
  return {"statusCode": response.statusCode, ...jsonDecode(response.body)};
}

Future<Map<String, dynamic>> deleteTeacherAssignment(int assignmentId) async {
  final session = AuthSession();
  final response = await http.delete(
    Uri.parse("$baseUrl/teachers/assignments/$assignmentId"),
    headers: session.authHeaders,
  );
  return {"statusCode": response.statusCode, ...jsonDecode(response.body)};
}

// ── Attendance ────────────────────────────────────────────────────────────
Future<List<dynamic>> getAttendance(String className, String date) async {
  final session = AuthSession();
  final response = await http.get(
    Uri.parse("$baseUrl/attendance/class/$className?date=$date"),
    headers: session.authHeaders,
  );
  if (response.statusCode == 200) return jsonDecode(response.body) as List;
  return [];
}

Future<Map<String, dynamic>> submitAttendance(Map<String, dynamic> data) async {
  final session = AuthSession();
  final response = await http.post(
    Uri.parse("$baseUrl/attendance/"),
    headers: session.authHeaders,
    body: jsonEncode(data),
  );
  return {"statusCode": response.statusCode, ...jsonDecode(response.body)};
}

// ── Grades ────────────────────────────────────────────────────────────────
Future<List<dynamic>> getGrades(String className, String subject, String term) async {
  final session = AuthSession();
  final response = await http.get(
    Uri.parse("$baseUrl/grades/class/$className?subject=$subject&term=$term"),
    headers: session.authHeaders,
  );
  if (response.statusCode == 200) return jsonDecode(response.body) as List;
  return [];
}

Future<void> submitGrade(Map<String, dynamic> data) async {
  final session = AuthSession();
  final response = await http.post(
    Uri.parse("$baseUrl/grades/"),
    headers: session.authHeaders,
    body: jsonEncode(data),
  );
  if (response.statusCode != 201 && response.statusCode != 200) {
    throw Exception("Failed to submit grade");
  }
}

Future<List<dynamic>> getStudentGrades(int studentId) async {
  final session = AuthSession();
  final response = await http.get(
    Uri.parse("$baseUrl/grades/student/$studentId"),
    headers: session.authHeaders,
  );
  if (response.statusCode == 200) {
    return jsonDecode(response.body) as List;
  }
  return [];
}

// ── Announcements ─────────────────────────────────────────────────────────
Future<List<dynamic>> getAnnouncements({int? adminId}) async {
  final session = AuthSession();
  final url = adminId != null
      ? Uri.parse("$baseUrl/announcements/?admin_id=$adminId")
      : Uri.parse("$baseUrl/announcements/");
  final response = await http.get(url, headers: session.authHeaders);
  if (response.statusCode == 200) return jsonDecode(response.body) as List;
  return [];
}

Future<List<dynamic>> getAnnouncementsForUser({
  required int userId,
  required String role,
  int? adminId,
}) async {
  final session = AuthSession();
  var uri = Uri.parse("$baseUrl/announcements/for_user").replace(queryParameters: {
    "user_id": userId.toString(),
    "role": role,
    if (adminId != null) "admin_id": adminId.toString(),
  });
  final response = await http.get(uri, headers: session.authHeaders);
  if (response.statusCode == 200) return jsonDecode(response.body) as List;
  return [];
}

Future<Map<String, dynamic>> createAnnouncement(
  String title,
  String content, {
  String targetType = "all",
  int? targetId,
}) async {
  final session = AuthSession();
  final response = await http.post(
    Uri.parse("$baseUrl/announcements/"),
    headers: session.authHeaders,
    body: jsonEncode({
      "title": title,
      "content": content,
      "target_type": targetType,
      if (targetId != null) "target_id": targetId,
    }),
  );
  return {"statusCode": response.statusCode};
}

Future<void> deleteAnnouncement(int annId) async {
  final session = AuthSession();
  await http.delete(Uri.parse("$baseUrl/announcements/$annId"), headers: session.authHeaders);
}