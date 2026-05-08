import 'package:flutter/material.dart';
import 'package:scl/services/api_service.dart';
import 'package:scl/components/dashboards/student_dashboard.dart';
import 'package:scl/components/dashboards/admin_dashboard.dart';
import 'package:scl/components/dashboards/teacher_dashboard.dart';
import 'package:scl/components/dashboards/super_admin_dashboard.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _loading = false;
  String _error = "";
  bool _obscurePassword = true;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      setState(() => _error = "Fill up the required fields");
      return;
    }

    setState(() { _loading = true; _error = ""; });

    try {
      final result = await loginUser(username, password);
      final status = result["statusCode"] as int;

      if (status == 200) {
        final role  = result["role"]  as String;
        final name  = result["name"]  as String;
        final token = result["access_token"] as String;
        final userId = result["id"] as int?;

        AuthSession().setSession(
          token: token,
          role: role,
          name: name,
          extra: result["subject"] as String? ?? result["class_name"] as String?,
          userId: userId,
          schoolName: result["school_name"] as String?,
          schoolAddress: result["address"] as String?,
          principalName: result["principal_name"] as String?,
        );

        if (!mounted) return;

        Widget destination;
        if (role == "super_admin") {
          destination = const SuperAdminDashboard();
        } else if (role == "admin") {
          destination = const AdminDashboard();
        } else if (role == "teacher") {
          destination = const TeacherDashboard();
        } else {
          destination = const StudentDashboard();
        }

        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => destination));
      } else {
        setState(() => _error = result["detail"] as String? ?? "Invalid credentials.");
      }
    } catch (_) {
      setState(() => _error = "Cannot connect to server. Is the backend running?");
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 132, 172, 244),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final cardWidth = (constraints.maxWidth * 0.9).clamp(0.0, 360.0);
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                    ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: constraints.maxHeight * 0.3, maxWidth: cardWidth),
                      child: Image.asset(
                        "./lib/assets/loginicon.png",
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(20),
                      width: cardWidth,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color.fromARGB(255, 210, 237, 255),
                            Color.fromARGB(255, 241, 245, 252),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(2),
                        boxShadow: const [
                          BoxShadow(blurRadius: 10, color: Colors.black12),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(20),
                            width: cardWidth - 40,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(2),
                              gradient: const LinearGradient(
                                colors: [
                                  Color.fromARGB(255, 132, 172, 244),
                                  Color.fromARGB(255, 230, 239, 255),
                                ],
                              ),
                            ),
                            child: const Column(
                              children: [
                                Text(
                                  "Welcome to SchoolSync",
                                  style: TextStyle(fontSize: 25),
                                  textAlign: TextAlign.center,
                                ),
                                SizedBox(height: 4),
                                Text(
                                  "Your school's data on your fingertips",
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          TextField(
                            controller: _usernameController,
                            decoration: const InputDecoration(
                              labelText: "Username",
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 20),
                          TextField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            onSubmitted: (_) => _handleLogin(),
                            decoration: InputDecoration(
                              labelText: "Password",
                              border: const OutlineInputBorder(),
                              suffixIcon: IconButton(
                                icon: Icon(_obscurePassword
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined),
                                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                              ),
                            ),
                          ),

                          // Error message
                          if (_error.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFEBEE),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.error_outline_rounded, color: Color(0xFFC62828), size: 16),
                                  const SizedBox(width: 8),
                                  Expanded(child: Text(_error, style: const TextStyle(fontSize: 12, color: Color(0xFFC62828)))),
                                ],
                              ),
                            ),
                          ],

                          const SizedBox(height: 15),
                          ElevatedButton(
                            onPressed: _loading ? null : _handleLogin,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color.fromARGB(255, 55, 133, 251),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(5),
                              ),
                              fixedSize: Size(cardWidth - 40, 40),
                            ),
                            child: _loading
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                  )
                                : const Text("Login"),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}