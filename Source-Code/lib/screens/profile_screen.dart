import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import 'playvia_landing_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.initialName,
    required this.userEmail,
    required this.totalPoints,
    required this.completedChallenges,
  });

  final String initialName;
  final String userEmail;
  final int totalPoints;
  final int completedChallenges;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const _bg = Color(0xFF07080D);
  static const _surface = Color(0xFF10121C);
  static const _border = Color(0x18FFFFFF);
  static const _text = Color(0xFFF5F7FF);
  static const _muted = Color(0xFF9AA3BA);
  static const _violet = Color(0xFF7C3AED);
  static const _cyan = Color(0xFF06B6D4);
  static const _emerald = Color(0xFF10B981);

  late TextEditingController _usernameCtrl;
  late TextEditingController _bioCtrl;
  late String _username;
  String _bio = 'Curious civic learner exploring democracy, rights & public services.';
  int _avatarIndex = 0;
  int _themeIndex = 0;
  int _frameIndex = 2; // Gold default

  bool _pushNotifications = true;
  bool _dailyReminders = true;
  bool _privateProfile = false;

  static const _avatarPresets = [
    (Icons.person_rounded, [Color(0xFF7C3AED), Color(0xFF06B6D4)]),
    (Icons.sports_esports_rounded, [Color(0xFFEC4899), Color(0xFF8B5CF6)]),
    (Icons.rocket_launch_rounded, [Color(0xFF06B6D4), Color(0xFF10B981)]),
    (Icons.bolt_rounded, [Color(0xFFF59E0B), Color(0xFFEF4444)]),
    (Icons.auto_awesome_rounded, [Color(0xFF6366F1), Color(0xFF22D3EE)]),
    (Icons.public_rounded, [Color(0xFF10B981), Color(0xFF3B82F6)]),
  ];

  static const _profileThemes = [
    ('Obsidian Violet', [Color(0xFF7C3AED), Color(0xFF06B6D4)]),
    ('Cyber Cyan', [Color(0xFF0891B2), Color(0xFF10B981)]),
    ('Emerald Glow', [Color(0xFF059669), Color(0xFF22D3EE)]),
    ('Sunset Ember', [Color(0xFFEC4899), Color(0xFFF59E0B)]),
  ];

  static const _achievementFrames = [
    ('None', Color(0x00FFFFFF), 0.0),
    ('Bronze', Color(0xFFCD7F32), 3.0),
    ('Silver', Color(0xFFCBD5E1), 3.5),
    ('Gold', Color(0xFFF59E0B), 4.0),
    ('Champion', Color(0xFF22D3EE), 4.5),
  ];

  static const _achievements = [
    ('First Win', 'Complete your first challenge', Icons.emoji_events_rounded, Color(0xFFF59E0B), true),
    ('7-Day Streak', 'Play 7 days in a row', Icons.local_fire_department_rounded, Color(0xFFEC4899), true),
    ('Team Player', 'Join 5 group sessions', Icons.groups_rounded, Color(0xFF06B6D4), true),
    ('XP Hunter', 'Reach 5,000 total XP', Icons.auto_awesome_rounded, Color(0xFF8B5CF6), false),
  ];

  @override
  void initState() {
    super.initState();
    _username = widget.initialName;
    _usernameCtrl = TextEditingController(text: _username);
    _bioCtrl = TextEditingController(text: _bio);
  }

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  void _editDetails() {
    _usernameCtrl.text = _username;
    _bioCtrl.text = _bio;
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: _surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: _border),
        ),
        title: const Text('Edit Profile Details', style: TextStyle(color: _text, fontWeight: FontWeight.w800)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _usernameCtrl,
              style: const TextStyle(color: _text),
              decoration: InputDecoration(
                labelText: 'Username',
                labelStyle: const TextStyle(color: _muted),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.04),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: _border)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _bioCtrl,
              maxLines: 3,
              style: const TextStyle(color: _text),
              decoration: InputDecoration(
                labelText: 'Bio',
                labelStyle: const TextStyle(color: _muted),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.04),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: _border)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel', style: TextStyle(color: _muted)),
          ),
          ElevatedButton(
            onPressed: () {
              final nextName = _usernameCtrl.text.trim();
              final nextBio = _bioCtrl.text.trim();
              setState(() {
                if (nextName.length >= 2) _username = nextName;
                if (nextBio.isNotEmpty) _bio = nextBio;
              });
              Navigator.of(context).pop();
            },
            style: ElevatedButton.styleFrom(backgroundColor: _violet, foregroundColor: Colors.white, shape: const StadiumBorder()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _pickAvatar() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: _surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Choose Avatar', style: TextStyle(color: _text, fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 14,
              runSpacing: 14,
              children: List.generate(_avatarPresets.length, (index) {
                final preset = _avatarPresets[index];
                final selected = index == _avatarIndex;
                return GestureDetector(
                  onTap: () {
                    setState(() => _avatarIndex = index);
                    Navigator.of(context).pop();
                  },
                  child: Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(colors: preset.$2),
                      border: selected ? Border.all(color: Colors.white, width: 3) : null,
                    ),
                    child: Icon(preset.$1, color: Colors.white, size: 28),
                  ),
                );
              }),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Future<void> _logout() async {
    await AuthService.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const PlayviaLandingScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final preset = _avatarPresets[_avatarIndex];
    final themeColors = _profileThemes[_themeIndex].$2;
    final frame = _achievementFrames[_frameIndex];

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: _text),
        title: const Text('Profile & Settings', style: TextStyle(color: _text, fontWeight: FontWeight.w800)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Profile header with selected theme & achievement frame
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: themeColors.first.withValues(alpha: 0.4)),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        themeColors.first.withValues(alpha: 0.25),
                        _surface,
                        themeColors.last.withValues(alpha: 0.14),
                      ],
                    ),
                  ),
                  child: Column(
                    children: [
                      Stack(
                        children: [
                          Container(
                            padding: EdgeInsets.all(frame.$3 > 0 ? 4 : 0),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: frame.$3 > 0 ? Border.all(color: frame.$2, width: frame.$3) : null,
                            ),
                            child: Container(
                              width: 84,
                              height: 84,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(colors: preset.$2),
                              ),
                              child: Icon(preset.$1, color: Colors.white, size: 40),
                            ),
                          ),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: GestureDetector(
                              onTap: _pickAvatar,
                              child: Container(
                                width: 30,
                                height: 30,
                                decoration: BoxDecoration(
                                  color: _cyan,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: _surface, width: 2.5),
                                ),
                                child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 15),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_username, style: const TextStyle(color: _text, fontSize: 22, fontWeight: FontWeight.w800)),
                          IconButton(
                            onPressed: _editDetails,
                            icon: const Icon(Icons.edit_rounded, color: Color(0xFF67E8F9), size: 18),
                            tooltip: 'Edit profile details',
                          ),
                        ],
                      ),
                      Text(widget.userEmail, style: const TextStyle(color: _muted, fontSize: 13)),
                      const SizedBox(height: 8),
                      Text(_bio, textAlign: TextAlign.center, style: const TextStyle(color: _text, fontSize: 13.5, height: 1.4)),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Profile Theme Selector
                const Text('Profile Theme', style: TextStyle(color: _text, fontSize: 16.5, fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: List.generate(_profileThemes.length, (i) {
                    final t = _profileThemes[i];
                    final selected = i == _themeIndex;
                    return ChoiceChip(
                      label: Text(t.$1),
                      selected: selected,
                      onSelected: (_) => setState(() => _themeIndex = i),
                      selectedColor: t.$2.first.withValues(alpha: 0.35),
                      backgroundColor: _surface,
                      labelStyle: TextStyle(color: selected ? Colors.white : _muted, fontWeight: FontWeight.w600),
                      side: BorderSide(color: selected ? t.$2.first : _border),
                    );
                  }),
                ),
                const SizedBox(height: 18),

                // Achievement Frame Selector
                const Text('Achievement Frame', style: TextStyle(color: _text, fontSize: 16.5, fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: List.generate(_achievementFrames.length, (i) {
                    final f = _achievementFrames[i];
                    final selected = i == _frameIndex;
                    return ChoiceChip(
                      label: Text(f.$1),
                      selected: selected,
                      onSelected: (_) => setState(() => _frameIndex = i),
                      selectedColor: (f.$3 > 0 ? f.$2 : _violet).withValues(alpha: 0.3),
                      backgroundColor: _surface,
                      labelStyle: TextStyle(color: selected ? Colors.white : _muted, fontWeight: FontWeight.w600),
                      side: BorderSide(color: selected ? (f.$3 > 0 ? f.$2 : _violet) : _border),
                    );
                  }),
                ),
                const SizedBox(height: 22),

                // Profile Statistics
                const Text('Profile Statistics', style: TextStyle(color: _text, fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _MiniMetric(label: 'Total XP', value: '${widget.totalPoints}', color: const Color(0xFFF59E0B))),
                    const SizedBox(width: 8),
                    Expanded(child: _MiniMetric(label: 'Challenges', value: '${widget.completedChallenges}', color: _emerald)),
                    const SizedBox(width: 8),
                    const Expanded(child: _MiniMetric(label: 'Hours', value: '18.5h', color: _cyan)),
                    const SizedBox(width: 8),
                    const Expanded(child: _MiniMetric(label: 'Streak', value: '14d', color: Color(0xFFEC4899))),
                  ],
                ),
                const SizedBox(height: 24),

                // Achievements
                const Text('Achievements', style: TextStyle(color: _text, fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                ..._achievements.map(
                  (a) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: _surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: a.$5 ? a.$4.withValues(alpha: 0.35) : _border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: a.$4.withValues(alpha: a.$5 ? 0.2 : 0.08),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(a.$3, color: a.$5 ? a.$4 : _muted, size: 22),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(a.$1, style: const TextStyle(color: _text, fontWeight: FontWeight.w700, fontSize: 14.5)),
                              Text(a.$2, style: const TextStyle(color: _muted, fontSize: 12.5)),
                            ],
                          ),
                        ),
                        Icon(
                          a.$5 ? Icons.verified_rounded : Icons.lock_outline_rounded,
                          color: a.$5 ? const Color(0xFF34D399) : _muted,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Account Settings
                const Text('Account Settings', style: TextStyle(color: _text, fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    color: _surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _border),
                  ),
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: const Text('Push Notifications', style: TextStyle(color: _text, fontWeight: FontWeight.w600)),
                        subtitle: const Text('Match invites and XP milestones', style: TextStyle(color: _muted, fontSize: 12)),
                        value: _pushNotifications,
                        activeThumbColor: _cyan,
                        onChanged: (v) => setState(() => _pushNotifications = v),
                      ),
                      const Divider(color: _border, height: 1),
                      SwitchListTile(
                        title: const Text('Daily Reminders', style: TextStyle(color: _text, fontWeight: FontWeight.w600)),
                        subtitle: const Text('Keep your active streak alive', style: TextStyle(color: _muted, fontSize: 12)),
                        value: _dailyReminders,
                        activeThumbColor: _cyan,
                        onChanged: (v) => setState(() => _dailyReminders = v),
                      ),
                      const Divider(color: _border, height: 1),
                      SwitchListTile(
                        title: const Text('Private Profile', style: TextStyle(color: _text, fontWeight: FontWeight.w600)),
                        subtitle: const Text('Hide stats from public leaderboards', style: TextStyle(color: _muted, fontSize: 12)),
                        value: _privateProfile,
                        activeThumbColor: _cyan,
                        onChanged: (v) => setState(() => _privateProfile = v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  onPressed: _logout,
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Sign Out'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFFCA5A5),
                    side: const BorderSide(color: Color(0x44EF4444)),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: const StadiumBorder(),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniMetric extends StatelessWidget {
  const _MiniMetric({required this.label, required this.value, required this.color});
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF10121C),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0x18FFFFFF)),
      ),
      child: Column(
        children: [
          Text(value, style: TextStyle(color: color, fontSize: 19, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: Color(0xFF9AA3BA), fontSize: 11.5)),
        ],
      ),
    );
  }
}
