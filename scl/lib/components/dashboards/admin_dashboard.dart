import 'package:flutter/material.dart';
import 'package:scl/services/api_service.dart';
import 'package:scl/components/pages/login.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _selectedIndex = 0;
  final AuthSession _session = AuthSession();

  // Selected sub-page from Menu
  String? _activeMenuPage;

  // Live data
  List<dynamic> _students = [];
  List<dynamic> _teachers = [];
  bool _loadingStudents = false;
  bool _loadingTeachers = false;

  // Add-student form
  final _stuNameCtrl = TextEditingController();
  final _stuUserCtrl = TextEditingController();
  final _stuPassCtrl = TextEditingController();
  final _stuClassCtrl = TextEditingController();
  final _stuEmailCtrl = TextEditingController();
  final _stuPhoneCtrl = TextEditingController();

  // Add-teacher form
  final _tchNameCtrl = TextEditingController();
  final _tchUserCtrl = TextEditingController();
  final _tchPassCtrl = TextEditingController();
  final _tchSubCtrl = TextEditingController();
  final _tchClassesCtrl = TextEditingController();
  final _tchPhoneCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchStudents();
    _fetchTeachers();
  }

  @override
  void dispose() {
    for (final c in [_stuNameCtrl, _stuUserCtrl, _stuPassCtrl, _stuClassCtrl, _stuEmailCtrl, _stuPhoneCtrl,
                     _tchNameCtrl, _tchUserCtrl, _tchPassCtrl, _tchSubCtrl, _tchClassesCtrl, _tchPhoneCtrl]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _fetchStudents() async {
    setState(() => _loadingStudents = true);
    try {
      final data = await getStudents();
      if (mounted) setState(() => _students = data);
    } catch (_) {}
    if (mounted) setState(() => _loadingStudents = false);
  }

  Future<void> _fetchTeachers() async {
    setState(() => _loadingTeachers = true);
    try {
      final data = await getTeachers();
      if (mounted) setState(() => _teachers = data);
    } catch (_) {}
    if (mounted) setState(() => _loadingTeachers = false);
  }

  void _logout() {
    _session.clear();
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      bottomNavigationBar: _buildBottomNav(),
      body: SafeArea(
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), offset: const Offset(0, -2), blurRadius: 8),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (i) {
          setState(() {
            _selectedIndex = i;
            if (i != 3) {
              _activeMenuPage = null;
            }
          });
        },
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF5E5A9D),
        unselectedItemColor: Colors.grey.shade400,
        type: BottomNavigationBarType.fixed,
        showUnselectedLabels: true,
        selectedFontSize: 11,
        unselectedFontSize: 11,
        elevation: 0,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.inventory_2_outlined), activeIcon: Icon(Icons.inventory_2), label: 'Notifications'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today_outlined), activeIcon: Icon(Icons.calendar_today), label: 'Calendar'),
          BottomNavigationBarItem(icon: Icon(Icons.grid_view_outlined), activeIcon: Icon(Icons.grid_view), label: 'Menu'),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_selectedIndex == 0) return _buildHomeTab();
    if (_selectedIndex == 1) return const Center(child: Text("Notifications"));
    if (_selectedIndex == 2) return const Center(child: Text("Calendar"));
    
    if (_activeMenuPage != null) {
      return _buildSubPage(_activeMenuPage!);
    }
    return _buildMenuTab();
  }

  // ---------------------------------------------------------
  // HOME TAB
  // ---------------------------------------------------------
  Widget _buildHomeTab() {
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.school, color: Colors.red, size: 28),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (_session.schoolName?.isNotEmpty == true ? _session.schoolName! : 'School').toUpperCase(),
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF5E5A9D), letterSpacing: 1.2),
                    ),
                    Text(
                      _session.schoolAddress?.isNotEmpty == true ? _session.schoolAddress! : 'ERP System',
                      style: TextStyle(fontSize: 10, color: Colors.grey.shade700, letterSpacing: 1),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _buildDividerHeader('Today'),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: _buildNotificationCard(
              title: 'Welcome Admin',
              time: 'Just now',
              content: 'Welcome to the SchoolSync Admin Portal. Use the Menu tab to manage students, teachers, and system settings.',
              icon: Icons.admin_panel_settings,
              iconColor: Colors.blue,
            ),
          ),
          const SizedBox(height: 24),
          _buildDividerHeader('Timeline'),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              children: [
                _buildNotificationCard(
                  title: 'System Update Completed',
                  time: '2 days ago',
                  content: 'The school ERP system was successfully updated to v2.1. All services are operating normally.',
                  icon: Icons.update,
                  iconColor: Colors.green,
                ),
                const SizedBox(height: 16),
                _buildNotificationCard(
                  title: 'Semester Ready Meet',
                  time: '17 days ago',
                  content: 'Meeting with all department heads to finalize the curriculum for the upcoming semester.',
                  icon: Icons.event,
                  iconColor: Colors.orange,
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDividerHeader(String text) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(height: 2, width: 40, color: const Color(0xFF5E5A9D)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: Text(text, style: const TextStyle(fontSize: 16, color: Colors.black87)),
        ),
        Container(height: 2, width: 40, color: const Color(0xFF5E5A9D)),
      ],
    );
  }

  Widget _buildNotificationCard({required String title, required String time, required String content, required IconData icon, required Color iconColor}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 20),
              const SizedBox(width: 8),
              Text('System', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
              const Spacer(),
              Text(time, style: TextStyle(color: Colors.grey.shade500, fontSize: 11)),
            ],
          ),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.black87)),
          const SizedBox(height: 8),
          Text(content, style: TextStyle(fontSize: 13, color: Colors.grey.shade700, height: 1.4)),
        ],
      ),
    );
  }

  // ---------------------------------------------------------
  // MENU TAB
  // ---------------------------------------------------------
  Widget _buildMenuTab() {
    final menuItems = [
      _MenuItem('Manage Students', 'Add, edit or remove students', Icons.people_alt),
      _MenuItem('Manage Teachers', 'Add, edit or remove teachers', Icons.co_present),
      _MenuItem('View Attendance', 'Check daily attendance records', Icons.how_to_reg),
      _MenuItem('Announcements', 'Broadcast notices to school', Icons.campaign),
      _MenuItem('Timetable', 'Set class schedules', Icons.calendar_month),
      _MenuItem('Fees & Payments', 'Manage tuition records', Icons.account_balance_wallet),
      _MenuItem('Settings', 'System configurations', Icons.settings),
      _MenuItem('Logout', 'Sign out of admin panel', Icons.logout, color: Colors.red),
    ];

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          color: const Color(0xFF5E5A9D),
          child: Row(
            children: [
              const Text('Menu', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w500)),
              const Spacer(),
              CircleAvatar(
                radius: 16,
                backgroundColor: Colors.white24,
                child: Text(_session.name?.isNotEmpty == true ? _session.name![0].toUpperCase() : 'A',
                    style: const TextStyle(color: Colors.white, fontSize: 14)),
              ),
              const SizedBox(width: 12),
              const Icon(Icons.more_vert, color: Colors.white),
            ],
          ),
        ),
        Container(
          color: const Color(0xFF5E5A9D).withOpacity(0.05),
          padding: const EdgeInsets.all(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.grey.shade200)),
            child: Row(
              children: [
                Icon(Icons.search, color: Colors.grey.shade500, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search',
                      hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: menuItems.length,
            itemBuilder: (context, index) {
              final item = menuItems[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: InkWell(
                  onTap: () {
                    if (item.title == 'Logout') {
                      _logout();
                    } else {
                      setState(() => _activeMenuPage = item.title);
                    }
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 4, offset: const Offset(0, 2))],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: item.color != null ? item.color!.withOpacity(0.1) : Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: item.color != null ? item.color!.withOpacity(0.3) : Colors.grey.shade200),
                          ),
                          child: Icon(item.icon, color: item.color ?? Colors.black87, size: 20),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: item.color ?? Colors.black87)),
                              const SizedBox(height: 4),
                              Text(item.subtitle, style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------
  // SUB PAGES
  // ---------------------------------------------------------
  Widget _buildSubPage(String title) {
    Widget content;
    if (title == 'Manage Students') {
      content = _buildStudentsPage();
    } else if (title == 'Manage Teachers') {
      content = _buildTeachersPage();
    } else if (title == 'View Attendance') {
      content = const _ViewAttendancePage();
    } else if (title == 'Announcements') {
      content = _AnnouncementsPage(adminId: _session.userId ?? 0);
    } else {
      content = Center(child: Text('$title Page Content goes here', style: const TextStyle(color: Colors.grey)));
    }

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          color: const Color(0xFF5E5A9D),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => setState(() => _activeMenuPage = null),
              ),
              Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
        Expanded(child: content),
      ],
    );
  }

  // ── Students Page ─────────────────────────────────────────────────────
  Widget _buildStudentsPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildAddStudentCard(),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)]),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Row(
                    children: [
                      const Text('All Students', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87)),
                      const Spacer(),
                      IconButton(icon: const Icon(Icons.refresh_rounded, size: 20, color: Colors.grey), onPressed: _fetchStudents),
                    ],
                  ),
                ),
                if (_loadingStudents)
                  const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()))
                else if (_students.isEmpty)
                  const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('No students yet.', style: TextStyle(color: Colors.grey))))
                else
                  ...(_students.map((s) => _buildStudentRow(s))),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddStudentCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Add New Student', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87)),
          const SizedBox(height: 12),
          _field(_stuNameCtrl, 'Full Name'),
          const SizedBox(height: 10),
          _field(_stuUserCtrl, 'Username'),
          const SizedBox(height: 10),
          _field(_stuPassCtrl, 'Password', obscure: true),
          const SizedBox(height: 10),
          _field(_stuClassCtrl, 'Class'),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _field(_stuEmailCtrl, 'Email')),
              const SizedBox(width: 10),
              Expanded(child: _field(_stuPhoneCtrl, 'Phone')),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton.icon(
              onPressed: _addStudent,
              icon: const Icon(Icons.person_add_rounded, size: 18),
              label: const Text('Add Student', style: TextStyle(fontSize: 14)),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF5E5A9D), foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentRow(Map<String, dynamic> s) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0xFFF0F0F0)))),
      child: Row(
        children: [
          CircleAvatar(radius: 18, backgroundColor: const Color(0xFF5E5A9D).withOpacity(0.1),
            child: Text((s['name'] as String).isNotEmpty ? s['name'][0] : '?', style: const TextStyle(color: Color(0xFF5E5A9D), fontSize: 14, fontWeight: FontWeight.w600))),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(s['name'] as String, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
            Text('${s['class_name']} · Roll ${s['roll_no']}', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
          ])),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: Colors.red, size: 20),
            onPressed: () => _deleteStudentConfirm(s),
          ),
        ],
      ),
    );
  }

  Future<void> _addStudent() async {
    if (_stuNameCtrl.text.isEmpty || _stuUserCtrl.text.isEmpty || _stuPassCtrl.text.isEmpty || _stuClassCtrl.text.isEmpty) {
      _showSnack('Name, Username, Password, and Class are required.');
      return;
    }
    final res = await addStudent({
      'username': _stuUserCtrl.text.trim(),
      'name': _stuNameCtrl.text.trim(),
      'class_name': _stuClassCtrl.text.trim(),
      'roll_no': "", // Backend auto-assigns this
      'email': _stuEmailCtrl.text.trim(),
      'phone': _stuPhoneCtrl.text.trim(),
      'password': _stuPassCtrl.text,
    });
    if (res['statusCode'] == 200 || res['statusCode'] == 201) {
      _showSnack('Student added!');
      for (final c in [_stuNameCtrl, _stuUserCtrl, _stuPassCtrl, _stuClassCtrl, _stuEmailCtrl, _stuPhoneCtrl]) c.clear();
      _fetchStudents();
    } else {
      _showSnack(res['detail'] ?? 'Error adding student.');
    }
  }

  Future<void> _deleteStudentConfirm(Map<String, dynamic> s) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Student?'),
        content: Text('Are you sure you want to remove ${s['name']}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('Delete')),
        ],
      ),
    );
    if (ok == true) {
      await deleteStudent(s['id'] as int);
      _fetchStudents();
    }
  }

  // ── Teachers Page ─────────────────────────────────────────────────────
  Widget _buildTeachersPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildAddTeacherCard(),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)]),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Row(
                    children: [
                      const Text('All Teachers', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87)),
                      const Spacer(),
                      IconButton(icon: const Icon(Icons.refresh_rounded, size: 20, color: Colors.grey), onPressed: _fetchTeachers),
                    ],
                  ),
                ),
                if (_loadingTeachers)
                  const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()))
                else if (_teachers.isEmpty)
                  const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('No teachers yet.', style: TextStyle(color: Colors.grey))))
                else
                  ...(_teachers.map((t) => _buildTeacherRow(t))),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddTeacherCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Add New Teacher', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87)),
          const SizedBox(height: 12),
          _field(_tchNameCtrl, 'Full Name'),
          const SizedBox(height: 10),
          _field(_tchUserCtrl, 'Username'),
          const SizedBox(height: 10),
          _field(_tchPassCtrl, 'Password', obscure: true),
          const SizedBox(height: 10),
          _field(_tchSubCtrl, 'Subject'),
          const SizedBox(height: 10),
          _field(_tchClassesCtrl, 'Assigned Classes (e.g. Class 9, 10 A)'),
          const SizedBox(height: 10),
          _field(_tchPhoneCtrl, 'Phone'),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton.icon(
              onPressed: _addTeacher,
              icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
              label: const Text('Add Teacher', style: TextStyle(fontSize: 14)),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF5E5A9D), foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTeacherRow(Map<String, dynamic> t) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0xFFF0F0F0)))),
      child: Row(
        children: [
          CircleAvatar(radius: 18, backgroundColor: const Color(0xFF5E5A9D).withOpacity(0.1),
            child: Text((t['name'] as String).isNotEmpty ? t['name'][0] : '?', style: const TextStyle(color: Color(0xFF5E5A9D), fontSize: 14, fontWeight: FontWeight.w600))),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t['name'] as String, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
            Text(t['subject'] as String, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
          ])),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: Colors.red, size: 20),
            onPressed: () => _deleteTeacherConfirm(t),
            tooltip: "Delete Teacher",
          ),
        ],
      ),
    );
  }

  Future<void> _addTeacher() async {
    if (_tchNameCtrl.text.isEmpty || _tchUserCtrl.text.isEmpty || _tchPassCtrl.text.isEmpty || _tchSubCtrl.text.isEmpty) {
      _showSnack('Name, Username, Password, and Subject are required.');
      return;
    }
    final res = await addTeacher({
      'username': _tchUserCtrl.text.trim(),
      'name': _tchNameCtrl.text.trim(),
      'subject': _tchSubCtrl.text.trim(),
      'assigned_classes': _tchClassesCtrl.text.trim(),
      'phone': _tchPhoneCtrl.text.trim(),
      'password': _tchPassCtrl.text,
    });
    if (res['statusCode'] == 200 || res['statusCode'] == 201) {
      _showSnack('Teacher added!');
      for (final c in [_tchNameCtrl, _tchUserCtrl, _tchPassCtrl, _tchSubCtrl, _tchClassesCtrl, _tchPhoneCtrl]) c.clear();
      _fetchTeachers();
    } else {
      _showSnack(res['detail'] ?? 'Error adding teacher.');
    }
  }

  Future<void> _deleteTeacherConfirm(Map<String, dynamic> t) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Teacher?'),
        content: Text('Are you sure you want to remove ${t['name']}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('Delete')),
        ],
      ),
    );
    if (ok == true) {
      await deleteTeacher(t['id'] as int);
      _fetchTeachers();
    }
  }

  Widget _field(TextEditingController ctrl, String label, {bool obscure = false}) {
    return TextField(
      controller: ctrl,
      obscureText: obscure,
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(fontSize: 13, color: Colors.grey.shade600),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFF5E5A9D))),
        contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}

class _MenuItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color? color;

  _MenuItem(this.title, this.subtitle, this.icon, {this.color});
}

// ── View Attendance Page ───────────────────────────────────────────────────
class _ViewAttendancePage extends StatefulWidget {
  const _ViewAttendancePage();
  @override
  State<_ViewAttendancePage> createState() => _ViewAttendancePageState();
}

class _ViewAttendancePageState extends State<_ViewAttendancePage> {
  List<dynamic> allStudents = [];
  List<String> classes = [];
  String? selectedClass;
  DateTime selectedDate = DateTime.now();
  
  List<dynamic> classStudents = [];
  Map<int, String> attendance = {};
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _fetchInitialData();
  }

  Future<void> _fetchInitialData() async {
    final students = await getStudents();
    final uniqueClasses = students.map((s) => s['class_name'] as String).toSet().toList();
    uniqueClasses.sort();

    if (mounted) {
      setState(() {
        allStudents = students;
        classes = uniqueClasses;
        loading = false;
      });
    }
  }

  Future<void> _fetchAttendance() async {
    if (selectedClass == null) return;
    setState(() => loading = true);
    
    final studentsInClass = allStudents.where((s) => s['class_name'] == selectedClass).toList();
    final dateStr = selectedDate.toString().split(' ')[0];
    
    final existingAtt = await getAttendance(selectedClass!, dateStr);
    
    final attMap = <int, String>{};
    for (var s in studentsInClass) {
      final existing = existingAtt.firstWhere((a) => a['student_id'] == s['id'], orElse: () => null);
      attMap[s['id']] = existing != null ? existing['status'] : 'Not Marked';
    }

    if (mounted) {
      setState(() {
        classStudents = studentsInClass;
        attendance = attMap;
        loading = false;
      });
    }
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (date != null) {
      setState(() => selectedDate = date);
      _fetchAttendance();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading && classes.isEmpty) return const Center(child: CircularProgressIndicator());
    
    final dateStr = selectedDate.toString().split(' ')[0];
    
    int presentCount = attendance.values.where((v) => v == 'Present').length;
    int absentCount = attendance.values.where((v) => v == 'Absent').length;
    int notMarkedCount = attendance.values.where((v) => v == 'Not Marked').length;

    return Column(
      children: [
        // Controls
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.white,
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      decoration: const InputDecoration(labelText: "Select Class", border: OutlineInputBorder()),
                      value: selectedClass,
                      items: classes.map<DropdownMenuItem<String>>((c) {
                        return DropdownMenuItem(value: c, child: Text(c));
                      }).toList(),
                      onChanged: (v) {
                        setState(() => selectedClass = v);
                        _fetchAttendance();
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: InkWell(
                      onTap: _pickDate,
                      child: InputDecorator(
                        decoration: const InputDecoration(labelText: 'Date', border: OutlineInputBorder()),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(dateStr),
                            const Icon(Icons.calendar_today, size: 18, color: Colors.grey),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (selectedClass != null && !loading) ...[
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _StatBadge('Present', presentCount, Colors.green),
                    _StatBadge('Absent', absentCount, Colors.red),
                    _StatBadge('Not Marked', notMarkedCount, Colors.orange),
                  ],
                ),
              ],
            ],
          ),
        ),
        
        // List
        if (loading && selectedClass != null) 
          const Expanded(child: Center(child: CircularProgressIndicator())),
          
        if (!loading && selectedClass != null && classStudents.isEmpty)
          const Expanded(child: Center(child: Text("No students found in this class."))),
          
        if (!loading && selectedClass != null && classStudents.isNotEmpty)
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: classStudents.length,
              itemBuilder: (ctx, i) {
                final s = classStudents[i];
                final status = attendance[s['id']] ?? 'Not Marked';
                
                Color statusColor = Colors.orange;
                if (status == 'Present') statusColor = Colors.green;
                if (status == 'Absent') statusColor = Colors.red;

                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: statusColor.withOpacity(0.1),
                      child: Icon(Icons.person, color: statusColor),
                    ),
                    title: Text(s['name']),
                    subtitle: Text("Roll No: ${s['roll_no']}"),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: statusColor.withOpacity(0.5)),
                      ),
                      child: Text(
                        status,
                        style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _StatBadge extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  
  const _StatBadge(this.label, this.count, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(count.toString(), style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}

// ── Announcements Page ────────────────────────────────────────────────────
class _AnnouncementsPage extends StatefulWidget {
  final int adminId;
  const _AnnouncementsPage({required this.adminId});
  @override
  State<_AnnouncementsPage> createState() => _AnnouncementsPageState();
}

class _AnnouncementsPageState extends State<_AnnouncementsPage> {
  List<dynamic> announcements = [];
  List<dynamic> _students = [];
  List<dynamic> _teachers = [];
  bool loading = true;
  final _titleCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();
  String _targetType = "all";
  int? _targetId;

  @override
  void initState() {
    super.initState();
    _fetch();
    _loadUsers();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadUsers() async {
    final s = await getStudents();
    final t = await getTeachers();
    if (mounted) setState(() { _students = s; _teachers = t; });
  }

  Future<void> _fetch() async {
    setState(() => loading = true);
    final data = await getAnnouncements(adminId: widget.adminId);
    if (mounted) setState(() { announcements = data; loading = false; });
  }

  Future<void> _post() async {
    if (_titleCtrl.text.isEmpty || _contentCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Title and content are required.')));
      return;
    }
    if ((_targetType == 'student' || _targetType == 'teacher') && _targetId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a specific user.')));
      return;
    }
    await createAnnouncement(
      _titleCtrl.text.trim(),
      _contentCtrl.text.trim(),
      targetType: _targetType,
      targetId: _targetId,
    );
    _titleCtrl.clear();
    _contentCtrl.clear();
    setState(() { _targetType = 'all'; _targetId = null; });
    _fetch();
  }

  String _targetLabel(Map<String, dynamic> a) {
    final t = a['target_type'] as String? ?? 'all';
    if (t == 'all') return 'Everyone';
    if (t == 'students') return 'All Students';
    if (t == 'teachers') return 'All Teachers';
    if (t == 'student') return 'Student #${a['target_id']}';
    if (t == 'teacher') return 'Teacher #${a['target_id']}';
    return t;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Compose card
        Container(
          color: Colors.white,
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('New Announcement', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 10),
                TextField(
                  controller: _titleCtrl,
                  decoration: InputDecoration(
                    labelText: 'Title',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _contentCtrl,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: 'Message',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
                const SizedBox(height: 10),
                // Target selector
                DropdownButtonFormField<String>(
                  value: _targetType,
                  decoration: InputDecoration(
                    labelText: 'Send To',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'all', child: Text('Everyone')),
                    DropdownMenuItem(value: 'students', child: Text('All Students')),
                    DropdownMenuItem(value: 'teachers', child: Text('All Teachers')),
                    DropdownMenuItem(value: 'student', child: Text('Specific Student')),
                    DropdownMenuItem(value: 'teacher', child: Text('Specific Teacher')),
                  ],
                  onChanged: (v) => setState(() { _targetType = v!; _targetId = null; }),
                ),
                if (_targetType == 'student' && _students.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  DropdownButtonFormField<int>(
                    value: _targetId,
                    decoration: InputDecoration(
                      labelText: 'Select Student',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    items: _students.map((s) => DropdownMenuItem<int>(
                      value: s['id'] as int,
                      child: Text('${s['name']} (Class ${s['class_name']})'),
                    )).toList(),
                    onChanged: (v) => setState(() => _targetId = v),
                  ),
                ],
                if (_targetType == 'teacher' && _teachers.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  DropdownButtonFormField<int>(
                    value: _targetId,
                    decoration: InputDecoration(
                      labelText: 'Select Teacher',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    items: _teachers.map((t) => DropdownMenuItem<int>(
                      value: t['id'] as int,
                      child: Text('${t['name']} (${t['subject']})'),
                    )).toList(),
                    onChanged: (v) => setState(() => _targetId = v),
                  ),
                ],
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _post,
                    icon: const Icon(Icons.send),
                    label: const Text('Post Announcement'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF5E5A9D),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        // List
        if (loading)
          const Expanded(child: Center(child: CircularProgressIndicator()))
        else if (announcements.isEmpty)
          const Expanded(child: Center(child: Text('No announcements yet.', style: TextStyle(color: Colors.grey))))
        else
          Expanded(
            child: RefreshIndicator(
              onRefresh: _fetch,
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: announcements.length,
                itemBuilder: (ctx, i) {
                  final a = announcements[i];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.campaign, color: Color(0xFF5E5A9D), size: 20),
                              const SizedBox(width: 8),
                              Expanded(child: Text(a['title'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15))),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                                onPressed: () async {
                                  await deleteAnnouncement(a['id'] as int);
                                  _fetch();
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFF5E5A9D).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text('→ ${_targetLabel(a)}', style: const TextStyle(fontSize: 11, color: Color(0xFF5E5A9D))),
                          ),
                          const SizedBox(height: 8),
                          Text(a['content'] as String, style: TextStyle(color: Colors.grey.shade700, fontSize: 13, height: 1.4)),
                          const SizedBox(height: 8),
                          Text(a['created_at'] as String? ?? '', style: TextStyle(color: Colors.grey.shade400, fontSize: 11)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}