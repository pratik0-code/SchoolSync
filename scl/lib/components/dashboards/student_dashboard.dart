import 'package:flutter/material.dart';
import 'package:scl/services/api_service.dart';
import 'package:scl/components/pages/login.dart';
import 'package:url_launcher/url_launcher.dart';

class StudentDashboard extends StatefulWidget {
  const StudentDashboard({super.key});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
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
      role: 'student',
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

  // ---------------------------------------------------------
  // MENU TAB
  // ---------------------------------------------------------
  Widget _buildMenuTab() {
    final menuItems = [
      _MenuItem('Account', 'Monthly Bills and Receipts', Icons.account_balance_wallet),
      _MenuItem('Survey', 'We value your feedback, Join our survey', Icons.assignment),
      _MenuItem('Online Class', 'Join Online Class', Icons.laptop_mac),
      _MenuItem('E-Classroom', 'Multiple Choice Questions', Icons.fact_check),
      _MenuItem('Assignments', 'View & Submit Assignments', Icons.edit_document),
      _MenuItem('Attendance', 'Monthly & aggregate Reports', Icons.co_present),
      _MenuItem('Homework', 'Daily Homeworks', Icons.menu_book),
      _MenuItem('Report Card', 'View Exam Results', Icons.workspace_premium),
      _MenuItem('Routine', 'Exams & Class Routine', Icons.calendar_month),
      _MenuItem('Reading Materials', 'View Notes & Resources', Icons.library_books),
      _MenuItem('Events', 'Programs & Activities', Icons.event_available),
      _MenuItem('Gallery', 'Photo Gallery', Icons.photo_library),
      _MenuItem('Library', 'Issued & Returned Books', Icons.local_library),
      _MenuItem('Student Club', 'Club, Events and Notifications', Icons.groups),
      _MenuItem('Downloads', 'Study Materials & Files', Icons.download),
      _MenuItem('Video', 'Video Gallery', Icons.play_circle_outline),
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
                child: Text(_session.name?.isNotEmpty == true ? _session.name![0].toUpperCase() : 'S',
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
    if (title == 'Report Card') {
      content = _ReportCardPage(studentId: _session.userId ?? 0);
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
}

class _MenuItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color? color;

  _MenuItem(this.title, this.subtitle, this.icon, {this.color});
}

// ── Report Card Page ───────────────────────────────────────────────────────
class _ReportCardPage extends StatefulWidget {
  final int studentId;
  const _ReportCardPage({required this.studentId});

  @override
  State<_ReportCardPage> createState() => _ReportCardPageState();
}

class _ReportCardPageState extends State<_ReportCardPage> {
  List<dynamic> grades = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    final data = await getStudentGrades(widget.studentId);
    if (mounted) setState(() { grades = data; loading = false; });
  }

  Future<void> _downloadPDF() async {
    // Determine the IP address correctly if running on emulator vs physical device
    // Since baseUrl is typically http://10.0.2.2:8000 or http://192.168...
    final url = Uri.parse("$baseUrl/grades/student/${widget.studentId}/report.pdf");
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not launch PDF.')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());

    return Column(
      children: [
        if (grades.isNotEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton.icon(
              onPressed: _downloadPDF,
              icon: const Icon(Icons.picture_as_pdf),
              label: const Text('Download Official PDF Report'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5E5A9D),
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(50),
              ),
            ),
          ),
        Expanded(
          child: grades.isEmpty
              ? const Center(child: Text("No examination results available yet."))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: grades.length,
                  itemBuilder: (context, index) {
                    final g = grades[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: const Color(0xFF5E5A9D).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.menu_book, color: Color(0xFF5E5A9D)),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(g['subject'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                  const SizedBox(height: 4),
                                  Text(g['term'] as String, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                const Text("Marks", style: TextStyle(fontSize: 10, color: Colors.grey)),
                                Text(g['marks'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Color(0xFF5E5A9D))),
                              ],
                            ),
                          ],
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