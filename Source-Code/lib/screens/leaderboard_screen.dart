import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

class _LeaderboardEntry {
  _LeaderboardEntry({
    required this.name,
    required this.points,
    required this.quizAccuracy,
    required this.challengesCompleted,
    this.isCurrentUser = false,
  });

  final String name;
  int points;
  int quizAccuracy;
  int challengesCompleted;
  final bool isCurrentUser;

  double get overallScore => points + (quizAccuracy * 12) + (challengesCompleted * 150);
}

enum _SortMode { overall, points, quiz, challenges }

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({
    super.key,
    required this.currentUserName,
    required this.currentUserPoints,
    required this.currentUserChallenges,
  });

  final String currentUserName;
  final int currentUserPoints;
  final int currentUserChallenges;

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  static const _bg = Color(0xFF07080D);
  static const _surface = Color(0xFF10121C);
  static const _border = Color(0x18FFFFFF);
  static const _text = Color(0xFFF5F7FF);
  static const _muted = Color(0xFF9AA3BA);
  static const _violet = Color(0xFF7C3AED);
  static const _cyan = Color(0xFF06B6D4);
  static const _emerald = Color(0xFF10B981);

  final Random _random = Random();
  Timer? _liveTimer;
  _SortMode _sortMode = _SortMode.overall;
  late List<_LeaderboardEntry> _entries;

  @override
  void initState() {
    super.initState();
    _entries = [
      _LeaderboardEntry(name: 'Maya Patel', points: 3420, quizAccuracy: 94, challengesCompleted: 11),
      _LeaderboardEntry(name: 'Arjun Nair', points: 3180, quizAccuracy: 91, challengesCompleted: 10),
      _LeaderboardEntry(name: 'Sofia Chen', points: 2890, quizAccuracy: 88, challengesCompleted: 9),
      _LeaderboardEntry(
        name: widget.currentUserName,
        points: widget.currentUserPoints,
        quizAccuracy: 89,
        challengesCompleted: widget.currentUserChallenges,
        isCurrentUser: true,
      ),
      _LeaderboardEntry(name: 'Liam Brooks', points: 2140, quizAccuracy: 82, challengesCompleted: 7),
      _LeaderboardEntry(name: 'Priya Verma', points: 1960, quizAccuracy: 85, challengesCompleted: 6),
    ];

    // Simulated real-time updates every 4 seconds
    _liveTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted) return;
      setState(() {
        final idx = _random.nextInt(_entries.length);
        final entry = _entries[idx];
        entry.points += 15 + _random.nextInt(45);
        if (_random.nextBool() && entry.quizAccuracy < 99) {
          entry.quizAccuracy += 1;
        }
      });
    });
  }

  @override
  void dispose() {
    _liveTimer?.cancel();
    super.dispose();
  }

  List<_LeaderboardEntry> get _ranked {
    final copy = List<_LeaderboardEntry>.from(_entries);
    copy.sort((a, b) => switch (_sortMode) {
          _SortMode.overall => b.overallScore.compareTo(a.overallScore),
          _SortMode.points => b.points.compareTo(a.points),
          _SortMode.quiz => b.quizAccuracy.compareTo(a.quizAccuracy),
          _SortMode.challenges => b.challengesCompleted.compareTo(a.challengesCompleted),
        });
    return copy;
  }

  @override
  Widget build(BuildContext context) {
    final ranked = _ranked;

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: _text),
        title: const Text('Leaderboard', style: TextStyle(color: _text, fontWeight: FontWeight.w800)),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: _emerald.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: _emerald.withValues(alpha: 0.4)),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(radius: 3.5, backgroundColor: Color(0xFF34D399)),
                SizedBox(width: 6),
                Text('LIVE', style: TextStyle(color: Color(0xFF6EE7B7), fontSize: 11, fontWeight: FontWeight.w800)),
              ],
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Sort filter chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _filterChip('Overall', _SortMode.overall),
                      _filterChip('Points', _SortMode.points),
                      _filterChip('Quiz Score', _SortMode.quiz),
                      _filterChip('Challenges', _SortMode.challenges),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Top 3 podium
                Row(
                  children: [
                    if (ranked.length > 1)
                      Expanded(child: _PodiumCard(rank: 2, entry: ranked[1], color: const Color(0xFF94A3B8))),
                    const SizedBox(width: 10),
                    if (ranked.isNotEmpty)
                      Expanded(child: _PodiumCard(rank: 1, entry: ranked[0], color: const Color(0xFFF59E0B), elevated: true)),
                    const SizedBox(width: 10),
                    if (ranked.length > 2)
                      Expanded(child: _PodiumCard(rank: 3, entry: ranked[2], color: const Color(0xFFD97706))),
                  ],
                ),
                const SizedBox(height: 20),

                // Full ranking list
                ...List.generate(ranked.length, (i) {
                  final entry = ranked[i];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: entry.isCurrentUser ? _violet.withValues(alpha: 0.2) : _surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: entry.isCurrentUser ? const Color(0xFF8B5CF6) : _border,
                      ),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 30,
                          child: Text(
                            '#${i + 1}',
                            style: TextStyle(
                              color: i < 3 ? const Color(0xFFFCD34D) : _muted,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                entry.isCurrentUser ? '${entry.name} (You)' : entry.name,
                                style: const TextStyle(color: _text, fontSize: 15, fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Quiz ${entry.quizAccuracy}% • ${entry.challengesCompleted} challenges',
                                style: const TextStyle(color: _muted, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${entry.points} XP',
                          style: const TextStyle(color: Color(0xFF67E8F9), fontSize: 14.5, fontWeight: FontWeight.w800),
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

  Widget _filterChip(String label, _SortMode mode) {
    final active = _sortMode == mode;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: active,
        onSelected: (_) => setState(() => _sortMode = mode),
        selectedColor: _cyan.withValues(alpha: 0.28),
        backgroundColor: _surface,
        labelStyle: TextStyle(color: active ? Colors.white : _muted, fontWeight: FontWeight.w600),
        side: BorderSide(color: active ? _cyan : _border),
      ),
    );
  }
}

class _PodiumCard extends StatelessWidget {
  const _PodiumCard({
    required this.rank,
    required this.entry,
    required this.color,
    this.elevated = false,
  });

  final int rank;
  final _LeaderboardEntry entry;
  final Color color;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: elevated ? 22 : 16),
      decoration: BoxDecoration(
        color: const Color(0xFF10121C),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Column(
        children: [
          Icon(Icons.emoji_events_rounded, color: color, size: elevated ? 32 : 24),
          const SizedBox(height: 6),
          Text('#$rank', style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 13)),
          const SizedBox(height: 4),
          Text(
            entry.name.split(' ').first,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Color(0xFFF5F7FF), fontWeight: FontWeight.w700, fontSize: 14),
          ),
          const SizedBox(height: 2),
          Text(
            '${entry.points} XP',
            style: const TextStyle(color: Color(0xFF9AA3BA), fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
