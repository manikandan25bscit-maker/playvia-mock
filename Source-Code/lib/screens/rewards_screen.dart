import 'package:material_ui/material_ui.dart';

class _Milestone {
  _Milestone({
    required this.title,
    required this.description,
    required this.xpReward,
    required this.icon,
    this.claimed = false,
  });

  final String title;
  final String description;
  final int xpReward;
  final IconData icon;
  bool claimed;
}

class RewardsScreen extends StatefulWidget {
  const RewardsScreen({super.key, required this.initialPoints});

  final int initialPoints;

  @override
  State<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends State<RewardsScreen> {
  static const _bg = Color(0xFF07080D);
  static const _surface = Color(0xFF10121C);
  static const _border = Color(0x18FFFFFF);
  static const _text = Color(0xFFF5F7FF);
  static const _muted = Color(0xFF9AA3BA);
  static const _violet = Color(0xFF7C3AED);
  static const _cyan = Color(0xFF06B6D4);
  static const _emerald = Color(0xFF10B981);
  static const _pink = Color(0xFFEC4899);

  late int _xp;
  int _streakDays = 14;
  bool _streakBonusClaimed = false;

  final List<_Milestone> _milestones = [
    _Milestone(
      title: 'Civic Starter',
      description: 'Complete your first daily challenge.',
      xpReward: 150,
      icon: Icons.bolt_rounded,
      claimed: true,
    ),
    _Milestone(
      title: 'Quiz Streaker',
      description: 'Score 80%+ on any civic knowledge quiz.',
      xpReward: 250,
      icon: Icons.quiz_rounded,
    ),
    _Milestone(
      title: 'Community Builder',
      description: 'Finish a realistic civic scenario game.',
      xpReward: 300,
      icon: Icons.public_rounded,
    ),
    _Milestone(
      title: 'Knowledge Seeker',
      description: 'Read 3 structured lessons in the library.',
      xpReward: 200,
      icon: Icons.menu_book_rounded,
    ),
  ];

  static const _levels = [
    (1, 'Observer', 0),
    (2, 'Learner', 500),
    (3, 'Advocate', 1200),
    (4, 'Contributor', 2000),
    (5, 'Leader', 2800),
    (6, 'Champion', 3600),
  ];

  static const _badges = [
    ('First Step', Icons.flag_rounded, Color(0xFF06B6D4), true),
    ('7-Day Fire', Icons.local_fire_department_rounded, Color(0xFFEC4899), true),
    ('Fact Checker', Icons.verified_rounded, Color(0xFF10B981), true),
    ('Rights Pro', Icons.balance_rounded, Color(0xFF8B5CF6), false),
    ('Top 3 Rank', Icons.emoji_events_rounded, Color(0xFFF59E0B), false),
    ('AI Scholar', Icons.auto_awesome_rounded, Color(0xFF3B82F6), false),
  ];

  @override
  void initState() {
    super.initState();
    _xp = widget.initialPoints;
  }

  (int level, String title, int nextThreshold) get _currentLevelInfo {
    var current = _levels.first;
    var nextThreshold = _levels.last.$3;
    for (var i = 0; i < _levels.length; i++) {
      if (_xp >= _levels[i].$3) {
        current = _levels[i];
        nextThreshold = i + 1 < _levels.length ? _levels[i + 1].$3 : _levels[i].$3;
      }
    }
    return (current.$1, current.$2, nextThreshold);
  }

  void _showCelebration({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Close celebration',
      barrierColor: const Color(0xBF04050A),
      transitionDuration: const Duration(milliseconds: 360),
      pageBuilder: (context, _, __) => Center(
        child: Material(
          color: Colors.transparent,
          child: Container(
            width: 340,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: _surface,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: color.withValues(alpha: 0.55)),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.35),
                  blurRadius: 42,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.2, end: 1.0),
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.elasticOut,
                  builder: (_, scale, child) => Transform.scale(scale: scale, child: child),
                  child: CircleAvatar(
                    radius: 36,
                    backgroundColor: color.withValues(alpha: 0.2),
                    child: Icon(icon, color: color, size: 38),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: _text, fontSize: 22, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: _muted, fontSize: 14, height: 1.45),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _violet,
                      foregroundColor: Colors.white,
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                    ),
                    child: const Text('Awesome!', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      transitionBuilder: (_, anim, __, child) => ScaleTransition(
        scale: CurvedAnimation(parent: anim, curve: Curves.easeOutBack),
        child: FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  void _claimDailyStreakBonus() {
    if (_streakBonusClaimed) return;
    setState(() {
      _streakBonusClaimed = true;
      _streakDays += 1;
      _xp += 100;
    });
    _showCelebration(
      title: 'Streak Bonus Claimed!',
      subtitle: 'You reached a $_streakDays-day streak and earned +100 XP!',
      icon: Icons.local_fire_department_rounded,
      color: _pink,
    );
  }

  void _claim(_Milestone m) {
    if (m.claimed) return;
    setState(() {
      m.claimed = true;
      _xp += m.xpReward;
    });
    _showCelebration(
      title: 'Milestone Unlocked!',
      subtitle: '"${m.title}" complete — +${m.xpReward} XP added to your profile.',
      icon: Icons.emoji_events_rounded,
      color: const Color(0xFFF59E0B),
    );
  }

  @override
  Widget build(BuildContext context) {
    final info = _currentLevelInfo;
    final currentBase = _levels.firstWhere((l) => l.$1 == info.$1).$3;
    final span = (info.$3 - currentBase).clamp(1, 10000);
    final progress = info.$3 == currentBase ? 1.0 : ((_xp - currentBase) / span).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: _text),
        title: const Text('Badges & Rewards', style: TextStyle(color: _text, fontWeight: FontWeight.w800)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Level & XP card
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
                    gradient: LinearGradient(
                      colors: [_violet.withValues(alpha: 0.3), _surface, _cyan.withValues(alpha: 0.18)],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Level ${info.$1} • ${info.$2}',
                            style: const TextStyle(color: _text, fontSize: 22, fontWeight: FontWeight.w800),
                          ),
                          Text(
                            '$_xp XP',
                            style: const TextStyle(color: Color(0xFFFCD34D), fontSize: 18, fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 8,
                          backgroundColor: Colors.white.withValues(alpha: 0.08),
                          valueColor: const AlwaysStoppedAnimation(Color(0xFF67E8F9)),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        info.$3 > _xp
                            ? '${info.$3 - _xp} XP needed to unlock Level ${info.$1 + 1}'
                            : 'Max level unlocked! Keep earning badges.',
                        style: const TextStyle(color: _muted, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Daily Streak Bonus Card
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: _surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _pink.withValues(alpha: 0.45)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: _pink.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.local_fire_department_rounded, color: _pink, size: 26),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$_streakDays-Day Streak Bonus',
                              style: const TextStyle(color: _text, fontSize: 15.5, fontWeight: FontWeight.w800),
                            ),
                            Text(
                              _streakBonusClaimed
                                  ? 'Bonus claimed for today — come back tomorrow!'
                                  : 'Claim your daily check-in reward (+100 XP).',
                              style: const TextStyle(color: _muted, fontSize: 12.5),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        onPressed: _streakBonusClaimed ? null : _claimDailyStreakBonus,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _pink,
                          foregroundColor: Colors.white,
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        ),
                        child: Text(
                          _streakBonusClaimed ? 'Claimed' : '+100 XP',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Achievement Badges
                const Text(
                  'Achievement Badges',
                  style: TextStyle(color: _text, fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 3,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.05,
                  children: _badges.map((b) {
                    final unlocked = b.$4;
                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: unlocked ? b.$3.withValues(alpha: 0.45) : _border),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(b.$2, color: unlocked ? b.$3 : _muted, size: 28),
                          const SizedBox(height: 8),
                          Text(
                            b.$1,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: unlocked ? _text : _muted,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),

                // Milestone Rewards
                const Text(
                  'Milestone Rewards',
                  style: TextStyle(color: _text, fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                ..._milestones.map(
                  (m) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: m.claimed ? _emerald.withValues(alpha: 0.35) : _border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: _violet.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(m.icon, color: const Color(0xFFC4B5FD)),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(m.title, style: const TextStyle(color: _text, fontWeight: FontWeight.w700, fontSize: 14.5)),
                              Text(m.description, style: const TextStyle(color: _muted, fontSize: 12.5)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton(
                          onPressed: m.claimed ? null : () => _claim(m),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: m.claimed ? _emerald.withValues(alpha: 0.2) : _violet,
                            foregroundColor: m.claimed ? const Color(0xFF6EE7B7) : Colors.white,
                            shape: const StadiumBorder(),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          ),
                          child: Text(m.claimed ? 'Claimed' : '+${m.xpReward} XP', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Unlockable Levels
                const Text(
                  'Unlockable Levels',
                  style: TextStyle(color: _text, fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                ..._levels.map((lvl) {
                  final unlocked = _xp >= lvl.$3;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: _surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: unlocked ? _cyan.withValues(alpha: 0.35) : _border),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          unlocked ? Icons.lock_open_rounded : Icons.lock_outline_rounded,
                          color: unlocked ? const Color(0xFF67E8F9) : _muted,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Level ${lvl.$1} — ${lvl.$2}',
                            style: TextStyle(color: unlocked ? _text : _muted, fontWeight: FontWeight.w700),
                          ),
                        ),
                        Text(
                          '${lvl.$3} XP',
                          style: const TextStyle(color: _muted, fontSize: 12.5, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
