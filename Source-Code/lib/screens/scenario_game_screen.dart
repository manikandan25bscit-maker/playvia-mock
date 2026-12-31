import 'package:material_ui/material_ui.dart';

class _DecisionOption {
  const _DecisionOption({
    required this.label,
    required this.outcome,
    required this.trustDelta,
    required this.xpReward,
  });

  final String label;
  final String outcome;
  final int trustDelta;
  final int xpReward;
}

class _CivicScenario {
  const _CivicScenario({
    required this.title,
    required this.category,
    required this.situation,
    required this.options,
  });

  final String title;
  final String category;
  final String situation;
  final List<_DecisionOption> options;
}

class ScenarioGameScreen extends StatefulWidget {
  const ScenarioGameScreen({super.key});

  @override
  State<ScenarioGameScreen> createState() => _ScenarioGameScreenState();
}

class _ScenarioGameScreenState extends State<ScenarioGameScreen> {
  static const _bg = Color(0xFF07080D);
  static const _surface = Color(0xFF10121C);
  static const _border = Color(0x18FFFFFF);
  static const _text = Color(0xFFF5F7FF);
  static const _muted = Color(0xFF9AA3BA);
  static const _violet = Color(0xFF7C3AED);
  static const _cyan = Color(0xFF06B6D4);
  static const _emerald = Color(0xFF10B981);
  static const _danger = Color(0xFFEF4444);

  static const _scenarios = <_CivicScenario>[
    _CivicScenario(
      title: 'Neighborhood Flood Drain Crisis',
      category: 'Public Services',
      situation:
          'Heavy rain is forecast in 48 hours and two storm drains on Main Street are blocked with debris. Residents are worried about flooding.',
      options: [
        _DecisionOption(
          label: 'Report through the official city portal & organize a safe volunteer check',
          outcome: 'The city dispatches a cleanup crew in time and neighbors appreciate the coordinated effort.',
          trustDelta: 20,
          xpReward: 180,
        ),
        _DecisionOption(
          label: 'Post an angry complaint without location details',
          outcome: 'Workers cannot locate the exact drains quickly, delaying maintenance until after the rain starts.',
          trustDelta: -10,
          xpReward: 40,
        ),
        _DecisionOption(
          label: 'Ignore it and assume someone else will report it',
          outcome: 'The drains remain blocked, causing minor street flooding and traffic delays.',
          trustDelta: -20,
          xpReward: 0,
        ),
      ],
    ),
    _CivicScenario(
      title: 'Viral Rumor Before Local Vote',
      category: 'Public Awareness',
      situation:
          'A widely shared message claims polling stations are closing three hours early tomorrow, causing confusion in your neighborhood group chat.',
      options: [
        _DecisionOption(
          label: 'Check the official election commission page and share the verified schedule',
          outcome: 'Misinformation stops spreading and more residents vote confidently during official hours.',
          trustDelta: 25,
          xpReward: 200,
        ),
        _DecisionOption(
          label: 'Forward the rumor with a question mark',
          outcome: 'Others screenshot the message without context, increasing confusion.',
          trustDelta: -15,
          xpReward: 20,
        ),
        _DecisionOption(
          label: 'Mute the chat and say nothing',
          outcome: 'Several neighbors miss their chance to vote due to the false timing.',
          trustDelta: -10,
          xpReward: 0,
        ),
      ],
    ),
    _CivicScenario(
      title: 'Community Park Budget Vote',
      category: 'Democracy',
      situation:
          'Your city council allocates a small participatory budget for the local park. Residents are split between better night lighting, a playground upgrade, and more benches.',
      options: [
        _DecisionOption(
          label: 'Host a quick poll, share costs transparently, and prioritize safety lighting first',
          outcome: 'Residents feel heard and safer evening walkways benefit everyone in the community.',
          trustDelta: 20,
          xpReward: 190,
        ),
        _DecisionOption(
          label: 'Pick your personal favorite without consulting neighbors',
          outcome: 'The upgrade gets built, but low community buy-in leads to frustration at the next meeting.',
          trustDelta: -12,
          xpReward: 50,
        ),
        _DecisionOption(
          label: 'Delay the decision until the budget expires',
          outcome: 'The funds are returned to the general pool and the park receives no improvements.',
          trustDelta: -18,
          xpReward: 0,
        ),
      ],
    ),
  ];

  int _index = 0;
  int _trustScore = 50;
  int _totalXp = 0;
  int? _chosenOption;
  bool _finished = false;

  void _choose(int optionIndex) {
    if (_chosenOption != null) return;
    final option = _scenarios[_index].options[optionIndex];
    setState(() {
      _chosenOption = optionIndex;
      _trustScore = (_trustScore + option.trustDelta).clamp(0, 100);
      _totalXp += option.xpReward;
    });
  }

  void _next() {
    if (_index + 1 < _scenarios.length) {
      setState(() {
        _index++;
        _chosenOption = null;
      });
    } else {
      setState(() => _finished = true);
    }
  }

  void _restart() {
    setState(() {
      _index = 0;
      _trustScore = 50;
      _totalXp = 0;
      _chosenOption = null;
      _finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: _text),
        title: const Text('Civic Scenario Game', style: TextStyle(color: _text, fontWeight: FontWeight.w800)),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 660),
            child: _finished ? _buildSummary() : _buildScenarioView(),
          ),
        ),
      ),
    );
  }

  Widget _buildScenarioView() {
    final scenario = _scenarios[_index];
    final decided = _chosenOption != null;
    final outcome = decided ? scenario.options[_chosenOption!] : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Live metrics bar
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Community Trust: $_trustScore%', style: const TextStyle(color: _text, fontSize: 12.5, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: _trustScore / 100,
                        minHeight: 6,
                        backgroundColor: Colors.white.withValues(alpha: 0.08),
                        valueColor: AlwaysStoppedAnimation(_trustScore >= 50 ? _emerald : _danger),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              decoration: BoxDecoration(
                color: _surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _border),
              ),
              child: Text(
                '$_totalXp XP',
                style: const TextStyle(color: Color(0xFFFCD34D), fontSize: 15, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        // Scenario card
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _cyan.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      scenario.category.toUpperCase(),
                      style: const TextStyle(color: Color(0xFF67E8F9), fontSize: 10.5, fontWeight: FontWeight.w700, letterSpacing: 1.1),
                    ),
                  ),
                  Text(
                    'Scenario ${_index + 1} of ${_scenarios.length}',
                    style: const TextStyle(color: _muted, fontSize: 12.5, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(scenario.title, style: const TextStyle(color: _text, fontSize: 22, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text(scenario.situation, style: const TextStyle(color: _muted, fontSize: 14.5, height: 1.55)),
              const SizedBox(height: 20),
              ...List.generate(scenario.options.length, (i) {
                final opt = scenario.options[i];
                final selected = _chosenOption == i;
                final positive = opt.trustDelta > 0;
                Color borderColor = _border;
                Color bgColor = Colors.white.withValues(alpha: 0.03);
                if (decided && selected) {
                  borderColor = positive ? _emerald : _danger;
                  bgColor = (positive ? _emerald : _danger).withValues(alpha: 0.15);
                }
                return GestureDetector(
                  onTap: () => _choose(i),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: borderColor, width: selected ? 1.5 : 1),
                    ),
                    child: Text(opt.label, style: const TextStyle(color: _text, fontSize: 14, fontWeight: FontWeight.w500)),
                  ),
                );
              }),
              if (outcome != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: (outcome.trustDelta > 0 ? _emerald : _danger).withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: (outcome.trustDelta > 0 ? _emerald : _danger).withValues(alpha: 0.4)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${outcome.trustDelta >= 0 ? '+${outcome.trustDelta}' : outcome.trustDelta}% Trust • +${outcome.xpReward} XP',
                        style: TextStyle(
                          color: outcome.trustDelta > 0 ? const Color(0xFF6EE7B7) : const Color(0xFFFCA5A5),
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(outcome.outcome, style: const TextStyle(color: _text, fontSize: 13.5, height: 1.45)),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: _next,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _violet,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: const StadiumBorder(),
                  ),
                  child: Text(
                    _index + 1 < _scenarios.length ? 'Next Scenario' : 'See Final Impact',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSummary() {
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
            backgroundColor: Color(0x3306B6D4),
            child: Icon(Icons.public_rounded, color: Color(0xFF67E8F9), size: 36),
          ),
          const SizedBox(height: 18),
          const Text('Impact Summary', style: TextStyle(color: _text, fontSize: 26, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(
            'Final Community Trust: $_trustScore%\nTotal Earned: +$_totalXp XP',
            textAlign: TextAlign.center,
            style: const TextStyle(color: _muted, fontSize: 15, height: 1.6),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _restart,
              style: ElevatedButton.styleFrom(
                backgroundColor: _violet,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: const StadiumBorder(),
              ),
              child: const Text('Play Again', style: TextStyle(fontWeight: FontWeight.w700)),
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
