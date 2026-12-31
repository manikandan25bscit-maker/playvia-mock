import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _DailyQuestion {
  const _DailyQuestion({
    required this.topic,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.fact,
  });

  final String topic;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String fact;
}

class DailyChallengeScreen extends StatefulWidget {
  const DailyChallengeScreen({super.key});

  @override
  State<DailyChallengeScreen> createState() => _DailyChallengeScreenState();
}

class _DailyChallengeScreenState extends State<DailyChallengeScreen> {
  static const _bg = Color(0xFF07080D);
  static const _surface = Color(0xFF10121C);
  static const _border = Color(0x18FFFFFF);
  static const _text = Color(0xFFF5F7FF);
  static const _muted = Color(0xFF9AA3BA);
  static const _violet = Color(0xFF7C3AED);
  static const _cyan = Color(0xFF06B6D4);
  static const _emerald = Color(0xFF10B981);
  static const _danger = Color(0xFFEF4444);
  static const _streakKey = 'playvia_daily_streak_v1';
  static const _secondsTotal = 30;

  static const _pool = <_DailyQuestion>[
    _DailyQuestion(
      topic: 'Democracy',
      prompt: 'What is the main safeguard against a single branch of government holding unchecked power?',
      options: ['Term limits only', 'Checks and balances', 'Higher taxes', 'Secret budgets'],
      correctIndex: 1,
      fact: 'Checks and balances let each branch review and limit the actions of the others.',
    ),
    _DailyQuestion(
      topic: 'Fundamental Rights',
      prompt: 'Which right allows citizens to peacefully express opinions and criticize public policy?',
      options: ['Freedom of expression', 'Right to property only', 'Duty to vote', 'Trade tariff'],
      correctIndex: 0,
      fact: 'Freedom of expression supports open debate, journalism, and accountability.',
    ),
    _DailyQuestion(
      topic: 'Government Services',
      prompt: 'Why do many cities offer online civic portals for permits and certificates?',
      options: ['To hide records', 'To make public services faster and more transparent', 'To remove citizen access', 'To delay applications'],
      correctIndex: 1,
      fact: 'Digital public services reduce wait times and improve tracking for residents.',
    ),
    _DailyQuestion(
      topic: 'Responsibilities',
      prompt: 'Which action best reflects a citizen’s everyday environmental responsibility?',
      options: ['Littering in parks', 'Sorting recyclables and conserving water', 'Wasting street lighting', 'Ignoring local rules'],
      correctIndex: 1,
      fact: 'Small daily habits reduce waste and preserve shared public resources.',
    ),
    _DailyQuestion(
      topic: 'Public Awareness',
      prompt: 'What should you do before sharing a viral civic alert on social media?',
      options: ['Forward it immediately', 'Verify it against an official source', 'Change the headline', 'Ignore the date'],
      correctIndex: 1,
      fact: 'Fact-checking prevents panic and stops misinformation in your community.',
    ),
  ];

  final Random _random = Random();
  late _DailyQuestion _question;
  Timer? _timer;
  int _secondsLeft = _secondsTotal;
  int? _selectedOption;
  bool _timedOut = false;
  int _streak = 14;
  int _rewardXp = 0;

  @override
  void initState() {
    super.initState();
    _loadStreak();
    _pickRandomQuestion();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadStreak() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getInt(_streakKey);
    if (saved != null && mounted) {
      setState(() => _streak = saved);
    }
  }

  Future<void> _incrementStreak() async {
    final next = _streak + 1;
    setState(() => _streak = next);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_streakKey, next);
  }

  void _pickRandomQuestion() {
    _timer?.cancel();
    setState(() {
      _question = _pool[_random.nextInt(_pool.length)];
      _secondsLeft = _secondsTotal;
      _selectedOption = null;
      _timedOut = false;
      _rewardXp = 0;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsLeft <= 1) {
        timer.cancel();
        setState(() {
          _secondsLeft = 0;
          _timedOut = true;
        });
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  void _answer(int index) {
    if (_selectedOption != null || _timedOut) return;
    _timer?.cancel();
    final correct = index == _question.correctIndex;
    setState(() {
      _selectedOption = index;
      _rewardXp = correct ? 100 + (_secondsLeft * 5) : 0;
    });
    if (correct) {
      _incrementStreak();
    }
  }

  @override
  Widget build(BuildContext context) {
    final answered = _selectedOption != null || _timedOut;
    final isCorrect = _selectedOption == _question.correctIndex;
    final timerRatio = _secondsLeft / _secondsTotal;
    final timerColor = _secondsLeft <= 8 ? _danger : (_secondsLeft <= 16 ? const Color(0xFFF59E0B) : _cyan);

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: _text),
        title: const Text('Daily Challenge', style: TextStyle(color: _text, fontWeight: FontWeight.w800)),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Streak & Timer Header
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: _surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0x44EC4899)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.local_fire_department_rounded, color: Color(0xFFEC4899), size: 28),
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '$_streak days',
                                  style: const TextStyle(color: _text, fontSize: 18, fontWeight: FontWeight.w800),
                                ),
                                const Text('Daily Streak', style: TextStyle(color: _muted, fontSize: 12)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: _surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: timerColor.withValues(alpha: 0.45)),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.timer_outlined, color: timerColor, size: 28),
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${_secondsLeft}s',
                                  style: TextStyle(color: timerColor, fontSize: 18, fontWeight: FontWeight.w800),
                                ),
                                const Text('Time Left', style: TextStyle(color: _muted, fontSize: 12)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: timerRatio,
                    minHeight: 7,
                    backgroundColor: Colors.white.withValues(alpha: 0.08),
                    valueColor: AlwaysStoppedAnimation(timerColor),
                  ),
                ),
                const SizedBox(height: 22),

                // Question Card
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: _surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: _border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: _violet.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _question.topic.toUpperCase(),
                            style: const TextStyle(
                              color: Color(0xFFDDD6FE),
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.1,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        _question.prompt,
                        style: const TextStyle(color: _text, fontSize: 20, fontWeight: FontWeight.w700, height: 1.35),
                      ),
                      const SizedBox(height: 20),
                      ...List.generate(_question.options.length, (i) {
                        final selected = _selectedOption == i;
                        final correct = i == _question.correctIndex;
                        Color borderColor = _border;
                        Color bgColor = Colors.white.withValues(alpha: 0.03);
                        if (answered) {
                          if (correct) {
                            borderColor = _emerald;
                            bgColor = _emerald.withValues(alpha: 0.16);
                          } else if (selected) {
                            borderColor = _danger;
                            bgColor = _danger.withValues(alpha: 0.16);
                          }
                        }
                        return GestureDetector(
                          onTap: () => _answer(i),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              color: bgColor,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: borderColor, width: answered && (correct || selected) ? 1.5 : 1),
                            ),
                            child: Text(
                              _question.options[i],
                              style: const TextStyle(color: _text, fontSize: 14.5, fontWeight: FontWeight.w500),
                            ),
                          ),
                        );
                      }),
                      if (answered) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: (isCorrect ? _emerald : _danger).withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: (isCorrect ? _emerald : _danger).withValues(alpha: 0.4)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _timedOut
                                    ? "Time's up!"
                                    : (isCorrect ? 'Awesome! +$_rewardXp XP (Speed Bonus!)' : 'Better luck next round!'),
                                style: TextStyle(
                                  color: isCorrect ? const Color(0xFF6EE7B7) : const Color(0xFFFCA5A5),
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(_question.fact, style: const TextStyle(color: _text, fontSize: 13.5, height: 1.45)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        ElevatedButton.icon(
                          onPressed: _pickRandomQuestion,
                          icon: const Icon(Icons.shuffle_rounded, size: 18),
                          label: const Text('New Random Question', style: TextStyle(fontWeight: FontWeight.w700)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _violet,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: const StadiumBorder(),
                          ),
                        ),
                      ],
                    ],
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
