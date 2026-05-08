import 'package:flutter/material.dart';
import 'package:scl/services/api_service.dart';
import 'package:scl/components/pages/login.dart';

class TeacherDashboard extends StatefulWidget {
  const TeacherDashboard({super.key});

  @override
  State<TeacherDashboard> createState() => _TeacherDashboardState();
}

class _TeacherDashboardState extends State<TeacherDashboard> {
  int _selectedIndex = 0;
  final AuthSession _session = AuthSession();
  String? _activeMenuPage;
  List<dynamic> _announcements = [];
  bool _loadingAnn = true;

  @override
  void initState() {
    super.initState();
    _fetchAnnouncements();
  }

  Future<void> _fetchAnnouncements() async {
    final data = await getAnnouncementsForUser(
      userId: _session.userId ?? 0,
      role: 'teacher',
    );
    if (mounted) setState(() { _announcements = data; _loadingAnn = false; });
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
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            offset: const Offset(0, -2),
            blurRadius: 8,
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (i) {
          setState(() {
            _selectedIndex = i;
            if (i != 3) {
              _activeMenuPage = null; // Reset menu page when changing tabs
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
    
    // Menu Tab
    if (_activeMenuPage != null) {
      return _buildSubPage(_activeMenuPage!);
    }
    return _buildMenuTab();
  }

  // ---------------------------------------------------------
  // HOME TAB
  // ---------------------------------------------------------
  Widget _buildHomeTab() {
    return RefreshIndicator(
      onRefresh: _fetchAnnouncements,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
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
            const SizedBox(height: 20),
            _buildDividerHeader('Announcements'),
            const SizedBox(height: 12),
            if (_loadingAnn)
              const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()))
            else if (_announcements.isEmpty)
              Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Icon(Icons.campaign_outlined, size: 48, color: Colors.grey.shade300),
                    const SizedBox(height: 12),
                    Text('No announcements yet', style: TextStyle(color: Colors.grey.shade500)),
                  ],
                ),
              )
            else
              ...(_announcements.map((a) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: _buildAnnouncementCard(a),
              ))),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildAnnouncementCard(Map<String, dynamic> a) {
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
              const Icon(Icons.campaign, color: Color(0xFF5E5A9D), size: 20),
              const SizedBox(width: 8),
              Text('Announcement', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
              const Spacer(),
              Text(a['created_at'] as String? ?? '', style: TextStyle(color: Colors.grey.shade500, fontSize: 11)),
            ],
          ),
          const SizedBox(height: 10),
          Text(a['title'] as String, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.black87)),
          const SizedBox(height: 8),
          Text(a['content'] as String, style: TextStyle(fontSize: 13, color: Colors.grey.shade700, height: 1.4)),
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
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 20),
              const SizedBox(width: 8),
              Text('Notification', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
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
      _MenuItem('My Classes', 'View assigned classes & students', Icons.co_present),
      _MenuItem('Mark Attendance', 'Take daily attendance', Icons.how_to_reg),
      _MenuItem('Submit Grades', 'Enter exam marks & scores', Icons.grade),
      _MenuItem('Upload Assignment', 'Create & assign homework', Icons.assignment),
      _MenuItem('Post Announcement', 'Share updates with class', Icons.campaign),
      _MenuItem('Timetable', 'View weekly teaching schedule', Icons.calendar_month),
      _MenuItem('Events', 'Programs & Activities', Icons.event_available),
      _MenuItem('Profile', 'View and update your profile', Icons.person),
      _MenuItem('Logout', 'Sign out of your account', Icons.logout, color: Colors.red),
    ];

    return Column(
      children: [
        // Purple AppBar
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
                child: Text(_session.name?.isNotEmpty == true ? _session.name![0].toUpperCase() : 'T',
                    style: const TextStyle(color: Colors.white, fontSize: 14)),
              ),
              const SizedBox(width: 12),
              const Icon(Icons.more_vert, color: Colors.white),
            ],
          ),
        ),
        // Search Bar
        Container(
          color: const Color(0xFF5E5A9D).withOpacity(0.05),
          padding: const EdgeInsets.all(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade200),
            ),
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
        // Menu List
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
                      // Navigate to sub-page
                      setState(() => _activeMenuPage = item.title);
                    }
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 4, offset: const Offset(0, 2)),
                      ],
                    ),
                    child: Row(
                      children: [
                        // Icon Box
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
  // SUB PAGES (when tapping a menu item)
  // ---------------------------------------------------------
  Widget _buildSubPage(String title) {
    Widget content;
    if (title == 'My Classes') {
      content = _MyClassesPage(teacherId: _session.userId ?? 0);
    } else if (title == 'Mark Attendance') {
      content = _MarkAttendancePage(teacherId: _session.userId ?? 0);
    } else if (title == 'Submit Grades') {
      content = _SubmitGradesPage(teacherId: _session.userId ?? 0, subject: _session.extra ?? 'Subject');
    } else {
      content = Center(
        child: Text('$title Page Content goes here', style: const TextStyle(color: Colors.grey)),
      );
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
}

class _MenuItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color? color;

  _MenuItem(this.title, this.subtitle, this.icon, {this.color});
}

// ── My Classes Page ────────────────────────────────────────────────────────
class _MyClassesPage extends StatefulWidget {
  final int teacherId;
  const _MyClassesPage({required this.teacherId});
  @override
  State<_MyClassesPage> createState() => _MyClassesPageState();
}

class _MyClassesPageState extends State<_MyClassesPage> {
  List<dynamic> classes = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    final data = await getTeacherAssignments(widget.teacherId);
    if (mounted) setState(() { classes = data; loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    if (classes.isEmpty) return const Center(child: Text("No classes assigned."));
    return ListView.builder(
      itemCount: classes.length,
      itemBuilder: (ctx, i) {
        return Card(
          margin: const EdgeInsets.all(8),
          child: ListTile(
            leading: const Icon(Icons.class_, color: Color(0xFF5E5A9D)),
            title: Text(classes[i]['class_name']),
          ),
        );
      },
    );
  }
}

// ── Mark Attendance Page ───────────────────────────────────────────────────
class _MarkAttendancePage extends StatefulWidget {
  final int teacherId;
  const _MarkAttendancePage({required this.teacherId});
  @override
  State<_MarkAttendancePage> createState() => _MarkAttendancePageState();
}

class _MarkAttendancePageState extends State<_MarkAttendancePage> {
  List<dynamic> classes = [];
  String? selectedClass;
  List<dynamic> students = [];
  Map<int, String> attendance = {};
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _fetchClasses();
  }

  Future<void> _fetchClasses() async {
    final data = await getTeacherAssignments(widget.teacherId);
    if (mounted) setState(() { classes = data; loading = false; });
  }

  Future<void> _fetchStudents() async {
    if (selectedClass == null) return;
    setState(() => loading = true);
    final allStudents = await getStudents();
    final classStudents = allStudents.where((s) => s['class_name'] == selectedClass).toList();
    
    final today = DateTime.now().toString().split(' ')[0];
    final existingAtt = await getAttendance(selectedClass!, today);
    
    final attMap = <int, String>{};
    for (var s in classStudents) {
      final existing = existingAtt.firstWhere((a) => a['student_id'] == s['id'], orElse: () => null);
      attMap[s['id']] = existing != null ? existing['status'] : 'Present';
    }

    if (mounted) setState(() {
      students = classStudents;
      attendance = attMap;
      loading = false;
    });
  }

  Future<void> _submit() async {
    setState(() => loading = true);
    final today = DateTime.now().toString().split(' ')[0];
    for (var entry in attendance.entries) {
      await submitAttendance({
        'date': today,
        'student_id': entry.key,
        'class_name': selectedClass,
        'status': entry.value,
      });
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Attendance saved!")));
    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (loading && classes.isEmpty) return const Center(child: CircularProgressIndicator());
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: DropdownButtonFormField<String>(
            decoration: const InputDecoration(labelText: "Select Class", border: OutlineInputBorder()),
            value: selectedClass,
            items: classes.map<DropdownMenuItem<String>>((c) {
              return DropdownMenuItem(value: c['class_name'] as String, child: Text(c['class_name']));
            }).toList(),
            onChanged: (v) {
              setState(() => selectedClass = v);
              _fetchStudents();
            },
          ),
        ),
        if (loading && selectedClass != null) const CircularProgressIndicator(),
        if (!loading && selectedClass != null && students.isEmpty)
          const Text("No students in this class."),
        if (!loading && selectedClass != null && students.isNotEmpty)
          Expanded(
            child: ListView.builder(
              itemCount: students.length,
              itemBuilder: (ctx, i) {
                final s = students[i];
                final stId = s['id'] as int;
                return ListTile(
                  title: Text(s['name']),
                  subtitle: Text("Roll No: ${s['roll_no']}"),
                  trailing: SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'Present', label: Text('P')),
                      ButtonSegment(value: 'Absent', label: Text('A')),
                    ],
                    selected: {attendance[stId] ?? 'Present'},
                    onSelectionChanged: (set) {
                      setState(() => attendance[stId] = set.first);
                    },
                  ),
                );
              },
            ),
          ),
        if (!loading && selectedClass != null && students.isNotEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton(
              onPressed: _submit,
              child: const Text("Save Attendance"),
            ),
          )
      ],
    );
  }
}

// ── Submit Grades Page ─────────────────────────────────────────────────────
class _SubmitGradesPage extends StatefulWidget {
  final int teacherId;
  final String subject;
  const _SubmitGradesPage({required this.teacherId, required this.subject});
  @override
  State<_SubmitGradesPage> createState() => _SubmitGradesPageState();
}

class _SubmitGradesPageState extends State<_SubmitGradesPage> {
  List<dynamic> classes = [];
  String? selectedClass;
  String term = "Unit Test 1";
  List<dynamic> students = [];
  Map<int, String> marks = {};
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _fetchClasses();
  }

  Future<void> _fetchClasses() async {
    final data = await getTeacherAssignments(widget.teacherId);
    if (mounted) setState(() { classes = data; loading = false; });
  }

  Future<void> _fetchStudents() async {
    if (selectedClass == null) return;
    setState(() => loading = true);
    final allStudents = await getStudents();
    final classStudents = allStudents.where((s) => s['class_name'] == selectedClass).toList();
    
    final existingGrades = await getGrades(selectedClass!, widget.subject, term);
    
    final marksMap = <int, String>{};
    for (var s in classStudents) {
      final existing = existingGrades.firstWhere((g) => g['student_id'] == s['id'], orElse: () => null);
      marksMap[s['id']] = existing != null ? existing['marks'] : '';
    }

    if (mounted) setState(() {
      students = classStudents;
      marks = marksMap;
      loading = false;
    });
  }

  Future<void> _submit() async {
    setState(() => loading = true);
    for (var entry in marks.entries) {
      if (entry.value.isEmpty) continue; // Skip empty marks
      await submitGrade({
        'student_id': entry.key,
        'class_name': selectedClass,
        'subject': widget.subject,
        'term': term,
        'marks': entry.value,
      });
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Grades saved!")));
    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (loading && classes.isEmpty) return const Center(child: CircularProgressIndicator());
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  decoration: const InputDecoration(labelText: "Select Class", border: OutlineInputBorder()),
                  value: selectedClass,
                  items: classes.map<DropdownMenuItem<String>>((c) {
                    return DropdownMenuItem(value: c['class_name'] as String, child: Text(c['class_name']));
                  }).toList(),
                  onChanged: (v) {
                    setState(() => selectedClass = v);
                    _fetchStudents();
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(labelText: "Term/Exam", border: OutlineInputBorder()),
                  controller: TextEditingController(text: term),
                  onChanged: (v) => term = v,
                  onSubmitted: (_) => _fetchStudents(),
                ),
              ),
            ],
          ),
        ),
        if (loading && selectedClass != null) const CircularProgressIndicator(),
        if (!loading && selectedClass != null && students.isEmpty)
          const Text("No students in this class."),
        if (!loading && selectedClass != null && students.isNotEmpty)
          Expanded(
            child: ListView.builder(
              itemCount: students.length,
              itemBuilder: (ctx, i) {
                final s = students[i];
                final stId = s['id'] as int;
                return ListTile(
                  title: Text(s['name']),
                  subtitle: Text("Roll No: ${s['roll_no']}"),
                  trailing: SizedBox(
                    width: 80,
                    child: TextFormField(
                      initialValue: marks[stId],
                      decoration: const InputDecoration(border: OutlineInputBorder(), hintText: "Marks"),
                      keyboardType: TextInputType.number,
                      onChanged: (v) => marks[stId] = v,
                    ),
                  ),
                );
              },
            ),
          ),
        if (!loading && selectedClass != null && students.isNotEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton(
              onPressed: _submit,
              child: const Text("Save Grades"),
            ),
          )
      ],
    );
  }
}
