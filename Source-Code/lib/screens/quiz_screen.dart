import 'package:material_ui/material_ui.dart';

enum QuizDifficulty { easy, medium, hard }

class _QuizQuestion {
  const _QuizQuestion({
    required this.difficulty,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final QuizDifficulty difficulty;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  static const _bg = Color(0xFF07080D);
  static const _surface = Color(0xFF10121C);
  static const _border = Color(0x18FFFFFF);
  static const _text = Color(0xFFF5F7FF);
  static const _muted = Color(0xFF9AA3BA);
  static const _violet = Color(0xFF7C3AED);
  static const _cyan = Color(0xFF06B6D4);
  static const _emerald = Color(0xFF10B981);
  static const _danger = Color(0xFFEF4444);

  static const _bank = <_QuizQuestion>[
    // Easy
    _QuizQuestion(
      difficulty: QuizDifficulty.easy,
      question: 'Which document serves as the supreme law in most constitutional democracies?',
      options: ['A local bylaw', 'The Constitution', 'A court memo', 'A tax notice'],
      correctIndex: 1,
      explanation: 'The Constitution establishes the framework of government and protects fundamental rights.',
    ),
    _QuizQuestion(
      difficulty: QuizDifficulty.easy,
      question: 'What is the primary purpose of voting in an election?',
      options: ['To pay taxes', 'To choose representatives and express civic choice', 'To write laws directly at banks', 'To apply for a passport'],
      correctIndex: 1,
      explanation: 'Voting lets citizens select leaders and influence public policy peacefully.',
    ),
    _QuizQuestion(
      difficulty: QuizDifficulty.easy,
      question: 'Which emergency action best demonstrates responsible civic behavior during a power outage?',
      options: ['Block intersections', 'Spread unverified rumors', 'Check on neighbors and follow official updates', 'Leave appliances running'],
      correctIndex: 2,
      explanation: 'Helping vulnerable neighbors and relying on verified updates keeps communities safe.',
    ),
    // Medium
    _QuizQuestion(
      difficulty: QuizDifficulty.medium,
      question: 'What is the principle of "separation of powers"?',
      options: [
        'Giving all power to one ministry',
        'Dividing authority among legislative, executive, and judicial branches',
        'Letting corporations write statutes',
        'Removing local governments',
      ],
      correctIndex: 1,
      explanation: 'Separating powers creates checks and balances so no single branch dominates.',
    ),
    _QuizQuestion(
      difficulty: QuizDifficulty.medium,
      question: 'Which branch of government is primarily responsible for interpreting laws?',
      options: ['Executive', 'Legislative', 'Judicial', 'Treasury'],
      correctIndex: 2,
      explanation: 'The judiciary interprets laws and ensures they align with the constitution.',
    ),
    _QuizQuestion(
      difficulty: QuizDifficulty.medium,
      question: 'What does a public hearing allow citizens to do?',
      options: [
        'Skip tax deadlines',
        'Share feedback on proposed local policies or projects',
        'Appoint judges personally',
        'Access private medical records',
      ],
      correctIndex: 1,
      explanation: 'Public hearings promote transparency by giving residents a voice before decisions are finalized.',
    ),
    // Hard
    _QuizQuestion(
      difficulty: QuizDifficulty.hard,
      question: 'What is the main goal of Freedom of Information (FOI) laws?',
      options: [
        'Restrict journalism',
        'Enable citizens to request access to public government records',
        'Privatize public libraries',
        'Eliminate court records',
      ],
      correctIndex: 1,
      explanation: 'FOI laws strengthen accountability by allowing public access to non-sensitive government data.',
    ),
    _QuizQuestion(
      difficulty: QuizDifficulty.hard,
      question: 'Which practice best strengthens participatory budgeting in a city?',
      options: [
        'Keeping budgets secret until year-end',
        'Inviting residents to propose and vote on how a share of public funds is spent',
        'Assigning funds randomly',
        'Outsourcing all voting to private firms',
      ],
      correctIndex: 1,
      explanation: 'Participatory budgeting directly involves citizens in prioritizing community investments.',
    ),
    _QuizQuestion(
      difficulty: QuizDifficulty.hard,
      question: 'Why is an independent judiciary essential to the rule of law?',
      options: [
        'It maximizes campaign donations',
        'It ensures disputes and government actions are judged impartially under the law',
        'It replaces elections',
        'It enforces media censorship',
      ],
      correctIndex: 1,
      explanation: 'Judicial independence ensures everyone—including the government—is held to the same law.',
    ),
  ];

  QuizDifficulty? _difficulty;
  List<_QuizQuestion> _questions = [];
  int _index = 0;
  int? _selectedOption;
  int _score = 0;
  bool _finished = false;

  void _startQuiz(QuizDifficulty difficulty) {
    setState(() {
      _difficulty = difficulty;
      _questions = _bank.where((q) => q.difficulty == difficulty).toList();
      _index = 0;
      _selectedOption = null;
      _score = 0;
      _finished = false;
    });
  }

  void _selectOption(int optionIndex) {
    if (_selectedOption != null) return;
    final current = _questions[_index];
    setState(() {
      _selectedOption = optionIndex;
      if (optionIndex == current.correctIndex) {
        _score++;
      }
    });
  }

  void _nextQuestion() {
    if (_index + 1 < _questions.length) {
      setState(() {
        _index++;
        _selectedOption = null;
      });
    } else {
      setState(() => _finished = true);
    }
  }

  int get _xpPerCorrect => switch (_difficulty) {
        QuizDifficulty.easy => 50,
        QuizDifficulty.medium => 80,
        QuizDifficulty.hard => 120,
        null => 50,
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: _text),
        title: const Text('Civic Knowledge Quiz', style: TextStyle(color: _text, fontWeight: FontWeight.w800)),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: _difficulty == null
                ? _buildDifficultyPicker()
                : (_finished ? _buildSummary() : _buildQuestionView()),
          ),
        ),
      ),
    );
  }

  Widget _buildDifficultyPicker() {
    final options = [
      (QuizDifficulty.easy, 'Easy', 'Core civic rights & responsibilities', '+50 XP / answer', _emerald),
      (QuizDifficulty.medium, 'Medium', 'Branches of government & public policy', '+80 XP / answer', _cyan),
      (QuizDifficulty.hard, 'Hard', 'Accountability, transparency & rule of law', '+120 XP / answer', const Color(0xFFF59E0B)),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'TEST YOUR CIVIC IQ',
          style: TextStyle(color: Color(0xFF67E8F9), fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.5),
        ),
        const SizedBox(height: 8),
        const Text(
          'Choose a difficulty level',
          style: TextStyle(color: _text, fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -0.6),
        ),
        const SizedBox(height: 8),
        const Text(
          'Answer multiple-choice questions and get instant explanations to level up your civic knowledge.',
          style: TextStyle(color: _muted, fontSize: 14.5, height: 1.5),
        ),
        const SizedBox(height: 24),
        ...options.map(
          (item) => GestureDetector(
            onTap: () => _startQuiz(item.$1),
            child: Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: _surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: item.$5.withValues(alpha: 0.35)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: item.$5.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(Icons.quiz_rounded, color: item.$5),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.$2, style: const TextStyle(color: _text, fontSize: 17, fontWeight: FontWeight.w800)),
                        Text(item.$3, style: const TextStyle(color: _muted, fontSize: 13)),
                      ],
                    ),
                  ),
                  Text(item.$4, style: TextStyle(color: item.$5, fontWeight: FontWeight.w700, fontSize: 12)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuestionView() {
    final q = _questions[_index];
    final answered = _selectedOption != null;
    final isCorrect = _selectedOption == q.correctIndex;
    final progress = (_index + 1) / _questions.length;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Question ${_index + 1} of ${_questions.length}',
                style: const TextStyle(color: Color(0xFF67E8F9), fontSize: 12.5, fontWeight: FontWeight.w700),
              ),
              Text(
                'Score: $_score',
                style: const TextStyle(color: _muted, fontSize: 12.5, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: Colors.white.withValues(alpha: 0.08),
              valueColor: const AlwaysStoppedAnimation(_cyan),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            q.question,
            style: const TextStyle(color: _text, fontSize: 20, fontWeight: FontWeight.w700, height: 1.35),
          ),
          const SizedBox(height: 20),
          ...List.generate(q.options.length, (i) {
            final selected = _selectedOption == i;
            final correct = i == q.correctIndex;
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
              onTap: () => _selectOption(i),
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: borderColor, width: answered && (correct || selected) ? 1.5 : 1),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(q.options[i], style: const TextStyle(color: _text, fontSize: 14.5, fontWeight: FontWeight.w500)),
                    ),
                    if (answered && correct)
                      const Icon(Icons.check_circle_rounded, color: Color(0xFF34D399), size: 20),
                    if (answered && selected && !correct)
                      const Icon(Icons.cancel_rounded, color: Color(0xFFFCA5A5), size: 20),
                  ],
                ),
              ),
            );
          }),
          if (answered) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: (isCorrect ? _emerald : _danger).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: (isCorrect ? _emerald : _danger).withValues(alpha: 0.35)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isCorrect ? 'Correct! +$_xpPerCorrect XP' : 'Not quite right',
                    style: TextStyle(
                      color: isCorrect ? const Color(0xFF6EE7B7) : const Color(0xFFFCA5A5),
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(q.explanation, style: const TextStyle(color: _text, fontSize: 13.5, height: 1.45)),
                ],
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: _nextQuestion,
              style: ElevatedButton.styleFrom(
                backgroundColor: _violet,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: const StadiumBorder(),
              ),
              child: Text(
                _index + 1 < _questions.length ? 'Next Question' : 'View Results',
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSummary() {
    final xpEarned = _score * _xpPerCorrect;
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: _border),
      ),
      child: Column(
        children: [
          const CircleAvatar(
            radius: 34,
            backgroundColor: Color(0x3310B981),
            child: Icon(Icons.emoji_events_rounded, color: Color(0xFF34D399), size: 36),
          ),
          const SizedBox(height: 18),
          const Text('Quiz Complete!', style: TextStyle(color: _text, fontSize: 26, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(
            'You scored $_score / ${_questions.length} and earned +$xpEarned XP.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: _muted, fontSize: 15),
          ),
          const SizedBox(height: 26),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => setState(() => _difficulty = null),
              style: ElevatedButton.styleFrom(
                backgroundColor: _violet,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: const StadiumBorder(),
              ),
              child: const Text('Try Another Level', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Back to Dashboard', style: TextStyle(color: _muted)),
          ),
        ],
      ),
    );
  }
}
