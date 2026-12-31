import 'package:material_ui/material_ui.dart';

class _AppNotification {
  _AppNotification({
    required this.title,
    required this.body,
    required this.category,
    required this.timeAgo,
    required this.icon,
    required this.color,
    this.unread = true,
  });

  final String title;
  final String body;
  final String category;
  final String timeAgo;
  final IconData icon;
  final Color color;
  bool unread;
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  static const _bg = Color(0xFF07080D);
  static const _surface = Color(0xFF10121C);
  static const _border = Color(0x18FFFFFF);
  static const _text = Color(0xFFF5F7FF);
  static const _muted = Color(0xFF9AA3BA);
  static const _violet = Color(0xFF7C3AED);
  static const _cyan = Color(0xFF06B6D4);
  static const _emerald = Color(0xFF10B981);

  String _selectedCategory = 'All';
  static const _categories = ['All', 'Challenges', 'Rewards', 'Reminders', 'Announcements'];

  // Notification preferences
  bool _challengeAlerts = true;
  bool _rewardAlerts = true;
  bool _announcementAlerts = true;
  bool _dailyReminders = true;
  String _reminderTime = '7:00 PM';

  final List<_AppNotification> _items = [
    _AppNotification(
      title: 'Daily Challenge Ready!',
      body: 'Today’s randomized civic question is live. Answer fast for bonus XP!',
      category: 'Challenges',
      timeAgo: '10m ago',
      icon: Icons.bolt_rounded,
      color: Color(0xFFF59E0B),
    ),
    _AppNotification(
      title: 'Reward Unlocked: Fact Checker',
      body: 'You completed the misinformation awareness challenge with 100% accuracy.',
      category: 'Rewards',
      timeAgo: '2h ago',
      icon: Icons.verified_rounded,
      color: _emerald,
    ),
    _AppNotification(
      title: 'Keep Your 14-Day Streak Alive',
      body: 'Spend 10 minutes on a quick lesson or quiz before midnight.',
      category: 'Reminders',
      timeAgo: '5h ago',
      icon: Icons.local_fire_department_rounded,
      color: Color(0xFFEC4899),
    ),
    _AppNotification(
      title: 'New Scenario Pack Added',
      body: 'Try the new "Community Park Budget Vote" decision-making scenario.',
      category: 'Announcements',
      timeAgo: '1d ago',
      icon: Icons.campaign_rounded,
      color: _cyan,
      unread: false,
    ),
    _AppNotification(
      title: 'You Reached Level 5 — Leader',
      body: 'Claim your milestone reward in the Badges & Rewards hub.',
      category: 'Rewards',
      timeAgo: '2d ago',
      icon: Icons.emoji_events_rounded,
      color: _violet,
      unread: false,
    ),
  ];

  List<_AppNotification> get _filtered => _selectedCategory == 'All'
      ? _items
      : _items.where((n) => n.category == _selectedCategory).toList();

  int get _unreadCount => _items.where((n) => n.unread).length;

  void _markAllRead() {
    setState(() {
      for (final item in _items) {
        item.unread = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: _bg,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: const IconThemeData(color: _text),
          title: Text(
            _unreadCount > 0 ? 'Notifications ($_unreadCount)' : 'Notifications',
            style: const TextStyle(color: _text, fontWeight: FontWeight.w800),
          ),
          actions: [
            if (_unreadCount > 0)
              TextButton(
                onPressed: _markAllRead,
                child: const Text('Mark all read', style: TextStyle(color: Color(0xFF67E8F9), fontWeight: FontWeight.w700)),
              ),
          ],
          bottom: const TabBar(
            labelColor: Color(0xFF67E8F9),
            unselectedLabelColor: _muted,
            indicatorColor: _cyan,
            tabs: [
              Tab(text: 'Inbox'),
              Tab(text: 'Preferences'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildInboxTab(),
            _buildPreferencesTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildInboxTab() {
    final visible = _filtered;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 740),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _categories.map((cat) {
                    final active = cat == _selectedCategory;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(cat),
                        selected: active,
                        onSelected: (_) => setState(() => _selectedCategory = cat),
                        selectedColor: _violet.withValues(alpha: 0.35),
                        backgroundColor: _surface,
                        labelStyle: TextStyle(color: active ? Colors.white : _muted, fontWeight: FontWeight.w600),
                        side: BorderSide(color: active ? const Color(0xFF8B5CF6) : _border),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 18),
              if (visible.isEmpty)
                Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: _surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _border),
                  ),
                  child: const Text(
                    'You’re all caught up!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: _muted, fontSize: 15),
                  ),
                )
              else
                ...visible.map(
                  (n) => GestureDetector(
                    onTap: () => setState(() => n.unread = !n.unread),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: n.unread ? _violet.withValues(alpha: 0.12) : _surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: n.unread ? _violet.withValues(alpha: 0.4) : _border),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: n.color.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(n.icon, color: n.color, size: 22),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    if (n.unread) ...[
                                      const CircleAvatar(radius: 3.5, backgroundColor: Color(0xFF67E8F9)),
                                      const SizedBox(width: 6),
                                    ],
                                    Expanded(
                                      child: Text(
                                        n.title,
                                        style: const TextStyle(color: _text, fontSize: 14.5, fontWeight: FontWeight.w700),
                                      ),
                                    ),
                                    Text(n.timeAgo, style: const TextStyle(color: _muted, fontSize: 11.5)),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(n.body, style: const TextStyle(color: _muted, fontSize: 13, height: 1.45)),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => setState(() => _items.remove(n)),
                            icon: const Icon(Icons.close_rounded, color: _muted, size: 18),
                            tooltip: 'Dismiss',
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPreferencesTab() {
    const times = ['8:00 AM', '12:30 PM', '7:00 PM', '9:00 PM'];
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 740),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: _surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _border),
                ),
                child: Column(
                  children: [
                    SwitchListTile(
                      title: const Text('Challenge Alerts', style: TextStyle(color: _text, fontWeight: FontWeight.w600)),
                      subtitle: const Text('Notify when daily or weekly challenges launch', style: TextStyle(color: _muted, fontSize: 12)),
                      value: _challengeAlerts,
                      activeThumbColor: _cyan,
                      onChanged: (v) => setState(() => _challengeAlerts = v),
                    ),
                    const Divider(color: _border, height: 1),
                    SwitchListTile(
                      title: const Text('Rewards & Badges', style: TextStyle(color: _text, fontWeight: FontWeight.w600)),
                      subtitle: const Text('XP milestones, new badges, and level-ups', style: TextStyle(color: _muted, fontSize: 12)),
                      value: _rewardAlerts,
                      activeThumbColor: _cyan,
                      onChanged: (v) => setState(() => _rewardAlerts = v),
                    ),
                    const Divider(color: _border, height: 1),
                    SwitchListTile(
                      title: const Text('Announcements', style: TextStyle(color: _text, fontWeight: FontWeight.w600)),
                      subtitle: const Text('New lessons, scenarios, and community news', style: TextStyle(color: _muted, fontSize: 12)),
                      value: _announcementAlerts,
                      activeThumbColor: _cyan,
                      onChanged: (v) => setState(() => _announcementAlerts = v),
                    ),
                    const Divider(color: _border, height: 1),
                    SwitchListTile(
                      title: const Text('Personalized Learning Reminders', style: TextStyle(color: _text, fontWeight: FontWeight.w600)),
                      subtitle: const Text('Gentle daily nudge to keep your streak alive', style: TextStyle(color: _muted, fontSize: 12)),
                      value: _dailyReminders,
                      activeThumbColor: _cyan,
                      onChanged: (v) => setState(() => _dailyReminders = v),
                    ),
                  ],
                ),
              ),
              if (_dailyReminders) ...[
                const SizedBox(height: 18),
                const Text('Preferred Reminder Time', style: TextStyle(color: _text, fontSize: 15.5, fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: times
                      .map(
                        (t) => ChoiceChip(
                          label: Text(t),
                          selected: _reminderTime == t,
                          onSelected: (_) => setState(() => _reminderTime = t),
                          selectedColor: _violet.withValues(alpha: 0.35),
                          backgroundColor: _surface,
                          labelStyle: TextStyle(color: _reminderTime == t ? Colors.white : _muted, fontWeight: FontWeight.w600),
                          side: BorderSide(color: _reminderTime == t ? const Color(0xFF8B5CF6) : _border),
                        ),
                      )
                      .toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
