import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import 'assistant_screen.dart';
import 'challenges_screen.dart';
import 'daily_challenge_screen.dart';
import 'leaderboard_screen.dart';
import 'library_screen.dart';
import 'multiplayer_quiz_screen.dart';
import 'playvia_landing_screen.dart';
import 'profile_screen.dart';
import 'quiz_screen.dart';
import 'recommendations_screen.dart';
import 'rewards_screen.dart';
import 'scenario_game_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.userName,
    required this.userEmail,
  });

  final String userName;
  final String userEmail;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  static const _bg = Color(0xFF07080D);
  static const _surface = Color(0xFF10121C);
  static const _border = Color(0x18FFFFFF);
  static const _text = Color(0xFFF5F7FF);
  static const _muted = Color(0xFF9AA3BA);
  static const _violet = Color(0xFF7C3AED);
  static const _cyan = Color(0xFF06B6D4);
  static const _emerald = Color(0xFF10B981);

  int _totalPoints = 2480;
  final List<_ChallengeItem> _challenges = [
    _ChallengeItem('Win 3 Pickup Matches', 'Sports • +250 XP', 250, true),
    _ChallengeItem('Host a Game Night', 'Social • +300 XP', 300, true),
    _ChallengeItem('Play 5 Days in a Row', 'Streak • +400 XP', 400, true),
    _ChallengeItem('Invite 2 Friends', 'Community • +150 XP', 150, false),
    _ChallengeItem('Complete a Weekend Cup', 'Tournament • +500 XP', 500, false),
  ];

  static const _dailyActivity = [
    ('Mon', 0.45, '45m'),
    ('Tue', 0.72, '1h 12m'),
    ('Wed', 0.35, '35m'),
    ('Thu', 0.90, '1h 30m'),
    ('Fri', 0.65, '1h 05m'),
    ('Sat', 1.00, '1h 45m'),
    ('Sun', 0.58, '58m'),
  ];

  int get _completedCount => _challenges.where((c) => c.completed).length;
  double get _progress => _challenges.isEmpty ? 0 : _completedCount / _challenges.length;

  String get _initials {
    final parts = widget.userName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'P';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Future<void> _logout() async {
    await AuthService.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const PlayviaLandingScreen()),
      (_) => false,
    );
  }

  void _toggleChallenge(_ChallengeItem item) {
    setState(() {
      item.completed = !item.completed;
      _totalPoints += item.completed ? item.points : -item.points;
    });
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 880;

    return Scaffold(
      backgroundColor: _bg,
      body: Stack(
        children: [
          Positioned(
            top: -150,
            left: -100,
            child: IgnorePointer(
              child: Container(
                width: 440,
                height: 440,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [_violet.withValues(alpha: 0.25), Colors.transparent]),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -140,
            right: -120,
            child: IgnorePointer(
              child: Container(
                width: 400,
                height: 400,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [_cyan.withValues(alpha: 0.18), Colors.transparent]),
                ),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: isWide ? 36 : 18, vertical: 20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildTopBar(),
                      const SizedBox(height: 22),
                      _buildProfileCard(isWide),
                      const SizedBox(height: 20),
                      _buildStatsRow(isWide),
                      const SizedBox(height: 20),
                      isWide
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(flex: 6, child: _buildChallengesCard()),
                                const SizedBox(width: 20),
                                Expanded(flex: 5, child: _buildDailyActivityCard()),
                              ],
                            )
                          : Column(
                              children: [
                                _buildDailyActivityCard(),
                                const SizedBox(height: 20),
                                _buildChallengesCard(),
                              ],
                            ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            gradient: const LinearGradient(colors: [_violet, _cyan]),
          ),
          child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 22),
        ),
        const SizedBox(width: 10),
        const Text(
          'playvia',
          style: TextStyle(color: _text, fontSize: 19, fontWeight: FontWeight.w800),
        ),
        const Spacer(),
        OutlinedButton.icon(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => RecommendationsScreen(userName: widget.userName),
              ),
            );
          },
          icon: const Icon(Icons.lightbulb_outline_rounded, size: 17),
          label: const Text('For You'),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF67E8F9),
            side: const BorderSide(color: _border),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            shape: const StadiumBorder(),
          ),
        ),
        const SizedBox(width: 8),
        OutlinedButton.icon(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => MultiplayerQuizScreen(userName: widget.userName),
              ),
            );
          },
          icon: const Icon(Icons.sports_kabaddi_rounded, size: 17),
          label: const Text('Battle'),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFFF9A8D4),
            side: const BorderSide(color: _border),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            shape: const StadiumBorder(),
          ),
        ),
        const SizedBox(width: 8),
        OutlinedButton.icon(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => RewardsScreen(initialPoints: _totalPoints),
              ),
            );
          },
          icon: const Icon(Icons.emoji_events_outlined, size: 17),
          label: const Text('Rewards'),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF6EE7B7),
            side: const BorderSide(color: _border),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            shape: const StadiumBorder(),
          ),
        ),
        const SizedBox(width: 8),
        OutlinedButton.icon(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => LeaderboardScreen(
                  currentUserName: widget.userName,
                  currentUserPoints: _totalPoints,
                  currentUserChallenges: _completedCount,
                ),
              ),
            );
          },
          icon: const Icon(Icons.leaderboard_outlined, size: 17),
          label: const Text('Ranks'),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFFFCD34D),
            side: const BorderSide(color: _border),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            shape: const StadiumBorder(),
          ),
        ),
        const SizedBox(width: 8),
        OutlinedButton.icon(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => AssistantScreen(userName: widget.userName),
              ),
            );
          },
          icon: const Icon(Icons.auto_awesome_rounded, size: 17),
          label: const Text('AI Tutor'),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF67E8F9),
            side: const BorderSide(color: _border),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            shape: const StadiumBorder(),
          ),
        ),
        const SizedBox(width: 8),
        OutlinedButton.icon(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const LibraryScreen()),
            );
          },
          icon: const Icon(Icons.menu_book_outlined, size: 17),
          label: const Text('Library'),
          style: OutlinedButton.styleFrom(
            foregroundColor: _text,
            side: const BorderSide(color: _border),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            shape: const StadiumBorder(),
          ),
        ),
        const SizedBox(width: 8),
        OutlinedButton.icon(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const ScenarioGameScreen()),
            );
          },
          icon: const Icon(Icons.public_rounded, size: 17),
          label: const Text('Scenarios'),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFFC4B5FD),
            side: const BorderSide(color: _border),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            shape: const StadiumBorder(),
          ),
        ),
        const SizedBox(width: 8),
        OutlinedButton.icon(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const DailyChallengeScreen()),
            );
          },
          icon: const Icon(Icons.bolt_rounded, size: 17),
          label: const Text('Daily'),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFFFCD34D),
            side: const BorderSide(color: _border),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            shape: const StadiumBorder(),
          ),
        ),
        const SizedBox(width: 8),
        OutlinedButton.icon(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const ChallengesScreen()),
            );
          },
          icon: const Icon(Icons.flag_outlined, size: 17),
          label: const Text('Challenges'),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF6EE7B7),
            side: const BorderSide(color: _border),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            shape: const StadiumBorder(),
          ),
        ),
        const SizedBox(width: 8),
        OutlinedButton.icon(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const QuizScreen()),
            );
          },
          icon: const Icon(Icons.quiz_outlined, size: 17),
          label: const Text('Quiz'),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF67E8F9),
            side: const BorderSide(color: _border),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            shape: const StadiumBorder(),
          ),
        ),
        const SizedBox(width: 8),
        OutlinedButton.icon(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ProfileScreen(
                  initialName: widget.userName,
                  userEmail: widget.userEmail,
                  totalPoints: _totalPoints,
                  completedChallenges: _completedCount,
                ),
              ),
            );
          },
          icon: const Icon(Icons.person_outline_rounded, size: 17),
          label: const Text('Profile'),
          style: OutlinedButton.styleFrom(
            foregroundColor: _text,
            side: const BorderSide(color: _border),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            shape: const StadiumBorder(),
          ),
        ),
        const SizedBox(width: 8),
        OutlinedButton.icon(
          onPressed: _logout,
          icon: const Icon(Icons.logout_rounded, size: 17),
          label: const Text('Sign Out'),
          style: OutlinedButton.styleFrom(
            foregroundColor: _muted,
            side: const BorderSide(color: _border),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            shape: const StadiumBorder(),
          ),
        ),
      ],
    );
  }

  Widget _buildProfileCard(bool isWide) {
    final level = (_totalPoints ~/ 500) + 1;
    final levelProgress = (_totalPoints % 500) / 500;

    return Container(
      padding: EdgeInsets.all(isWide ? 28 : 22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_violet.withValues(alpha: 0.28), _surface, _cyan.withValues(alpha: 0.14)],
        ),
      ),
      child: Row(
        children: [
          Container(
            width: isWide ? 68 : 56,
            height: isWide ? 68 : 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(colors: [_violet, _cyan]),
              boxShadow: [
                BoxShadow(
                  color: _violet.withValues(alpha: 0.45),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Center(
              child: Text(
                _initials,
                style: TextStyle(color: Colors.white, fontSize: isWide ? 24 : 20, fontWeight: FontWeight.w800),
              ),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  runSpacing: 6,
                  children: [
                    Text(
                      widget.userName,
                      style: TextStyle(color: _text, fontSize: isWide ? 24 : 20, fontWeight: FontWeight.w800),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: _emerald.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: _emerald.withValues(alpha: 0.4)),
                      ),
                      child: Text(
                        'Level $level',
                        style: const TextStyle(color: Color(0xFF6EE7B7), fontSize: 11.5, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(widget.userEmail, style: const TextStyle(color: _muted, fontSize: 13.5)),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: levelProgress,
                    minHeight: 7,
                    backgroundColor: Colors.white.withValues(alpha: 0.08),
                    valueColor: const AlwaysStoppedAnimation(Color(0xFF67E8F9)),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${_totalPoints % 500} / 500 XP to Level ${level + 1}',
                  style: const TextStyle(color: _muted, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(bool isWide) {
    final cards = [
      _StatTile(
        icon: Icons.bolt_rounded,
        color: const Color(0xFFF59E0B),
        value: '$_totalPoints',
        label: 'Total Points (XP)',
      ),
      _StatTile(
        icon: Icons.emoji_events_rounded,
        color: _emerald,
        value: '$_completedCount / ${_challenges.length}',
        label: 'Completed Challenges',
      ),
      _StatTile(
        icon: Icons.trending_up_rounded,
        color: _cyan,
        value: '${(_progress * 100).round()}%',
        label: 'Overall Progress',
      ),
      const _StatTile(
        icon: Icons.local_fire_department_rounded,
        color: Color(0xFFEC4899),
        value: '14 days',
        label: 'Active Streak',
      ),
    ];

    if (isWide) {
      return Row(
        children: cards
            .map((c) => Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 6), child: c)))
            .toList(),
      );
    }

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: cards,
    );
  }

  Widget _buildChallengesCard() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Challenges',
                style: TextStyle(color: _text, fontSize: 18, fontWeight: FontWeight.w800),
              ),
              Text(
                '$_completedCount of ${_challenges.length} done',
                style: const TextStyle(color: Color(0xFF67E8F9), fontSize: 12.5, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: _progress,
              minHeight: 7,
              backgroundColor: Colors.white.withValues(alpha: 0.08),
              valueColor: const AlwaysStoppedAnimation(_emerald),
            ),
          ),
          const SizedBox(height: 16),
          ..._challenges.map(
            (item) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: item.completed ? 0.045 : 0.025),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: item.completed ? _emerald.withValues(alpha: 0.35) : _border,
                ),
              ),
              child: ListTile(
                onTap: () => _toggleChallenge(item),
                leading: Icon(
                  item.completed ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                  color: item.completed ? const Color(0xFF34D399) : _muted,
                ),
                title: Text(
                  item.title,
                  style: TextStyle(
                    color: _text,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    decoration: item.completed ? TextDecoration.lineThrough : null,
                  ),
                ),
                subtitle: Text(item.subtitle, style: const TextStyle(color: _muted, fontSize: 12)),
                trailing: Text(
                  '+${item.points}',
                  style: TextStyle(
                    color: item.completed ? const Color(0xFF34D399) : const Color(0xFFC4B5FD),
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyActivityCard() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Daily Activity',
                style: TextStyle(color: _text, fontSize: 18, fontWeight: FontWeight.w800),
              ),
              Text(
                'This Week',
                style: TextStyle(color: _muted, fontSize: 12.5, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            '7h 50m played • +640 XP earned',
            style: TextStyle(color: Color(0xFF67E8F9), fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 22),
          SizedBox(
            height: 150,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: _dailyActivity.map((day) {
                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(day.$3, style: const TextStyle(color: _muted, fontSize: 10)),
                      const SizedBox(height: 6),
                      Container(
                        width: 24,
                        height: 98 * day.$2,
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
                      Text(
                        day.$1,
                        style: const TextStyle(color: _text, fontSize: 11.5, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChallengeItem {
  _ChallengeItem(this.title, this.subtitle, this.points, this.completed);

  final String title;
  final String subtitle;
  final int points;
  bool completed;
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF10121C),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x18FFFFFF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(color: Color(0xFFF5F7FF), fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(color: Color(0xFF9AA3BA), fontSize: 12)),
        ],
      ),
    );
  }
}
