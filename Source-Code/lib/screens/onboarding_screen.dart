import 'package:material_ui/material_ui.dart';

import 'dashboard_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.userName,
    required this.userEmail,
  });

  final String userName;
  final String userEmail;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _bg = Color(0xFF07080D);
  static const _surface = Color(0xFF10121C);
  static const _border = Color(0x18FFFFFF);
  static const _text = Color(0xFFF5F7FF);
  static const _muted = Color(0xFF9AA3BA);
  static const _violet = Color(0xFF7C3AED);
  static const _cyan = Color(0xFF06B6D4);
  static const _emerald = Color(0xFF10B981);

  final PageController _pageController = PageController();
  int _currentPage = 0;
  String _selectedGoal = '10 min / day';

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _finishOnboarding() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => DashboardScreen(
          userName: widget.userName,
          userEmail: widget.userEmail,
        ),
      ),
    );
  }

  void _nextPage() {
    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    } else {
      _finishOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: Stack(
        children: [
          Positioned(
            top: -140,
            right: -120,
            child: IgnorePointer(
              child: Container(
                width: 420,
                height: 420,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [_violet.withValues(alpha: 0.28), Colors.transparent]),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -140,
            left: -120,
            child: IgnorePointer(
              child: Container(
                width: 380,
                height: 380,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [_cyan.withValues(alpha: 0.2), Colors.transparent]),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      child: Row(
                        children: [
                          Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(9),
                              gradient: const LinearGradient(colors: [_violet, _cyan]),
                            ),
                            child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 19),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'playvia',
                            style: TextStyle(color: _text, fontSize: 17, fontWeight: FontWeight.w800),
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: _finishOnboarding,
                            child: const Text('Skip', style: TextStyle(color: _muted, fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: PageView(
                        controller: _pageController,
                        onPageChanged: (index) => setState(() => _currentPage = index),
                        children: [
                          _buildSlide(
                            icon: Icons.rocket_launch_rounded,
                            accent: _violet,
                            eyebrow: 'STEP 1 OF 3',
                            title: 'Welcome, ${widget.userName.split(' ').first}!',
                            body:
                                'Playvia turns learning into an engaging daily habit. Discover interactive paths, complete bite-sized challenges, and grow your skills at your own pace.',
                            extra: _buildPreviewPills(const ['Interactive Paths', 'XP & Levels', 'Daily Streaks']),
                          ),
                          _buildSlide(
                            icon: Icons.auto_awesome_rounded,
                            accent: _cyan,
                            eyebrow: 'STEP 2 OF 3',
                            title: 'How Playvia works',
                            body:
                                'Every completed challenge earns XP, updates your progress bar, and keeps your streak alive. Track your weekly momentum right from your personal dashboard.',
                            extra: _buildHowItWorksList(),
                          ),
                          _buildSlide(
                            icon: Icons.flag_rounded,
                            accent: _emerald,
                            eyebrow: 'STEP 3 OF 3',
                            title: 'Choose your learning pace',
                            body:
                                'Pick a goal to start learning today. You can always adjust your pace later inside your dashboard.',
                            extra: _buildGoalSelector(),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(3, (index) {
                              final active = index == _currentPage;
                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                margin: const EdgeInsets.symmetric(horizontal: 4),
                                height: 7,
                                width: active ? 26 : 7,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(99),
                                  color: active ? const Color(0xFF67E8F9) : Colors.white.withValues(alpha: 0.2),
                                ),
                              );
                            }),
                          ),
                          const SizedBox(height: 22),
                          Row(
                            children: [
                              if (_currentPage > 0) ...[
                                OutlinedButton(
                                  onPressed: () => _pageController.previousPage(
                                    duration: const Duration(milliseconds: 300),
                                    curve: Curves.easeOutCubic,
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: _text,
                                    side: const BorderSide(color: _border),
                                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                                    shape: const StadiumBorder(),
                                  ),
                                  child: const Text('Back'),
                                ),
                                const SizedBox(width: 12),
                              ],
                              Expanded(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(999),
                                    gradient: const LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFF6366F1), _cyan]),
                                    boxShadow: [
                                      BoxShadow(
                                        color: _violet.withValues(alpha: 0.45),
                                        blurRadius: 24,
                                        offset: const Offset(0, 8),
                                      ),
                                    ],
                                  ),
                                  child: ElevatedButton.icon(
                                    onPressed: _nextPage,
                                    icon: Icon(
                                      _currentPage == 2 ? Icons.play_arrow_rounded : Icons.arrow_forward_rounded,
                                      size: 20,
                                    ),
                                    label: Text(
                                      _currentPage == 2 ? 'Start Learning' : 'Next',
                                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.transparent,
                                      shadowColor: Colors.transparent,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(vertical: 15),
                                      shape: const StadiumBorder(),
                                    ),
                                  ),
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
          ),
        ],
      ),
    );
  }

  Widget _buildSlide({
    required IconData icon,
    required Color accent,
    required String eyebrow,
    required String title,
    required String body,
    required Widget extra,
  }) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Column(
        children: [
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              color: accent.withValues(alpha: 0.16),
              border: Border.all(color: accent.withValues(alpha: 0.4)),
            ),
            child: Icon(icon, color: accent, size: 42),
          ),
          const SizedBox(height: 28),
          Text(
            eyebrow,
            style: const TextStyle(
              color: Color(0xFF67E8F9),
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(color: _text, fontSize: 29, fontWeight: FontWeight.w800, letterSpacing: -0.7),
          ),
          const SizedBox(height: 12),
          Text(
            body,
            textAlign: TextAlign.center,
            style: const TextStyle(color: _muted, fontSize: 15, height: 1.6),
          ),
          const SizedBox(height: 28),
          extra,
        ],
      ),
    );
  }

  Widget _buildPreviewPills(List<String> items) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 10,
      runSpacing: 10,
      children: items
          .map(
            (label) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: _surface,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: _border),
              ),
              child: Text(label, style: const TextStyle(color: _text, fontSize: 13, fontWeight: FontWeight.w600)),
            ),
          )
          .toList(),
    );
  }

  Widget _buildHowItWorksList() {
    const items = [
      ('1', 'Pick a challenge', 'Choose bite-sized tasks tailored to your level.'),
      ('2', 'Earn XP & badges', 'Watch your total points and progress grow instantly.'),
      ('3', 'Keep your streak', 'Check in daily to build lasting momentum.'),
    ];
    return Column(
      children: items
          .map(
            (item) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _border),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: _cyan.withValues(alpha: 0.2),
                    child: Text(
                      item.$1,
                      style: const TextStyle(color: Color(0xFF67E8F9), fontWeight: FontWeight.w800, fontSize: 13),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.$2, style: const TextStyle(color: _text, fontWeight: FontWeight.w700, fontSize: 14)),
                        Text(item.$3, style: const TextStyle(color: _muted, fontSize: 12.5)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildGoalSelector() {
    const goals = [
      ('10 min / day', 'Casual — build a steady habit'),
      ('25 min / day', 'Regular — faster XP & streak growth'),
      ('45 min / day', 'Focused — master challenges quickly'),
    ];
    return Column(
      children: goals.map((goal) {
        final selected = _selectedGoal == goal.$1;
        return GestureDetector(
          onTap: () => setState(() => _selectedGoal = goal.$1),
          child: Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: selected ? _violet.withValues(alpha: 0.22) : _surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: selected ? const Color(0xFF8B5CF6) : _border),
            ),
            child: Row(
              children: [
                Icon(
                  selected ? Icons.check_circle_rounded : Icons.circle_outlined,
                  color: selected ? const Color(0xFF67E8F9) : _muted,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(goal.$1, style: const TextStyle(color: _text, fontWeight: FontWeight.w700, fontSize: 15)),
                      Text(goal.$2, style: const TextStyle(color: _muted, fontSize: 12.5)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
