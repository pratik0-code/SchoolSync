import 'package:flutter/material.dart';
import 'package:scl/services/api_service.dart';
import 'package:scl/components/pages/login.dart';

class SuperAdminDashboard extends StatefulWidget {
  const SuperAdminDashboard({super.key});

  @override
  State<SuperAdminDashboard> createState() => _SuperAdminDashboardState();
}

class _SuperAdminDashboardState extends State<SuperAdminDashboard> {
  int _selectedIndex = 0;
  final AuthSession _session = AuthSession();

  // Selected sub-page from Menu
  String? _activeMenuPage;

  // Live data
  List<dynamic> _admins = [];
  bool _loadingAdmins = false;

  // Add-admin form
  final _admNameCtrl = TextEditingController();
  final _admUserCtrl = TextEditingController();
  final _admPassCtrl = TextEditingController();
  final _admSchoolCtrl = TextEditingController();
  final _admAddressCtrl = TextEditingController();
  final _admPrincipalCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchAdmins();
  }

  @override
  void dispose() {
    for (final c in [_admNameCtrl, _admUserCtrl, _admPassCtrl, _admSchoolCtrl, _admAddressCtrl, _admPrincipalCtrl]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _fetchAdmins() async {
    setState(() => _loadingAdmins = true);
    try {
      final data = await getAdmins();
      if (mounted) setState(() => _admins = data);
    } catch (_) {}
    if (mounted) setState(() => _loadingAdmins = false);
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
                    const Text('ASPIRE', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF5E5A9D), letterSpacing: 1.2)),
                    Text('COLLEGE', style: TextStyle(fontSize: 10, color: Colors.grey.shade700, letterSpacing: 2)),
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
              title: 'Welcome Super Admin',
              time: 'Just now',
              content: 'Welcome to the SchoolSync Super Admin Portal. Use the Menu tab to manage school administrators.',
              icon: Icons.admin_panel_settings,
              iconColor: Colors.purple,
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
                  title: 'System Initialized',
                  time: '1 day ago',
                  content: 'Super Admin portal has been deployed successfully.',
                  icon: Icons.system_update_alt,
                  iconColor: Colors.green,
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
      _MenuItem('Manage Admins', 'Add, edit or remove school admins', Icons.manage_accounts),
      _MenuItem('Settings', 'System configurations', Icons.settings),
      _MenuItem('Logout', 'Sign out of super admin panel', Icons.logout, color: Colors.red),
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
                child: Text(_session.name?.isNotEmpty == true ? _session.name![0].toUpperCase() : 'S',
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
    if (title == 'Manage Admins') {
      content = _buildAdminsPage();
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

  // ── Admins Page ─────────────────────────────────────────────────────
  Widget _buildAdminsPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildAddAdminCard(),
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
                      const Text('All Admins', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87)),
                      const Spacer(),
                      IconButton(icon: const Icon(Icons.refresh_rounded, size: 20, color: Colors.grey), onPressed: _fetchAdmins),
                    ],
                  ),
                ),
                if (_loadingAdmins)
                  const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()))
                else if (_admins.isEmpty)
                  const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('No admins yet.', style: TextStyle(color: Colors.grey))))
                else
                  ...(_admins.map((a) => _buildAdminRow(a))),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddAdminCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Add New Admin', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87)),
          const SizedBox(height: 12),
          _field(_admNameCtrl, 'Full Name'),
          const SizedBox(height: 10),
          _field(_admUserCtrl, 'Username'),
          const SizedBox(height: 10),
          _field(_admPassCtrl, 'Password', obscure: true),
          const SizedBox(height: 10),
          _field(_admSchoolCtrl, 'School Name'),
          const SizedBox(height: 10),
          _field(_admAddressCtrl, 'School Address'),
          const SizedBox(height: 10),
          _field(_admPrincipalCtrl, "Principal's Name"),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton.icon(
              onPressed: _addAdmin,
              icon: const Icon(Icons.person_add_rounded, size: 18),
              label: const Text('Add Admin', style: TextStyle(fontSize: 14)),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF5E5A9D), foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdminRow(Map<String, dynamic> a) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0xFFF0F0F0)))),
      child: Row(
        children: [
          CircleAvatar(radius: 18, backgroundColor: const Color(0xFF5E5A9D).withOpacity(0.1),
            child: Text((a['name'] as String).isNotEmpty ? a['name'][0] : '?', style: const TextStyle(color: Color(0xFF5E5A9D), fontSize: 14, fontWeight: FontWeight.w600))),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(a['name'] as String, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
            Text('${a['school_name']} · ${a['address']} · Principal: ${a['principal_name']}',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
          ])),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: Colors.red, size: 20),
            onPressed: () => _deleteAdminConfirm(a),
          ),
        ],
      ),
    );
  }

  Future<void> _addAdmin() async {
    if (_admNameCtrl.text.isEmpty || _admUserCtrl.text.isEmpty || _admPassCtrl.text.isEmpty || _admSchoolCtrl.text.isEmpty) {
      _showSnack('Name, Username, Password, and School Name are required.');
      return;
    }
    final res = await addAdmin({
      'username': _admUserCtrl.text.trim(),
      'name': _admNameCtrl.text.trim(),
      'school_name': _admSchoolCtrl.text.trim(),
      'address': _admAddressCtrl.text.trim(),
      'principal_name': _admPrincipalCtrl.text.trim(),
      'password': _admPassCtrl.text,
    });
    if (res['statusCode'] == 200 || res['statusCode'] == 201) {
      _showSnack('Admin added!');
      for (final c in [_admNameCtrl, _admUserCtrl, _admPassCtrl, _admSchoolCtrl, _admAddressCtrl, _admPrincipalCtrl]) c.clear();
      _fetchAdmins();
    } else {
      _showSnack(res['detail'] ?? 'Error adding admin.');
    }
  }

  Future<void> _deleteAdminConfirm(Map<String, dynamic> a) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Admin?'),
        content: Text('Are you sure you want to remove ${a['name']}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('Delete')),
        ],
      ),
    );
    if (ok == true) {
      await deleteAdmin(a['id'] as int);
      _fetchAdmins();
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
