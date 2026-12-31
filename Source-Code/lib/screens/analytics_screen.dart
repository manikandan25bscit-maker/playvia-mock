import 'package:material_ui/material_ui.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({
    super.key,
    required this.totalPoints,
    required this.completedChallenges,
  });

  final int totalPoints;
  final int completedChallenges;

  static const _bg = Color(0xFF07080D);
  static const _surface = Color(0xFF10121C);
  static const _border = Color(0x18FFFFFF);
  static const _text = Color(0xFFF5F7FF);
  static const _muted = Color(0xFF9AA3BA);
  static const _violet = Color(0xFF7C3AED);
  static const _cyan = Color(0xFF06B6D4);
  static const _emerald = Color(0xFF10B981);

  static const _weeklyXp = [
    ('Mon', 180, 0.52),
    ('Tue', 260, 0.76),
    ('Wed', 140, 0.41),
    ('Thu', 310, 0.90),
    ('Fri', 220, 0.64),
    ('Sat', 340, 1.00),
    ('Sun', 190, 0.56),
  ];

  static const _history = [
    ('Civic Knowledge Quiz (Medium)', 'Today • 90% accuracy', '+240 XP', Icons.quiz_rounded, _cyan),
    ('How Elections Work', 'Yesterday • Lesson completed', '+120 XP', Icons.menu_book_rounded, _violet),
    ('Community Park Budget Vote', '2 days ago • +20% Trust', '+190 XP', Icons.public_rounded, _emerald),
    ('Daily Challenge Streak', '3 days ago • Speed bonus', '+185 XP', Icons.bolt_rounded, Color(0xFFF59E0B)),
  ];

  @override
  Widget build(BuildContext context) {
    const accuracy = 0.87;
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: _text),
        title: const Text('Progress Analytics', style: TextStyle(color: _text, fontWeight: FontWeight.w800)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Weekly Report Banner
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
                    gradient: LinearGradient(
                      colors: [_violet.withValues(alpha: 0.28), _surface, _cyan.withValues(alpha: 0.18)],
                    ),
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 78,
                        height: 78,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            CircularProgressIndicator(
                              value: accuracy,
                              strokeWidth: 8,
                              backgroundColor: Colors.white.withValues(alpha: 0.08),
                              valueColor: const AlwaysStoppedAnimation(_emerald),
                            ),
                            const Center(
                              child: Text(
                                '87%',
                                style: TextStyle(color: _text, fontSize: 18, fontWeight: FontWeight.w800),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'WEEKLY REPORT',
                              style: TextStyle(color: Color(0xFF67E8F9), fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.4),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Up 18% from last week!',
                              style: TextStyle(color: _text, fontSize: 20, fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$totalPoints total XP • $completedChallenges challenges done • 87% quiz accuracy',
                              style: const TextStyle(color: _muted, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Performance Chart
                Container(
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
                          Text('XP Performance', style: TextStyle(color: _text, fontSize: 18, fontWeight: FontWeight.w800)),
                          Text('1,640 XP this week', style: TextStyle(color: Color(0xFF67E8F9), fontSize: 12.5, fontWeight: FontWeight.w700)),
                        ],
                      ),
                      const SizedBox(height: 22),
                      SizedBox(
                        height: 150,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: _weeklyXp.map((day) {
                            return Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Text('${day.$2}', style: const TextStyle(color: _muted, fontSize: 10.5)),
                                  const SizedBox(height: 6),
                                  Container(
                                    width: 26,
                                    height: 96 * day.$3,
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
                                  Text(day.$1, style: const TextStyle(color: _text, fontSize: 11.5, fontWeight: FontWeight.w600)),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Learning History
                const Text('Learning History', style: TextStyle(color: _text, fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                ..._history.map(
                  (h) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: _border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: h.$5.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(h.$4, color: h.$5, size: 22),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(h.$1, style: const TextStyle(color: _text, fontWeight: FontWeight.w700, fontSize: 14.5)),
                              Text(h.$2, style: const TextStyle(color: _muted, fontSize: 12.5)),
                            ],
                          ),
                        ),
                        Text(h.$3, style: const TextStyle(color: Color(0xFF6EE7B7), fontWeight: FontWeight.w800, fontSize: 13.5)),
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
