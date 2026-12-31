import 'package:material_ui/material_ui.dart';

import 'challenges_screen.dart';
import 'library_screen.dart';
import 'quiz_screen.dart';

class _TopicPerformance {
  const _TopicPerformance({
    required this.topic,
    required this.mastery,
    required this.suggestedTitle,
    required this.suggestedType,
    required this.reason,
    required this.xpReward,
    required this.color,
  });

  final String topic;
  final int mastery;
  final String suggestedTitle;
  final String suggestedType; // 'Lesson', 'Challenge', 'Quiz'
  final String reason;
  final int xpReward;
  final Color color;
}

class RecommendationsScreen extends StatelessWidget {
  const RecommendationsScreen({super.key, required this.userName});

  final String userName;

  static const _bg = Color(0xFF07080D);
  static const _surface = Color(0xFF10121C);
  static const _border = Color(0x18FFFFFF);
  static const _text = Color(0xFFF5F7FF);
  static const _muted = Color(0xFF9AA3BA);
  static const _violet = Color(0xFF7C3AED);
  static const _cyan = Color(0xFF06B6D4);
  static const _emerald = Color(0xFF10B981);

  static const _performanceData = <_TopicPerformance>[
    _TopicPerformance(
      topic: 'Awareness',
      mastery: 54,
      suggestedTitle: 'Spotting Civic Misinformation',
      suggestedType: 'Lesson',
      reason: 'Recommended first — your lowest mastery area (54%).',
      xpReward: 160,
      color: Color(0xFFEC4899),
    ),
    _TopicPerformance(
      topic: 'Services',
      mastery: 66,
      suggestedTitle: 'Navigate Public e-Services',
      suggestedType: 'Challenge',
      reason: 'Hands-on practice to raise your Services score above 80%.',
      xpReward: 180,
      color: _emerald,
    ),
    _TopicPerformance(
      topic: 'Rights',
      mastery: 74,
      suggestedTitle: 'Fundamental Rights Quiz (Medium)',
      suggestedType: 'Quiz',
      reason: 'Reinforce constitutional remedies with timed questions.',
      xpReward: 200,
      color: _cyan,
    ),
    _TopicPerformance(
      topic: 'Democracy',
      mastery: 88,
      suggestedTitle: 'Attend or Watch a Town Hall',
      suggestedType: 'Challenge',
      reason: 'Keep your strongest topic sharp with real-world participation.',
      xpReward: 250,
      color: _violet,
    ),
  ];

  void _openSuggestion(BuildContext context, String type) {
    final Widget destination = switch (type) {
      'Lesson' => const LibraryScreen(),
      'Challenge' => const ChallengesScreen(),
      _ => const QuizScreen(),
    };
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => destination));
  }

  @override
  Widget build(BuildContext context) {
    final sorted = List<_TopicPerformance>.from(_performanceData)
      ..sort((a, b) => a.mastery.compareTo(b.mastery));
    final firstName = userName.split(' ').first;

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: _text),
        title: const Text('Smart Recommendations', style: TextStyle(color: _text, fontWeight: FontWeight.w800)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
                    gradient: LinearGradient(
                      colors: [_violet.withValues(alpha: 0.28), _surface, _cyan.withValues(alpha: 0.16)],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'PERSONALIZED FOR YOU',
                        style: TextStyle(color: Color(0xFF67E8F9), fontSize: 11.5, fontWeight: FontWeight.w700, letterSpacing: 1.4),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Next best steps, $firstName',
                        style: const TextStyle(color: _text, fontSize: 23, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Suggestions are ranked automatically from your weakest mastery areas upward to help you improve fastest.',
                        style: TextStyle(color: _muted, fontSize: 13.5, height: 1.5),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                ...sorted.map(
                  (item) => Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: _surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: item.color.withValues(alpha: 0.35)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(
                                color: item.color.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${item.topic.toUpperCase()} • ${item.suggestedType.toUpperCase()}',
                                style: TextStyle(color: item.color, fontSize: 10.5, fontWeight: FontWeight.w700, letterSpacing: 1),
                              ),
                            ),
                            Text(
                              'Mastery: ${item.mastery}%',
                              style: const TextStyle(color: _muted, fontSize: 12.5, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          item.suggestedTitle,
                          style: const TextStyle(color: _text, fontSize: 17, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(item.reason, style: const TextStyle(color: _muted, fontSize: 13)),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: item.mastery / 100,
                            minHeight: 6,
                            backgroundColor: Colors.white.withValues(alpha: 0.08),
                            valueColor: AlwaysStoppedAnimation(item.color),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '+${item.xpReward} XP reward',
                              style: const TextStyle(color: Color(0xFFFCD34D), fontSize: 13, fontWeight: FontWeight.w700),
                            ),
                            ElevatedButton(
                              onPressed: () => _openSuggestion(context, item.suggestedType),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _violet,
                                foregroundColor: Colors.white,
                                shape: const StadiumBorder(),
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              ),
                              child: Text('Start ${item.suggestedType}', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
