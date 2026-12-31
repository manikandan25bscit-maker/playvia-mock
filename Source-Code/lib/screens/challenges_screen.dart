import 'package:material_ui/material_ui.dart';

class _CivicChallenge {
  _CivicChallenge({
    required this.title,
    required this.description,
    required this.category,
    required this.xp,
    required this.icon,
    required this.color,
    this.completed = false,
  });

  final String title;
  final String description;
  final String category;
  final int xp;
  final IconData icon;
  final Color color;
  bool completed;
}

class ChallengesScreen extends StatefulWidget {
  const ChallengesScreen({super.key});

  @override
  State<ChallengesScreen> createState() => _ChallengesScreenState();
}

class _ChallengesScreenState extends State<ChallengesScreen> {
  static const _bg = Color(0xFF07080D);
  static const _surface = Color(0xFF10121C);
  static const _border = Color(0x18FFFFFF);
  static const _text = Color(0xFFF5F7FF);
  static const _muted = Color(0xFF9AA3BA);
  static const _violet = Color(0xFF7C3AED);
  static const _cyan = Color(0xFF06B6D4);
  static const _emerald = Color(0xFF10B981);

  String _selectedCategory = 'All';

  static const _categories = [
    'All',
    'Democracy',
    'Rights',
    'Services',
    'Responsibilities',
    'Awareness',
  ];

  final List<_CivicChallenge> _challenges = [
    _CivicChallenge(
      title: 'Explore Local Election Process',
      description: 'Learn how voter registration, polling booths, and ballot counting work in your community.',
      category: 'Democracy',
      xp: 150,
      icon: Icons.how_to_vote_rounded,
      color: _violet,
      completed: true,
    ),
    _CivicChallenge(
      title: 'Map Your Fundamental Rights',
      description: 'Identify 5 core constitutional rights that protect equality, speech, and personal liberty.',
      category: 'Rights',
      xp: 200,
      icon: Icons.balance_rounded,
      color: _cyan,
      completed: true,
    ),
    _CivicChallenge(
      title: 'Navigate Public e-Services',
      description: 'Discover how to access essential government portals for IDs, certificates, and civic records.',
      category: 'Services',
      xp: 180,
      icon: Icons.account_balance_rounded,
      color: _emerald,
    ),
    _CivicChallenge(
      title: 'Civic Duty Checklist',
      description: 'Complete a pledge covering paying taxes on time, respecting public property, and helping neighbors.',
      category: 'Responsibilities',
      xp: 160,
      icon: Icons.volunteer_activism_rounded,
      color: const Color(0xFFF59E0B),
    ),
    _CivicChallenge(
      title: 'Spot Misinformation Campaign',
      description: 'Verify 3 public announcements using official government sources before sharing them online.',
      category: 'Awareness',
      xp: 220,
      icon: Icons.campaign_rounded,
      color: const Color(0xFFEC4899),
    ),
    _CivicChallenge(
      title: 'Attend or Watch a Town Hall',
      description: 'Follow a local council meeting to see how participatory budgeting and community policies are debated.',
      category: 'Democracy',
      xp: 250,
      icon: Icons.groups_rounded,
      color: _violet,
    ),
  ];

  List<_CivicChallenge> get _filtered => _selectedCategory == 'All'
      ? _challenges
      : _challenges.where((c) => c.category == _selectedCategory).toList();

  int get _completedCount => _challenges.where((c) => c.completed).length;
  int get _earnedXp => _challenges.where((c) => c.completed).fold(0, (sum, c) => sum + c.xp);
  double get _progress => _challenges.isEmpty ? 0 : _completedCount / _challenges.length;

  void _toggleChallenge(_CivicChallenge item) {
    setState(() => item.completed = !item.completed);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          item.completed ? 'Completed "${item.title}"! +${item.xp} XP' : 'Marked "${item.title}" as incomplete.',
        ),
        duration: const Duration(milliseconds: 1600),
        backgroundColor: item.completed ? _emerald : _surface,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _filtered;

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: _text),
        title: const Text('Civic Challenges', style: TextStyle(color: _text, fontWeight: FontWeight.w800)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Summary Progress Card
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Your Civic Progress',
                            style: TextStyle(color: _text, fontSize: 18, fontWeight: FontWeight.w800),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: _emerald.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '$_earnedXp XP Earned',
                              style: const TextStyle(color: Color(0xFF6EE7B7), fontSize: 12, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '$_completedCount of ${_challenges.length} challenges completed',
                        style: const TextStyle(color: _muted, fontSize: 13.5),
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: _progress,
                          minHeight: 8,
                          backgroundColor: Colors.white.withValues(alpha: 0.08),
                          valueColor: const AlwaysStoppedAnimation(Color(0xFF67E8F9)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Category Chips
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
                          labelStyle: TextStyle(
                            color: active ? Colors.white : _muted,
                            fontWeight: FontWeight.w600,
                          ),
                          side: BorderSide(
                            color: active ? const Color(0xFF8B5CF6) : _border,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 20),

                // Challenge List
                ...items.map(
                  (item) => Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: _surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: item.completed ? _emerald.withValues(alpha: 0.4) : _border,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: item.color.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(item.icon, color: item.color, size: 24),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    item.title,
                                    style: TextStyle(
                                      color: _text,
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w700,
                                      decoration: item.completed ? TextDecoration.lineThrough : null,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: item.color.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      item.category,
                                      style: TextStyle(color: item.color, fontSize: 10.5, fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(item.description, style: const TextStyle(color: _muted, fontSize: 13, height: 1.45)),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '+${item.xp} XP',
                                    style: const TextStyle(color: Color(0xFFFCD34D), fontWeight: FontWeight.w700, fontSize: 13),
                                  ),
                                  ElevatedButton.icon(
                                    onPressed: () => _toggleChallenge(item),
                                    icon: Icon(
                                      item.completed ? Icons.check_rounded : Icons.flag_outlined,
                                      size: 16,
                                    ),
                                    label: Text(item.completed ? 'Completed' : 'Complete'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: item.completed ? _emerald.withValues(alpha: 0.2) : _violet,
                                      foregroundColor: item.completed ? const Color(0xFF6EE7B7) : Colors.white,
                                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                      minimumSize: Size.zero,
                                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                      shape: const StadiumBorder(),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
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
