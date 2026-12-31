import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

class _BattleQuestion {
  const _BattleQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
  });

  final String question;
  final List<String> options;
  final int correctIndex;
}

class _BattleRecord {
  const _BattleRecord({
    required this.opponent,
    required this.myScore,
    required this.opponentScore,
    required this.roomCode,
    required this.playedAt,
  });

  final String opponent;
  final int myScore;
  final int opponentScore;
  final String roomCode;
  final String playedAt;

  String get outcome => myScore > opponentScore ? 'Won' : (myScore == opponentScore ? 'Tie' : 'Lost');
}

class MultiplayerQuizScreen extends StatefulWidget {
  const MultiplayerQuizScreen({super.key, required this.userName});

  final String userName;

  @override
  State<MultiplayerQuizScreen> createState() => _MultiplayerQuizScreenState();
}

class _MultiplayerQuizScreenState extends State<MultiplayerQuizScreen> {
  static const _bg = Color(0xFF07080D);
  static const _surface = Color(0xFF10121C);
  static const _border = Color(0x18FFFFFF);
  static const _text = Color(0xFFF5F7FF);
  static const _muted = Color(0xFF9AA3BA);
  static const _violet = Color(0xFF7C3AED);
  static const _cyan = Color(0xFF06B6D4);
  static const _emerald = Color(0xFF10B981);
  static const _danger = Color(0xFFEF4444);
  static const _roundSeconds = 20;

  static const _friends = ['Maya Patel', 'Arjun Nair', 'Sofia Chen', 'Liam Brooks'];
  static const _questions = <_BattleQuestion>[
    _BattleQuestion(
      question: 'Which branch of government makes the laws?',
      options: ['Executive', 'Legislative', 'Judicial', 'Central Bank'],
      correctIndex: 1,
    ),
    _BattleQuestion(
      question: 'What does a secret ballot protect?',
      options: ['Printing costs', 'Voter privacy and independence', 'Tax rates', 'Venue hours'],
      correctIndex: 1,
    ),
    _BattleQuestion(
      question: 'What is the main goal of participatory budgeting?',
      options: ['Secret spending', 'Letting residents vote on community fund priorities', 'Removing councils', 'Random grants'],
      correctIndex: 1,
    ),
    _BattleQuestion(
      question: 'What should you do before sharing a viral civic alert?',
      options: ['Forward immediately', 'Verify with an official source', 'Add urgent caps', 'Ignore the date'],
      correctIndex: 1,
    ),
  ];

  final _rng = Random();
  Timer? _roundTimer;
  Timer? _matchTimer;

  bool _matching = false;
  bool _showHistory = false;
  String? _opponent;
  String _roomCode = 'PLV-4821';
  int _index = 0;
  int _myScore = 0;
  int _opponentScore = 0;
  int _secondsLeft = _roundSeconds;
  int? _selectedOption;
  bool _timedOut = false;
  bool _opponentCorrectLast = false;
  bool _finished = false;

  final List<_BattleRecord> _history = [
    const _BattleRecord(opponent: 'Maya Patel', myScore: 300, opponentScore: 200, roomCode: 'PLV-3012', playedAt: 'Today • 11:20 AM'),
    const _BattleRecord(opponent: 'Arjun Nair', myScore: 200, opponentScore: 300, roomCode: 'PLV-2844', playedAt: 'Yesterday • 6:45 PM'),
    const _BattleRecord(opponent: 'Sofia Chen', myScore: 400, opponentScore: 300, roomCode: 'PLV-1907', playedAt: '2 days ago'),
  ];

  @override
  void dispose() {
    _roundTimer?.cancel();
    _matchTimer?.cancel();
    super.dispose();
  }

  void _quickMatch() {
    _matchTimer?.cancel();
    setState(() {
      _matching = true;
      _opponent = null;
      _finished = false;
    });
    _matchTimer = Timer(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      final friend = _friends[_rng.nextInt(_friends.length)];
      _startMatch(friend);
    });
  }

  void _startMatch(String friend) {
    _matchTimer?.cancel();
    _roundTimer?.cancel();
    setState(() {
      _matching = false;
      _opponent = friend;
      _roomCode = 'PLV-${1000 + _rng.nextInt(9000)}';
      _index = 0;
      _myScore = 0;
      _opponentScore = 0;
      _selectedOption = null;
      _timedOut = false;
      _finished = false;
      _secondsLeft = _roundSeconds;
    });
    _startRoundTimer();
  }

  void _startRoundTimer() {
    _roundTimer?.cancel();
    _roundTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsLeft <= 1) {
        timer.cancel();
        final oppRight = _rng.nextInt(100) < 72;
        setState(() {
          _secondsLeft = 0;
          _timedOut = true;
          _opponentCorrectLast = oppRight;
          if (oppRight) _opponentScore += 100;
        });
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  void _answer(int optionIndex) {
    if (_selectedOption != null || _timedOut) return;
    _roundTimer?.cancel();
    final q = _questions[_index];
    final iAmRight = optionIndex == q.correctIndex;
    final oppRight = _rng.nextInt(100) < 72;

    setState(() {
      _selectedOption = optionIndex;
      _opponentCorrectLast = oppRight;
      if (iAmRight) _myScore += 100;
      if (oppRight) _opponentScore += 100;
    });
  }

  void _next() {
    if (_index + 1 < _questions.length) {
      setState(() {
        _index++;
        _selectedOption = null;
        _timedOut = false;
        _secondsLeft = _roundSeconds;
      });
      _startRoundTimer();
    } else {
      _roundTimer?.cancel();
      setState(() {
        _finished = true;
        _history.insert(
          0,
          _BattleRecord(
            opponent: _opponent!,
            myScore: _myScore,
            opponentScore: _opponentScore,
            roomCode: _roomCode,
            playedAt: 'Just now',
          ),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: _text),
        title: Text(
          _showHistory ? 'Battle History' : 'Multiplayer Quiz Battle',
          style: const TextStyle(color: _text, fontWeight: FontWeight.w800),
        ),
        actions: [
          TextButton.icon(
            onPressed: () => setState(() => _showHistory = !_showHistory),
            icon: Icon(_showHistory ? Icons.sports_kabaddi_rounded : Icons.history_rounded, color: const Color(0xFF67E8F9), size: 18),
            label: Text(_showHistory ? 'Lobby' : 'History', style: const TextStyle(color: Color(0xFF67E8F9), fontWeight: FontWeight.w700)),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 660),
            child: _showHistory
                ? _buildHistoryView()
                : (_matching
                    ? _buildMatchingView()
                    : (_opponent == null
                        ? _buildLobby()
                        : (_finished ? _buildResults() : _buildMatch()))),
          ),
        ),
      ),
    );
  }

  Widget _buildMatchingView() {
    return Container(
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: _border),
      ),
      child: const Column(
        children: [
          CircularProgressIndicator(strokeWidth: 3, color: _cyan),
          SizedBox(height: 22),
          Text('Finding an opponent...', style: TextStyle(color: _text, fontSize: 20, fontWeight: FontWeight.w800)),
          SizedBox(height: 8),
          Text('Matching by civic XP and recent quiz accuracy', style: TextStyle(color: _muted, fontSize: 13.5)),
        ],
      ),
    );
  }

  Widget _buildLobby() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'HEAD-TO-HEAD COMPETITION',
          style: TextStyle(color: Color(0xFF67E8F9), fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.5),
        ),
        const SizedBox(height: 8),
        const Text(
          'Challenge a friend',
          style: TextStyle(color: _text, fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -0.6),
        ),
        const SizedBox(height: 8),
        const Text(
          'Use Quick Match or pick a friend for a 4-round timed civic quiz battle.',
          style: TextStyle(color: _muted, fontSize: 14.5),
        ),
        const SizedBox(height: 18),
        ElevatedButton.icon(
          onPressed: _quickMatch,
          icon: const Icon(Icons.bolt_rounded, size: 20),
          label: const Text('Quick Match Opponent', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          style: ElevatedButton.styleFrom(
            backgroundColor: _violet,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape: const StadiumBorder(),
          ),
        ),
        const SizedBox(height: 20),
        ..._friends.map(
          (friend) => Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: _border),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: _violet.withValues(alpha: 0.3),
                  child: Text(
                    friend[0],
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(friend, style: const TextStyle(color: _text, fontSize: 15.5, fontWeight: FontWeight.w700)),
                      const Text('Online • Ready to play', style: TextStyle(color: Color(0xFF6EE7B7), fontSize: 12)),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: () => _startMatch(friend),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _cyan,
                    foregroundColor: const Color(0xFF07080D),
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  ),
                  child: const Text('Challenge', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMatch() {
    final q = _questions[_index];
    final answered = _selectedOption != null || _timedOut;
    final iAmRight = !_timedOut && _selectedOption == q.correctIndex;
    final timerRatio = _secondsLeft / _roundSeconds;
    final timerColor = _secondsLeft <= 6 ? _danger : (_secondsLeft <= 12 ? const Color(0xFFF59E0B) : _cyan);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Scoreboard
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _border),
            gradient: LinearGradient(
              colors: [_violet.withValues(alpha: 0.25), _surface, _cyan.withValues(alpha: 0.2)],
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    Text(widget.userName.split(' ').first, style: const TextStyle(color: _text, fontWeight: FontWeight.w700)),
                    Text('$_myScore', style: const TextStyle(color: Color(0xFF67E8F9), fontSize: 28, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
              Column(
                children: [
                  Text('${_secondsLeft}s', style: TextStyle(color: timerColor, fontWeight: FontWeight.w800, fontSize: 16)),
                  const SizedBox(height: 2),
                  Text(_roomCode, style: const TextStyle(color: _muted, fontSize: 10.5)),
                ],
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(_opponent!.split(' ').first, style: const TextStyle(color: _text, fontWeight: FontWeight.w700)),
                    Text('$_opponentScore', style: const TextStyle(color: Color(0xFFFCD34D), fontSize: 28, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: timerRatio,
            minHeight: 6,
            backgroundColor: Colors.white.withValues(alpha: 0.08),
            valueColor: AlwaysStoppedAnimation(timerColor),
          ),
        ),
        const SizedBox(height: 18),

        // Question card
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
              Text(
                'Round ${_index + 1} of ${_questions.length}',
                style: const TextStyle(color: Color(0xFF67E8F9), fontSize: 12, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              Text(q.question, style: const TextStyle(color: _text, fontSize: 20, fontWeight: FontWeight.w700)),
              const SizedBox(height: 18),
              ...List.generate(q.options.length, (i) {
                final selected = _selectedOption == i;
                final correct = i == q.correctIndex;
                Color borderColor = _border;
                if (answered) {
                  if (correct) borderColor = _emerald;
                  else if (selected) borderColor = _danger;
                }
                return GestureDetector(
                  onTap: () => _answer(i),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.03),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: borderColor, width: answered && (correct || selected) ? 1.5 : 1),
                    ),
                    child: Text(q.options[i], style: const TextStyle(color: _text, fontSize: 14.5)),
                  ),
                );
              }),
              if (answered) ...[
                const SizedBox(height: 8),
                Text(
                  _timedOut
                      ? "Time's up! You: +0  •  ${_opponent!.split(' ').first}: ${_opponentCorrectLast ? '+100' : '+0'}"
                      : 'You: ${iAmRight ? '+100' : '+0'}  •  ${_opponent!.split(' ').first}: ${_opponentCorrectLast ? '+100' : '+0'}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Color(0xFF6EE7B7), fontWeight: FontWeight.w700, fontSize: 13.5),
                ),
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed: _next,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _violet,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: const StadiumBorder(),
                  ),
                  child: Text(
                    _index + 1 < _questions.length ? 'Next Round' : 'Compare Final Scores',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildResults() {
    final won = _myScore > _opponentScore;
    final tied = _myScore == _opponentScore;
    final headline = tied ? "It's a Tie!" : (won ? 'Victory!' : 'Close Match!');

    return Container(
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: _border),
      ),
      child: Column(
        children: [
          Icon(
            Icons.emoji_events_rounded,
            color: won ? const Color(0xFFF59E0B) : const Color(0xFF67E8F9),
            size: 56,
          ),
          const SizedBox(height: 12),
          Text(headline, style: const TextStyle(color: _text, fontSize: 28, fontWeight: FontWeight.w800)),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    Text(widget.userName.split(' ').first, style: const TextStyle(color: _muted, fontWeight: FontWeight.w600)),
                    Text('$_myScore pts', style: const TextStyle(color: Color(0xFF67E8F9), fontSize: 24, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(_opponent!.split(' ').first, style: const TextStyle(color: _muted, fontWeight: FontWeight.w600)),
                    Text('$_opponentScore pts', style: const TextStyle(color: Color(0xFFFCD34D), fontSize: 24, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _startMatch(_opponent!),
              style: ElevatedButton.styleFrom(
                backgroundColor: _violet,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: const StadiumBorder(),
              ),
              child: const Text('Rematch', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: () => setState(() => _showHistory = true),
            child: const Text('View Battle History & Stats', style: TextStyle(color: Color(0xFF67E8F9))),
          ),
          TextButton(
            onPressed: () => setState(() => _opponent = null),
            child: const Text('Back to Lobby', style: TextStyle(color: _muted)),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryView() {
    final total = _history.length;
    final wins = _history.where((h) => h.outcome == 'Won').length;
    final winRate = total == 0 ? 0 : ((wins / total) * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: _StatBox(label: 'Matches', value: '$total', color: _cyan)),
            const SizedBox(width: 10),
            Expanded(child: _StatBox(label: 'Wins', value: '$wins', color: _emerald)),
            const SizedBox(width: 10),
            Expanded(child: _StatBox(label: 'Win Rate', value: '$winRate%', color: const Color(0xFFF59E0B))),
          ],
        ),
        const SizedBox(height: 20),
        ..._history.map((h) {
          final color = h.outcome == 'Won'
              ? _emerald
              : (h.outcome == 'Tie' ? _cyan : _danger);
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: color.withValues(alpha: 0.35)),
            ),
            child: Row(
              children: [
                Icon(Icons.sports_kabaddi_rounded, color: color, size: 24),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('vs ${h.opponent}', style: const TextStyle(color: _text, fontWeight: FontWeight.w700, fontSize: 15)),
                      Text('${h.roomCode} • ${h.playedAt}', style: const TextStyle(color: _muted, fontSize: 12)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('${h.myScore} - ${h.opponentScore}', style: const TextStyle(color: _text, fontWeight: FontWeight.w800, fontSize: 15)),
                    Text(h.outcome, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({required this.label, required this.value, required this.color});
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF10121C),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x18FFFFFF)),
      ),
      child: Column(
        children: [
          Text(value, style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.w800)),
          Text(label, style: const TextStyle(color: Color(0xFF9AA3BA), fontSize: 12)),
        ],
      ),
    );
  }
}
