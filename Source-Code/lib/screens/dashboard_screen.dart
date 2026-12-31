import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import '../services/locale_controller.dart';
import '../services/theme_controller.dart';
import 'admin_dashboard_screen.dart';
import 'analytics_screen.dart';
import 'assistant_screen.dart';
import 'challenges_screen.dart';
import 'community_screen.dart';
import 'daily_challenge_screen.dart';
import 'leaderboard_screen.dart';
import 'library_screen.dart';
import 'multiplayer_quiz_screen.dart';
import 'notifications_screen.dart';
import 'offline_screen.dart';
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
  int _selectedDayIndex = 5; // Saturday highlighted by default

  final List<_GoalItem> _dailyGoals = [
    _GoalItem('Complete 1 Civic Quiz', '+80 XP', 80, true),
    _GoalItem('Read 1 Library Lesson', '+60 XP', 60, false),
    _GoalItem('Finish Today’s Daily Challenge', '+100 XP', 100, false),
  ];

  final List<_ChallengeItem> _challenges = [
    _ChallengeItem('Win 3 Pickup Matches', 'Sports • +250 XP', 250, true),
    _ChallengeItem('Host a Game Night', 'Social • +300 XP', 300, true),
    _ChallengeItem('Play 5 Days in a Row', 'Streak • +400 XP', 400, true),
    _ChallengeItem('Invite 2 Friends', 'Community • +150 XP', 150, false),
    _ChallengeItem('Complete a Weekend Cup', 'Tournament • +500 XP', 500, false),
  ];

  static const _dailyActivity = [
    (day: 'Mon', ratio: 0.45, time: '45m', xp: 180, accuracy: 82),
    (day: 'Tue', ratio: 0.72, time: '1h 12m', xp: 260, accuracy: 86),
    (day: 'Wed', ratio: 0.35, time: '35m', xp: 140, accuracy: 79),
    (day: 'Thu', ratio: 0.90, time: '1h 30m', xp: 310, accuracy: 91),
    (day: 'Fri', ratio: 0.65, time: '1h 05m', xp: 220, accuracy: 85),
    (day: 'Sat', ratio: 1.00, time: '1h 45m', xp: 340, accuracy: 94),
    (day: 'Sun', ratio: 0.58, time: '58m', xp: 190, accuracy: 88),
  ];

  late final List<({String title, String subtitle, String xp, IconData icon, Color color})> _activityHistory = [
    (title: 'Civic Quiz (Medium)', subtitle: 'Today • 90% accuracy', xp: '+240 XP', icon: Icons.quiz_rounded, color: _cyan),
    (title: 'How Elections Work', subtitle: 'Yesterday • Lesson completed', xp: '+120 XP', icon: Icons.menu_book_rounded, color: _violet),
    (title: 'Park Budget Vote Scenario', subtitle: '2 days ago • +20% Trust', xp: '+190 XP', icon: Icons.public_rounded, color: _emerald),
    (title: 'Daily Challenge Streak', subtitle: '3 days ago • Speed bonus', xp: '+185 XP', icon: Icons.bolt_rounded, color: const Color(0xFFF59E0B)),
  ];

  int get _completedCount => _challenges.where((c) => c.completed).length;
  double get _progress => _challenges.isEmpty ? 0 : _completedCount / _challenges.length;

  int get _goalsDone => _dailyGoals.where((g) => g.done).length;
  double get _goalsProgress => _dailyGoals.isEmpty ? 0 : _goalsDone / _dailyGoals.length;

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

  void _toggleGoal(_GoalItem item) {
    setState(() {
      item.done = !item.done;
      _totalPoints += item.done ? item.xp : -item.xp;
    });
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
                                Expanded(flex: 6, child: _buildInteractiveChartCard()),
                                const SizedBox(width: 20),
                                Expanded(flex: 5, child: _buildDailyGoalsCard()),
                              ],
                            )
                          : Column(
                              children: [
                                _buildInteractiveChartCard(),
                                const SizedBox(height: 20),
                                _buildDailyGoalsCard(),
                              ],
                            ),
                      const SizedBox(height: 20),
                      isWide
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(flex: 6, child: _buildChallengesCard()),
                                const SizedBox(width: 20),
                                Expanded(flex: 5, child: _buildActivityHistoryCard()),
                              ],
                            )
                          : Column(
                              children: [
                                _buildChallengesCard(),
                                const SizedBox(height: 20),
                                _buildActivityHistoryCard(),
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
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(offset: Offset(0, 10 * (1 - value)), child: child),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(11),
                  gradient: const LinearGradient(colors: [_violet, _cyan]),
                  boxShadow: [
                    BoxShadow(
                      color: _violet.withValues(alpha: 0.45),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 10),
              const Text(
                'playvia',
                style: TextStyle(color: _text, fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: -0.5),
              ),
              const Spacer(),
              ListenableBuilder(
                listenable: LocaleController.instance,
                builder: (_, __) => OutlinedButton.icon(
                  onPressed: () => LocaleController.instance.toggleLanguage(),
                  icon: const Icon(Icons.translate_rounded, size: 16),
                  label: Text(LocaleController.instance.label),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFC4B5FD),
                    side: const BorderSide(color: _border),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    shape: const StadiumBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ListenableBuilder(
                listenable: ThemeController.instance,
                builder: (_, __) => OutlinedButton.icon(
                  onPressed: () => ThemeController.instance.cycleMode(),
                  icon: Icon(ThemeController.instance.icon, size: 16),
                  label: Text(ThemeController.instance.label),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF67E8F9),
                    side: const BorderSide(color: _border),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    shape: const StadiumBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: _logout,
                icon: const Icon(Icons.logout_rounded, size: 17),
                label: Text(LocaleController.instance.tr('sign_out')),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _muted,
                  side: const BorderSide(color: _border),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  shape: const StadiumBorder(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _navPill(
                  LocaleController.instance.tr('analytics'),
                  Icons.bar_chart_rounded,
                  const Color(0xFF6EE7B7),
                  () => AnalyticsScreen(
                        totalPoints: _totalPoints,
                        completedChallenges: _completedCount,
                      )),
              _navPill('Community', Icons.forum_outlined, const Color(0xFFF9A8D4),
                  () => CommunityScreen(userName: widget.userName)),
              _navPill('Admin', Icons.admin_panel_settings_outlined, const Color(0xFFFCD34D), () => const AdminDashboardScreen()),
              _navPill('Offline', Icons.offline_pin_outlined, const Color(0xFF6EE7B7), () => const OfflineScreen()),
              _navPill(LocaleController.instance.tr('alerts'), Icons.notifications_outlined, const Color(0xFFFCA5A5), () => const NotificationsScreen()),
              _navPill(LocaleController.instance.tr('for_you'), Icons.lightbulb_outline_rounded, const Color(0xFF67E8F9),
                  () => RecommendationsScreen(userName: widget.userName)),
              _navPill(LocaleController.instance.tr('battle'), Icons.sports_kabaddi_rounded, const Color(0xFFF9A8D4),
                  () => MultiplayerQuizScreen(userName: widget.userName)),
              _navPill(LocaleController.instance.tr('rewards'), Icons.emoji_events_outlined, const Color(0xFF6EE7B7),
                  () => RewardsScreen(initialPoints: _totalPoints)),
              _navPill(
                  LocaleController.instance.tr('ranks'),
                  Icons.leaderboard_outlined,
                  const Color(0xFFFCD34D),
                  () => LeaderboardScreen(
                        currentUserName: widget.userName,
                        currentUserPoints: _totalPoints,
                        currentUserChallenges: _completedCount,
                      )),
              _navPill(LocaleController.instance.tr('ai_tutor'), Icons.auto_awesome_rounded, const Color(0xFF67E8F9),
                  () => AssistantScreen(userName: widget.userName)),
              _navPill(LocaleController.instance.tr('library'), Icons.menu_book_outlined, _text, () => const LibraryScreen()),
              _navPill(LocaleController.instance.tr('scenarios'), Icons.public_rounded, const Color(0xFFC4B5FD), () => const ScenarioGameScreen()),
              _navPill(LocaleController.instance.tr('daily'), Icons.bolt_rounded, const Color(0xFFFCD34D), () => const DailyChallengeScreen()),
              _navPill(LocaleController.instance.tr('challenges'), Icons.flag_outlined, const Color(0xFF6EE7B7), () => const ChallengesScreen()),
              _navPill(LocaleController.instance.tr('quiz'), Icons.quiz_outlined, const Color(0xFF67E8F9), () => const QuizScreen()),
              _navPill(
                  LocaleController.instance.tr('profile'),
                  Icons.person_outline_rounded,
                  _text,
                  () => ProfileScreen(
                        initialName: widget.userName,
                        userEmail: widget.userEmail,
                        totalPoints: _totalPoints,
                        completedChallenges: _completedCount,
                      )),
            ],
          ),
        ],
      ),
    );
  }

  Widget _navPill(String label, IconData icon, Color color, Widget Function() builder) {
    return OutlinedButton.icon(
      onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => builder())),
      icon: Icon(icon, size: 16, color: color),
      label: Text(label, style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w600)),
      style: OutlinedButton.styleFrom(
        backgroundColor: _surface.withValues(alpha: 0.75),
        side: const BorderSide(color: _border),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
        shape: const StadiumBorder(),
      ),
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
        label: LocaleController.instance.tr('total_points'),
      ),
      _StatTile(
        icon: Icons.emoji_events_rounded,
        color: _emerald,
        value: '$_completedCount / ${_challenges.length}',
        label: LocaleController.instance.tr('completed_challenges'),
      ),
      _StatTile(
        icon: Icons.trending_up_rounded,
        color: _cyan,
        value: '${(_progress * 100).round()}%',
        label: LocaleController.instance.tr('overall_progress'),
      ),
      _StatTile(
        icon: Icons.local_fire_department_rounded,
        color: const Color(0xFFEC4899),
        value: '14 days',
        label: LocaleController.instance.tr('active_streak'),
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

  Widget _buildInteractiveChartCard() {
    final selected = _dailyActivity[_selectedDayIndex];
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
                'Interactive Performance',
                style: TextStyle(color: _text, fontSize: 18, fontWeight: FontWeight.w800),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _cyan.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${selected.day}: +${selected.xp} XP',
                  style: const TextStyle(color: Color(0xFF67E8F9), fontSize: 11.5, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Tap a day • ${selected.time} played • ${selected.accuracy}% accuracy',
            style: const TextStyle(color: _muted, fontSize: 12.5),
          ),
          const SizedBox(height: 22),
          SizedBox(
            height: 154,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(_dailyActivity.length, (i) {
                final day = _dailyActivity[i];
                final isSelected = i == _selectedDayIndex;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedDayIndex = i),
                    behavior: HitTestBehavior.opaque,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          '${day.xp}',
                          style: TextStyle(
                            color: isSelected ? const Color(0xFF67E8F9) : _muted,
                            fontSize: 10.5,
                            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 6),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          width: isSelected ? 30 : 22,
                          height: 98 * day.ratio,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: isSelected
                                  ? [const Color(0xFF8B5CF6), const Color(0xFF67E8F9)]
                                  : [_violet.withValues(alpha: 0.45), _cyan.withValues(alpha: 0.45)],
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: _cyan.withValues(alpha: 0.35),
                                      blurRadius: 14,
                                      offset: const Offset(0, 4),
                                    ),
                                  ]
                                : null,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          day.day,
                          style: TextStyle(
                            color: isSelected ? _text : _muted,
                            fontSize: 11.5,
                            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyGoalsCard() {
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
                'Daily Goals',
                style: TextStyle(color: _text, fontSize: 18, fontWeight: FontWeight.w800),
              ),
              Text(
                '$_goalsDone / ${_dailyGoals.length} done',
                style: const TextStyle(color: Color(0xFF6EE7B7), fontSize: 12.5, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: _goalsProgress,
              minHeight: 7,
              backgroundColor: Colors.white.withValues(alpha: 0.08),
              valueColor: const AlwaysStoppedAnimation(_cyan),
            ),
          ),
          const SizedBox(height: 14),
          ..._dailyGoals.map(
            (g) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: g.done ? 0.045 : 0.02),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: g.done ? _cyan.withValues(alpha: 0.4) : _border),
              ),
              child: ListTile(
                dense: true,
                onTap: () => _toggleGoal(g),
                leading: Icon(
                  g.done ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                  color: g.done ? const Color(0xFF67E8F9) : _muted,
                  size: 21,
                ),
                title: Text(
                  g.title,
                  style: TextStyle(
                    color: _text,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    decoration: g.done ? TextDecoration.lineThrough : null,
                  ),
                ),
                trailing: Text(
                  g.rewardLabel,
                  style: TextStyle(
                    color: g.done ? const Color(0xFF67E8F9) : const Color(0xFFFCD34D),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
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

  Widget _buildActivityHistoryCard() {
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
          const Text(
            'Activity History',
            style: TextStyle(color: _text, fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 14),
          ..._activityHistory.map(
            (h) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.025),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: h.color.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(h.icon, color: h.color, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(h.title, style: const TextStyle(color: _text, fontSize: 13.5, fontWeight: FontWeight.w700)),
                        Text(h.subtitle, style: const TextStyle(color: _muted, fontSize: 12)),
                      ],
                    ),
                  ),
                  Text(h.xp, style: const TextStyle(color: Color(0xFF6EE7B7), fontSize: 12.5, fontWeight: FontWeight.w800)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GoalItem {
  _GoalItem(this.title, this.rewardLabel, this.xp, this.done);

  final String title;
  final String rewardLabel;
  final int xp;
  bool done;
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
