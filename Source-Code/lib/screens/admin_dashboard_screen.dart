import 'package:material_ui/material_ui.dart';

class _AdminUser {
  _AdminUser({
    required this.name,
    required this.email,
    required this.role,
    required this.active,
  });

  final String name;
  final String email;
  final String role;
  bool active;
}

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  static const _bg = Color(0xFF07080D);
  static const _surface = Color(0xFF10121C);
  static const _border = Color(0x18FFFFFF);
  static const _text = Color(0xFFF5F7FF);
  static const _muted = Color(0xFF9AA3BA);
  static const _violet = Color(0xFF7C3AED);
  static const _cyan = Color(0xFF06B6D4);
  static const _emerald = Color(0xFF10B981);

  final List<_AdminUser> _users = [
    _AdminUser(name: 'Maya Patel', email: 'maya@playvia.app', role: 'Player', active: true),
    _AdminUser(name: 'Arjun Nair', email: 'arjun@playvia.app', role: 'Player', active: true),
    _AdminUser(name: 'Sofia Chen', email: 'sofia@playvia.app', role: 'Moderator', active: true),
    _AdminUser(name: 'Liam Brooks', email: 'liam@playvia.app', role: 'Player', active: false),
  ];

  final List<String> _questions = [
    'What is the primary purpose of voting in an election?',
    'Which branch of government interprets laws?',
    'What is the main goal of Freedom of Information (FOI) laws?',
  ];

  final List<String> _categories = [
    'Democracy',
    'Fundamental Rights',
    'Government Services',
    'Responsibilities',
    'Public Awareness',
  ];

  final List<String> _challenges = [
    'Explore Local Election Process (+150 XP)',
    'Map Your Fundamental Rights (+200 XP)',
    'Navigate Public e-Services (+180 XP)',
  ];

  final List<String> _announcements = [
    'New Community Park Budget Vote scenario pack is now live!',
    'Weekly leaderboard resets every Sunday at midnight.',
  ];

  static const _weeklyEngagement = [
    ('Mon', 0.48),
    ('Tue', 0.66),
    ('Wed', 0.54),
    ('Thu', 0.85),
    ('Fri', 0.72),
    ('Sat', 0.96),
    ('Sun', 0.79),
  ];

  void _itemDialog({
    required String title,
    required String hint,
    String initialValue = '',
    required void Function(String) onSave,
  }) {
    final ctrl = TextEditingController(text: initialValue);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: _border),
        ),
        title: Text(title, style: const TextStyle(color: _text, fontWeight: FontWeight.w800)),
        content: TextField(
          controller: ctrl,
          maxLines: 2,
          style: const TextStyle(color: _text),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFF64748B)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel', style: TextStyle(color: _muted)),
          ),
          ElevatedButton(
            onPressed: () {
              final value = ctrl.text.trim();
              if (value.isNotEmpty) {
                setState(() => onSave(value));
              }
              Navigator.of(ctx).pop();
            },
            child: Text(initialValue.isEmpty ? 'Add' : 'Save'),
          ),
        ],
      ),
    );
  }

  void _exportReport() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Report exported: ${_users.length} users, ${_questions.length} questions, ${_challenges.length} challenges.',
        ),
        duration: const Duration(milliseconds: 1800),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 6,
      child: Scaffold(
        backgroundColor: _bg,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: const IconThemeData(color: _text),
          title: const Text('Admin Dashboard', style: TextStyle(color: _text, fontWeight: FontWeight.w800)),
          bottom: const TabBar(
            isScrollable: true,
            labelColor: Color(0xFF67E8F9),
            unselectedLabelColor: _muted,
            indicatorColor: _cyan,
            tabs: [
              Tab(text: 'Analytics'),
              Tab(text: 'Users'),
              Tab(text: 'Questions'),
              Tab(text: 'Categories'),
              Tab(text: 'Challenges'),
              Tab(text: 'Announcements'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildAnalyticsTab(),
            _buildUsersTab(),
            _buildListTab(
              title: 'Civic Questions',
              items: _questions,
              onAdd: () => _itemDialog(
                title: 'Add Question',
                hint: 'Enter quiz question...',
                onSave: (v) => _questions.add(v),
              ),
              onEdit: (i) => _itemDialog(
                title: 'Edit Question',
                hint: 'Update quiz question...',
                initialValue: _questions[i],
                onSave: (v) => _questions[i] = v,
              ),
              onRemove: (i) => setState(() => _questions.removeAt(i)),
              icon: Icons.quiz_rounded,
            ),
            _buildListTab(
              title: 'Categories',
              items: _categories,
              onAdd: () => _itemDialog(
                title: 'Add Category',
                hint: 'Enter category name...',
                onSave: (v) => _categories.add(v),
              ),
              onEdit: (i) => _itemDialog(
                title: 'Edit Category',
                hint: 'Update category name...',
                initialValue: _categories[i],
                onSave: (v) => _categories[i] = v,
              ),
              onRemove: (i) => setState(() => _categories.removeAt(i)),
              icon: Icons.category_rounded,
            ),
            _buildListTab(
              title: 'Challenges',
              items: _challenges,
              onAdd: () => _itemDialog(
                title: 'Add Challenge',
                hint: 'Title (+XP)',
                onSave: (v) => _challenges.add(v),
              ),
              onEdit: (i) => _itemDialog(
                title: 'Edit Challenge',
                hint: 'Update challenge...',
                initialValue: _challenges[i],
                onSave: (v) => _challenges[i] = v,
              ),
              onRemove: (i) => setState(() => _challenges.removeAt(i)),
              icon: Icons.flag_rounded,
            ),
            _buildListTab(
              title: 'Announcements',
              items: _announcements,
              onAdd: () => _itemDialog(
                title: 'Post Announcement',
                hint: 'Enter announcement...',
                onSave: (v) => _announcements.insert(0, v),
              ),
              onEdit: (i) => _itemDialog(
                title: 'Edit Announcement',
                hint: 'Update announcement...',
                initialValue: _announcements[i],
                onSave: (v) => _announcements[i] = v,
              ),
              onRemove: (i) => setState(() => _announcements.removeAt(i)),
              icon: Icons.campaign_rounded,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalyticsTab() {
    final activeUsers = _users.where((u) => u.active).length;
    final kpis = [
      ('50,240', 'Total Users', _violet, Icons.groups_rounded),
      ('$activeUsers / ${_users.length}', 'Active (Demo)', _cyan, Icons.verified_user_rounded),
      ('${_questions.length}', 'Questions', _emerald, Icons.quiz_rounded),
      ('${_challenges.length}', 'Challenges', const Color(0xFFF59E0B), Icons.flag_rounded),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Analytics Reports', style: TextStyle(color: _text, fontSize: 18, fontWeight: FontWeight.w800)),
                  OutlinedButton.icon(
                    onPressed: _exportReport,
                    icon: const Icon(Icons.download_rounded, size: 17, color: Color(0xFF67E8F9)),
                    label: const Text('Export Report', style: TextStyle(color: Color(0xFF67E8F9))),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.5,
                children: kpis
                    .map(
                      (k) => Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: _surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: _border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(k.$4, color: k.$3, size: 24),
                            const SizedBox(height: 10),
                            Text(k.$1, style: const TextStyle(color: _text, fontSize: 22, fontWeight: FontWeight.w800)),
                            Text(k.$2, style: const TextStyle(color: _muted, fontSize: 12.5)),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: _border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Weekly Engagement', style: TextStyle(color: _text, fontSize: 16, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 18),
                    SizedBox(
                      height: 130,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: _weeklyEngagement
                            .map(
                              (d) => Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Container(
                                      width: 24,
                                      height: 92 * d.$2,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(8),
                                        gradient: const LinearGradient(
                                          begin: Alignment.bottomCenter,
                                          end: Alignment.topCenter,
                                          colors: [_violet, _cyan],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(d.$1, style: const TextStyle(color: _muted, fontSize: 11.5, fontWeight: FontWeight.w600)),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUsersTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: _users.length,
      itemBuilder: (context, i) {
        final u = _users[i];
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: _surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: _border),
          ),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: _violet.withValues(alpha: 0.28),
              child: Text(u.name[0], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
            ),
            title: Text(u.name, style: const TextStyle(color: _text, fontWeight: FontWeight.w700)),
            subtitle: Text('${u.email} • ${u.role}', style: const TextStyle(color: _muted, fontSize: 12.5)),
            trailing: GestureDetector(
              onTap: () => setState(() => u.active = !u.active),
              child: Chip(
                label: Text(u.active ? 'Active' : 'Paused'),
                backgroundColor: (u.active ? _emerald : const Color(0xFFEF4444)).withValues(alpha: 0.18),
                labelStyle: TextStyle(
                  color: u.active ? const Color(0xFF6EE7B7) : const Color(0xFFFCA5A5),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
                side: BorderSide.none,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildListTab({
    required String title,
    required List<String> items,
    required VoidCallback onAdd,
    required void Function(int) onEdit,
    required void Function(int) onRemove,
    required IconData icon,
  }) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(color: _text, fontSize: 18, fontWeight: FontWeight.w800)),
            ElevatedButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _violet,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                shape: const StadiumBorder(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        ...List.generate(
          items.length,
          (i) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: _surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _border),
            ),
            child: ListTile(
              leading: Icon(icon, color: const Color(0xFF67E8F9)),
              title: Text(items[i], style: const TextStyle(color: _text, fontSize: 14)),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: () => onEdit(i),
                    icon: const Icon(Icons.edit_outlined, color: Color(0xFF67E8F9), size: 20),
                    tooltip: 'Edit',
                  ),
                  IconButton(
                    onPressed: () => onRemove(i),
                    icon: const Icon(Icons.delete_outline_rounded, color: _muted, size: 20),
                    tooltip: 'Delete',
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
