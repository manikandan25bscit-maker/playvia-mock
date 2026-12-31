import 'package:material_ui/material_ui.dart';

class _Lesson {
  const _Lesson({
    required this.title,
    required this.category,
    required this.duration,
    required this.icon,
    required this.accent,
    required this.sections,
    required this.summary,
    required this.practiceQuestion,
    required this.practiceOptions,
    required this.correctOption,
  });

  final String title;
  final String category;
  final String duration;
  final IconData icon;
  final Color accent;
  final List<(String heading, String body)> sections;
  final List<String> summary;
  final String practiceQuestion;
  final List<String> practiceOptions;
  final int correctOption;
}

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  static const _bg = Color(0xFF07080D);
  static const _surface = Color(0xFF10121C);
  static const _border = Color(0x18FFFFFF);
  static const _text = Color(0xFFF5F7FF);
  static const _muted = Color(0xFF9AA3BA);
  static const _violet = Color(0xFF7C3AED);
  static const _cyan = Color(0xFF06B6D4);
  static const _emerald = Color(0xFF10B981);

  String _selectedCategory = 'All';

  static const _categories = ['All', 'Democracy', 'Rights', 'Services', 'Awareness'];

  static const _lessons = <_Lesson>[
    _Lesson(
      title: 'How Elections Work',
      category: 'Democracy',
      duration: '5 min read',
      icon: Icons.how_to_vote_rounded,
      accent: _violet,
      sections: [
        ('1. Voter Registration', 'Eligible citizens register on the official electoral roll so every ballot is counted fairly and only once.'),
        ('2. Secret Ballot', 'Voting in private protects citizens from pressure or intimidation and ensures free choice.'),
        ('3. Counting & Oversight', 'Independent election officials and observers verify results transparently.'),
      ],
      summary: [
        'Register early to confirm your polling station.',
        'Secret ballots protect every voter’s independence.',
        'Transparent counting builds public trust.',
      ],
      practiceQuestion: 'Why is the secret ballot important in a democracy?',
      practiceOptions: [
        'It speeds up printing',
        'It protects voters from pressure and intimidation',
        'It removes the need for counting',
      ],
      correctOption: 1,
    ),
    _Lesson(
      title: 'Understanding Fundamental Rights',
      category: 'Rights',
      duration: '6 min read',
      icon: Icons.balance_rounded,
      accent: _cyan,
      sections: [
        ('1. Equality Before Law', 'Every person is entitled to equal legal protection without unfair discrimination.'),
        ('2. Freedom of Expression', 'Citizens may share ideas, debate policy, and peacefully express opinions within legal bounds.'),
        ('3. Right to Remedies', 'Courts allow people to challenge unfair actions when their core rights are violated.'),
      ],
      summary: [
        'Fundamental rights apply equally to all citizens.',
        'Rights come with respect for the rights of others.',
        'Independent courts protect rights from abuse.',
      ],
      practiceQuestion: 'What protects citizens if their fundamental rights are violated?',
      practiceOptions: [
        'Ignoring the issue',
        'The right to seek remedies through independent courts',
        'Private social media polls',
      ],
      correctOption: 1,
    ),
    _Lesson(
      title: 'Accessing Public e-Services',
      category: 'Services',
      duration: '4 min read',
      icon: Icons.account_balance_rounded,
      accent: _emerald,
      sections: [
        ('1. Official Portals', 'Always verify government web addresses before uploading IDs or personal information.'),
        ('2. Tracking Applications', 'Save your reference number so you can monitor status updates transparently.'),
        ('3. Feedback & Grievances', 'Use built-in grievance redressal forms to report delays or service errors.'),
      ],
      summary: [
        'Use verified official portals for civic services.',
        'Keep application reference IDs handy.',
        'Report delays through official feedback channels.',
      ],
      practiceQuestion: 'What should you keep after submitting an online civic application?',
      practiceOptions: [
        'Nothing at all',
        'Your official reference/tracking number',
        'A stranger’s phone number',
      ],
      correctOption: 1,
    ),
    _Lesson(
      title: 'Spotting Civic Misinformation',
      category: 'Awareness',
      duration: '5 min read',
      icon: Icons.verified_user_rounded,
      accent: Color(0xFFEC4899),
      sections: [
        ('1. Check the Source', 'Confirm whether an announcement comes from an official agency or trusted outlet.'),
        ('2. Inspect the Date', 'Old news and outdated alerts are frequently reshared as urgent breaking updates.'),
        ('3. Pause Before Sharing', 'Taking 30 seconds to verify prevents confusion and protects your community.'),
      ],
      summary: [
        'Verify source, date, and official links.',
        'Avoid forwarding unverified screenshots.',
        'Share accurate corrections calmly.',
      ],
      practiceQuestion: 'What is the best first step when you see a shocking viral civic alert?',
      practiceOptions: [
        'Forward it to every group immediately',
        'Verify it against an official source and date',
        'Add extra urgency to the headline',
      ],
      correctOption: 1,
    ),
  ];

  List<_Lesson> get _filtered => _selectedCategory == 'All'
      ? _lessons
      : _lessons.where((l) => l.category == _selectedCategory).toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: _text),
        title: const Text('Learning Library', style: TextStyle(color: _text, fontWeight: FontWeight.w800)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'STRUCTURED CIVIC LESSONS',
                  style: TextStyle(color: Color(0xFF67E8F9), fontSize: 11.5, fontWeight: FontWeight.w700, letterSpacing: 1.5),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Explore bite-sized guides',
                  style: TextStyle(color: _text, fontSize: 26, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 16),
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
                const SizedBox(height: 20),
                ..._filtered.map(
                  (lesson) => GestureDetector(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => _LessonDetailScreen(lesson: lesson)),
                    ),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: _surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: _border),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(18),
                              gradient: LinearGradient(
                                colors: [lesson.accent.withValues(alpha: 0.35), lesson.accent.withValues(alpha: 0.12)],
                              ),
                              border: Border.all(color: lesson.accent.withValues(alpha: 0.4)),
                            ),
                            child: Icon(lesson.icon, color: lesson.accent, size: 30),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${lesson.category.toUpperCase()} • ${lesson.duration.toUpperCase()}',
                                  style: TextStyle(color: lesson.accent, fontSize: 10.5, fontWeight: FontWeight.w700, letterSpacing: 1),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  lesson.title,
                                  style: const TextStyle(color: _text, fontSize: 16.5, fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${lesson.sections.length} sections • Summary & practice question',
                                  style: const TextStyle(color: _muted, fontSize: 12.5),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded, color: _muted),
                        ],
                      ),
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

class _LessonDetailScreen extends StatefulWidget {
  const _LessonDetailScreen({required this.lesson});
  final _Lesson lesson;

  @override
  State<_LessonDetailScreen> createState() => _LessonDetailScreenState();
}

class _LessonDetailScreenState extends State<_LessonDetailScreen> {
  static const _bg = Color(0xFF07080D);
  static const _surface = Color(0xFF10121C);
  static const _border = Color(0x18FFFFFF);
  static const _text = Color(0xFFF5F7FF);
  static const _muted = Color(0xFF9AA3BA);
  static const _emerald = Color(0xFF10B981);
  static const _danger = Color(0xFFEF4444);

  int? _selectedAnswer;

  @override
  Widget build(BuildContext context) {
    final lesson = widget.lesson;
    final answered = _selectedAnswer != null;
    final correct = _selectedAnswer == lesson.correctOption;

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: _text),
        title: Text(lesson.category, style: const TextStyle(color: _text, fontWeight: FontWeight.w700)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Illustration Banner
                Container(
                  height: 150,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: LinearGradient(
                      colors: [lesson.accent.withValues(alpha: 0.35), _surface],
                    ),
                    border: Border.all(color: lesson.accent.withValues(alpha: 0.4)),
                  ),
                  child: Center(
                    child: Icon(lesson.icon, color: lesson.accent, size: 68),
                  ),
                ),
                const SizedBox(height: 20),
                Text(lesson.title, style: const TextStyle(color: _text, fontSize: 26, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(lesson.duration, style: const TextStyle(color: _muted, fontSize: 13.5)),
                const SizedBox(height: 20),

                // Structured Sections
                ...lesson.sections.map(
                  (s) => Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: _surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: _border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.$1, style: const TextStyle(color: _text, fontSize: 15.5, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 6),
                        Text(s.$2, style: const TextStyle(color: _muted, fontSize: 14, height: 1.5)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                // Summary Box
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: _emerald.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: _emerald.withValues(alpha: 0.35)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Key Summary', style: TextStyle(color: Color(0xFF6EE7B7), fontSize: 15, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 10),
                      ...lesson.summary.map(
                        (point) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('• ', style: TextStyle(color: Color(0xFF6EE7B7), fontWeight: FontWeight.w800)),
                              Expanded(child: Text(point, style: const TextStyle(color: _text, fontSize: 13.5))),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Practice Question
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: _surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: _border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'PRACTICE QUESTION',
                        style: TextStyle(color: Color(0xFF67E8F9), fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.3),
                      ),
                      const SizedBox(height: 8),
                      Text(lesson.practiceQuestion, style: const TextStyle(color: _text, fontSize: 16, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 14),
                      ...List.generate(lesson.practiceOptions.length, (i) {
                        final isSelected = _selectedAnswer == i;
                        final isRight = i == lesson.correctOption;
                        Color borderColor = _border;
                        if (answered) {
                          if (isRight) borderColor = _emerald;
                          else if (isSelected) borderColor = _danger;
                        }
                        return GestureDetector(
                          onTap: () => setState(() => _selectedAnswer = i),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(13),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.03),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: borderColor, width: answered && (isRight || isSelected) ? 1.5 : 1),
                            ),
                            child: Text(lesson.practiceOptions[i], style: const TextStyle(color: _text, fontSize: 14)),
                          ),
                        );
                      }),
                      if (answered) ...[
                        const SizedBox(height: 6),
                        Text(
                          correct ? 'Correct! Great job.' : 'Try again — review the summary above.',
                          style: TextStyle(
                            color: correct ? const Color(0xFF6EE7B7) : const Color(0xFFFCA5A5),
                            fontWeight: FontWeight.w700,
                            fontSize: 13.5,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
