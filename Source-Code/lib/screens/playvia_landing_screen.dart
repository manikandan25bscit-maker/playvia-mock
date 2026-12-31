import 'package:material_ui/material_ui.dart';

import 'auth_screen.dart';

class PlayviaLandingScreen extends StatefulWidget {
  const PlayviaLandingScreen({super.key});

  @override
  State<PlayviaLandingScreen> createState() => _PlayviaLandingScreenState();
}

class _PlayviaLandingScreenState extends State<PlayviaLandingScreen> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _featuresKey = GlobalKey();
  bool _isScrolled = false;

  static const _bg = Color(0xFF07080D);
  static const _surface = Color(0xFF10121C);
  static const _border = Color(0x18FFFFFF);
  static const _text = Color(0xFFF5F7FF);
  static const _muted = Color(0xFF9AA3BA);
  static const _violet = Color(0xFF7C3AED);
  static const _indigo = Color(0xFF6366F1);
  static const _cyan = Color(0xFF06B6D4);
  static const _emerald = Color(0xFF10B981);

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      final scrolled = _scrollController.offset > 20;
      if (scrolled != _isScrolled) {
        setState(() => _isScrolled = scrolled);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToFeatures() {
    final ctx = _featuresKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 550),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _openGetStartedModal() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const AuthScreen(initialRegister: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 900;
    final isMedium = width >= 620;

    return Scaffold(
      backgroundColor: _bg,
      body: Stack(
        children: [
          // Ambient glows
          Positioned(
            top: -160,
            left: -120,
            child: IgnorePointer(
              child: Container(
                width: 480,
                height: 480,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [_violet.withValues(alpha: 0.28), Colors.transparent],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 160,
            right: -140,
            child: IgnorePointer(
              child: Container(
                width: 420,
                height: 420,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [_cyan.withValues(alpha: 0.2), Colors.transparent],
                  ),
                ),
              ),
            ),
          ),

          // Main scrollable content
          Column(
            children: [
              _buildNavbar(isMedium),
              Expanded(
                child: SingleChildScrollView(
                  controller: _scrollController,
                  child: Column(
                    children: [
                      _buildHero(isWide),
                      _buildStatsStrip(isMedium),
                      _buildIntroSection(isWide),
                      Container(
                        key: _featuresKey,
                        child: _buildFeaturesSection(isWide, isMedium),
                      ),
                      _buildHowItWorksSection(isWide),
                      _buildCtaBanner(),
                      _buildFooter(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNavbar(bool isMedium) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: EdgeInsets.symmetric(horizontal: isMedium ? 40 : 20, vertical: 16),
      decoration: BoxDecoration(
        color: _isScrolled ? _bg.withValues(alpha: 0.88) : Colors.transparent,
        border: Border(
          bottom: BorderSide(color: _isScrolled ? _border : Colors.transparent),
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  gradient: const LinearGradient(colors: [_violet, _cyan]),
                  boxShadow: [
                    BoxShadow(
                      color: _violet.withValues(alpha: 0.45),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 10),
              const Text(
                'playvia',
                style: TextStyle(
                  color: _text,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const Spacer(),
              if (isMedium) ...[
                TextButton(
                  onPressed: _scrollToFeatures,
                  child: const Text('Features', style: TextStyle(color: _muted)),
                ),
                const SizedBox(width: 8),
              ],
              _GradientButton(
                label: 'Get Started',
                compact: true,
                onPressed: _openGetStartedModal,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHero(bool isWide) {
    final copy = Column(
      crossAxisAlignment: isWide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: _violet.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: _violet.withValues(alpha: 0.35)),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(radius: 3.5, backgroundColor: Color(0xFF34D399)),
              SizedBox(width: 8),
              Text(
                'Now Live on iOS, Android & Web',
                style: TextStyle(
                  color: Color(0xFFD8B4FE),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Play more.',
          textAlign: isWide ? TextAlign.left : TextAlign.center,
          style: TextStyle(
            color: _text,
            fontSize: isWide ? 62 : 42,
            height: 1.05,
            fontWeight: FontWeight.w800,
            letterSpacing: -1.6,
          ),
        ),
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Color(0xFFC4B5FD), Color(0xFF67E8F9), Color(0xFF6EE7B7)],
          ).createShader(bounds),
          child: Text(
            'Plan less.',
            textAlign: isWide ? TextAlign.left : TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: isWide ? 62 : 42,
              height: 1.05,
              fontWeight: FontWeight.w800,
              letterSpacing: -1.6,
            ),
          ),
        ),
        const SizedBox(height: 20),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Text(
            'Playvia brings every game night, pickup match, and community tournament into one effortless app. Discover nearby sessions, rally your squad, and jump straight into the action.',
            textAlign: isWide ? TextAlign.left : TextAlign.center,
            style: const TextStyle(color: _muted, fontSize: 16, height: 1.6),
          ),
        ),
        const SizedBox(height: 30),
        Wrap(
          alignment: isWide ? WrapAlignment.start : WrapAlignment.center,
          spacing: 12,
          runSpacing: 12,
          children: [
            _GradientButton(
              label: 'Get Started',
              icon: Icons.arrow_forward_rounded,
              onPressed: _openGetStartedModal,
            ),
            OutlinedButton(
              onPressed: _scrollToFeatures,
              style: OutlinedButton.styleFrom(
                foregroundColor: _text,
                side: const BorderSide(color: Color(0x28FFFFFF)),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                shape: const StadiumBorder(),
              ),
              child: const Text('Explore Features', style: TextStyle(fontWeight: FontWeight.w600)),
            ),
          ],
        ),
        const SizedBox(height: 28),
        Text(
          'Trusted by 50,000+ players organizing games every week.',
          textAlign: isWide ? TextAlign.left : TextAlign.center,
          style: const TextStyle(color: _muted, fontSize: 13),
        ),
      ],
    );

    final preview = _buildPhonePreview();

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isWide ? 40 : 20, vertical: isWide ? 64 : 36),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: isWide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(flex: 11, child: copy),
                    const SizedBox(width: 48),
                    Expanded(flex: 9, child: Center(child: preview)),
                  ],
                )
              : Column(
                  children: [
                    copy,
                    const SizedBox(height: 44),
                    preview,
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildPhonePreview() {
    return Container(
      width: 304,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(38),
        color: Colors.white.withValues(alpha: 0.05),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
        boxShadow: [
          BoxShadow(
            color: _violet.withValues(alpha: 0.25),
            blurRadius: 64,
            offset: const Offset(0, 24),
          ),
        ],
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 28, 18, 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF141726), Color(0xFF0B0D15)],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Good evening', style: TextStyle(color: _muted, fontSize: 11)),
                    Text(
                      "Tonight's Lineup",
                      style: TextStyle(color: _text, fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _emerald.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    'Live',
                    style: TextStyle(color: Color(0xFF34D399), fontSize: 11, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: LinearGradient(
                  colors: [_violet.withValues(alpha: 0.28), _cyan.withValues(alpha: 0.14)],
                ),
                border: Border.all(color: _violet.withValues(alpha: 0.35)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: _violet.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          '5v5 Futsal',
                          style: TextStyle(color: Color(0xFFDDD6FE), fontSize: 10, fontWeight: FontWeight.w700),
                        ),
                      ),
                      const Text('7:30 PM', style: TextStyle(color: _muted, fontSize: 11, fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Sunset Arena — Court B',
                    style: TextStyle(color: _text, fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    '8/10 players joined • 2 spots left',
                    style: TextStyle(color: _muted, fontSize: 11),
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton(
                      onPressed: _openGetStartedModal,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF0B0D15),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: const StadiumBorder(),
                      ),
                      child: const Text('Join Match', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.045),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _border),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Board Games • 9:00 PM', style: TextStyle(color: Color(0xFF67E8F9), fontSize: 10, fontWeight: FontWeight.w700)),
                  SizedBox(height: 4),
                  Text('Strategy Night @ Hive', style: TextStyle(color: _text, fontSize: 13, fontWeight: FontWeight.w700)),
                  Text('4/6 seats open • Downtown', style: TextStyle(color: _muted, fontSize: 11)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Row(
              children: [
                Expanded(child: _MiniStat(value: '14', label: 'Day Streak')),
                SizedBox(width: 10),
                Expanded(child: _MiniStat(value: '92%', label: 'Show-up Rate')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsStrip(bool isMedium) {
    const stats = [
      ('50K+', 'Active Players'),
      ('1,200+', 'Verified Venues'),
      ('4.9/5', 'Average Rating'),
      ('24/7', 'Live Lobbies'),
    ];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.02),
        border: const Border.symmetric(horizontal: BorderSide(color: _border)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Wrap(
            alignment: WrapAlignment.spaceEvenly,
            spacing: isMedium ? 48 : 28,
            runSpacing: 20,
            children: stats
                .map(
                  (s) => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        s.$1,
                        style: const TextStyle(color: _text, fontSize: 28, fontWeight: FontWeight.w800),
                      ),
                      Text(s.$2, style: const TextStyle(color: _muted, fontSize: 13)),
                    ],
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildIntroSection(bool isWide) {
    const bullets = [
      'Real-time availability across sports, esports, and tabletop clubs',
      'Smart reminders & instant waitlist fills so games never get canceled',
      'Built-in fair skill matching for competitive and casual players alike',
    ];
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isWide ? 40 : 20, vertical: 64),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Container(
            padding: EdgeInsets.all(isWide ? 44 : 26),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.035),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: _border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'MEET PLAYVIA',
                  style: TextStyle(
                    color: Color(0xFF67E8F9),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.6,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Your entire social play life, beautifully organized.',
                  style: TextStyle(
                    color: _text,
                    fontSize: isWide ? 34 : 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.8,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'No more endless group chats, flaky RSVPs, or scrambling for a spare player at the last minute. Playvia turns messy plans into effortless experiences.',
                  style: TextStyle(color: _muted, fontSize: 15, height: 1.6),
                ),
                const SizedBox(height: 24),
                ...bullets.map(
                  (text) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.check_circle_rounded, color: Color(0xFF34D399), size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(text, style: const TextStyle(color: Color(0xFFE2E8F0), fontSize: 14.5)),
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

  Widget _buildFeaturesSection(bool isWide, bool isMedium) {
    const features = [
      (Icons.search_rounded, _violet, 'Instant Discovery', 'Browse live matches, pickup sessions, and open lobbies around you filtered by distance and skill.'),
      (Icons.groups_rounded, _cyan, 'Smart Squad Matching', 'Invite your regular crew or automatically fill open spots with reliable players.'),
      (Icons.calendar_today_rounded, _emerald, 'One-Tap Scheduling', 'Create events, lock in RSVPs, split venue costs, and sync straight to your calendar.'),
      (Icons.star_rounded, Color(0xFFF59E0B), 'Streaks & Rewards', 'Earn XP, unlock badges, track your personal stats, and climb friendly leaderboards.'),
      (Icons.chat_bubble_outline_rounded, Color(0xFFEC4899), 'Built-In Group Chat', 'Coordinate jerseys, share highlights, and drop post-game polls for every match.'),
      (Icons.verified_user_rounded, Color(0xFF3B82F6), 'Verified & Safe', 'Player reliability scores, verified venues, and privacy-first controls keep sessions welcoming.'),
    ];

    final columns = isWide ? 3 : (isMedium ? 2 : 1);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isWide ? 40 : 20, vertical: 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Column(
            children: [
              const Text(
                'FEATURE HIGHLIGHTS',
                style: TextStyle(color: Color(0xFF67E8F9), fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.6),
              ),
              const SizedBox(height: 10),
              Text(
                'Everything you need to keep the game moving.',
                textAlign: TextAlign.center,
                style: TextStyle(color: _text, fontSize: isWide ? 36 : 26, fontWeight: FontWeight.w800, letterSpacing: -0.8),
              ),
              const SizedBox(height: 36),
              LayoutBuilder(
                builder: (context, constraints) {
                  const spacing = 18.0;
                  final cardWidth = (constraints.maxWidth - spacing * (columns - 1)) / columns;
                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: features
                        .map(
                          (f) => SizedBox(
                            width: cardWidth,
                            child: Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.035),
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(color: _border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: f.$2.withValues(alpha: 0.18),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(f.$1, color: f.$2, size: 22),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    f.$3,
                                    style: const TextStyle(color: _text, fontSize: 17, fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(f.$4, style: const TextStyle(color: _muted, fontSize: 13.5, height: 1.5)),
                                ],
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHowItWorksSection(bool isWide) {
    const steps = [
      ('01', 'Pick Your Play', "Choose your favorite sports, games, or clubs and tell Playvia when you're free."),
      ('02', 'Gather Your Crew', 'Join an open lobby nearby or invite friends with a single shareable link.'),
      ('03', 'Show Up & Level Up', 'Play your match, log the score, keep your streak alive, and book the rematch.'),
    ];
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isWide ? 40 : 20, vertical: 64),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Column(
            children: [
              const Text(
                'HOW IT WORKS',
                style: TextStyle(color: Color(0xFF67E8F9), fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.6),
              ),
              const SizedBox(height: 10),
              Text(
                'From idea to kick-off in under a minute.',
                textAlign: TextAlign.center,
                style: TextStyle(color: _text, fontSize: isWide ? 34 : 26, fontWeight: FontWeight.w800, letterSpacing: -0.8),
              ),
              const SizedBox(height: 32),
              isWide
                  ? Row(
                      children: steps
                          .map(
                            (s) => Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                child: _StepCard(num: s.$1, title: s.$2, body: s.$3),
                              ),
                            ),
                          )
                          .toList(),
                    )
                  : Column(
                      children: steps
                          .map(
                            (s) => Padding(
                              padding: const EdgeInsets.only(bottom: 14),
                              child: _StepCard(num: s.$1, title: s.$2, body: s.$3),
                            ),
                          )
                          .toList(),
                    ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCtaBanner() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 56),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [_violet.withValues(alpha: 0.34), _surface, _cyan.withValues(alpha: 0.22)],
              ),
            ),
            child: Column(
              children: [
                const Text(
                  'READY TO PLAY?',
                  style: TextStyle(color: Color(0xFF67E8F9), fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.6),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Make your next game happen tonight.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: _text, fontSize: 34, fontWeight: FontWeight.w800, letterSpacing: -0.9),
                ),
                const SizedBox(height: 12),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: const Text(
                    'Join thousands of players discovering, organizing, and winning together on Playvia. Free to start—always.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: _muted, fontSize: 15, height: 1.6),
                  ),
                ),
                const SizedBox(height: 28),
                _GradientButton(
                  label: 'Get Started Free',
                  icon: Icons.arrow_forward_rounded,
                  large: true,
                  onPressed: _openGetStartedModal,
                ),
                const SizedBox(height: 14),
                const Text(
                  'No credit card required • Set up in 30 seconds',
                  style: TextStyle(color: _muted, fontSize: 12.5),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      margin: const EdgeInsets.only(top: 40),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: _border))),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('playvia', style: TextStyle(color: _text, fontSize: 16, fontWeight: FontWeight.w800)),
              Text('© 2026 Playvia. All rights reserved.', style: TextStyle(color: _muted, fontSize: 12.5)),
            ],
          ),
        ),
      ),
    );
  }
}

class _GradientButton extends StatelessWidget {
  const _GradientButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.compact = false,
    this.large = false,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final bool compact;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final horizontal = compact ? 18.0 : (large ? 34.0 : 26.0);
    final vertical = compact ? 10.0 : (large ? 18.0 : 15.0);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        gradient: const LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFF6366F1), Color(0xFF06B6D4)]),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7C3AED).withValues(alpha: 0.45),
            blurRadius: 28,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(horizontal: horizontal, vertical: vertical),
          shape: const StadiumBorder(),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: compact ? 13.5 : (large ? 16 : 15),
              ),
            ),
            if (icon != null) ...[
              const SizedBox(width: 8),
              Icon(icon, size: large ? 20 : 18),
            ],
          ],
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x18FFFFFF)),
      ),
      child: Column(
        children: [
          Text(value, style: const TextStyle(color: Color(0xFFF5F7FF), fontSize: 18, fontWeight: FontWeight.w800)),
          Text(label, style: const TextStyle(color: Color(0xFF9AA3BA), fontSize: 10.5)),
        ],
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({required this.num, required this.title, required this.body});
  final String num;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0x18FFFFFF)),
        color: Colors.white.withValues(alpha: 0.025),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            num,
            style: const TextStyle(color: Color(0xFFA78BFA), fontSize: 28, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(color: Color(0xFFF5F7FF), fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(body, style: const TextStyle(color: Color(0xFF9AA3BA), fontSize: 13.5, height: 1.5)),
        ],
      ),
    );
  }
}

class _GetStartedDialog extends StatefulWidget {
  const _GetStartedDialog();

  @override
  State<_GetStartedDialog> createState() => _GetStartedDialogState();
}

class _GetStartedDialogState extends State<_GetStartedDialog> {
  final _emailController = TextEditingController();
  String _interest = 'Sports';
  bool _submitted = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const interests = ['Sports', 'Gaming', 'Tabletop', 'All'];
    return Dialog(
      backgroundColor: const Color(0xFF10121C),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: Color(0x28FFFFFF)),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: _submitted
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircleAvatar(
                      radius: 28,
                      backgroundColor: Color(0x3310B981),
                      child: Icon(Icons.check_rounded, color: Color(0xFF34D399), size: 32),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      "You're in!",
                      style: TextStyle(color: Color(0xFFF5F7FF), fontSize: 22, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'We sent your Playvia invite to ${_emailController.text.trim()} with curated $_interest sessions ready to join.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Color(0xFF9AA3BA), fontSize: 14),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: _GradientButton(
                        label: 'Done',
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'WELCOME TO PLAYVIA',
                          style: TextStyle(color: Color(0xFF67E8F9), fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.4),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close_rounded, color: Color(0xFF9AA3BA), size: 20),
                        ),
                      ],
                    ),
                    const Text(
                      'Claim your player profile',
                      style: TextStyle(color: Color(0xFFF5F7FF), fontSize: 22, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Enter your email and pick what you love to play to get started instantly.',
                      style: TextStyle(color: Color(0xFF9AA3BA), fontSize: 13.5),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      style: const TextStyle(color: Color(0xFFF5F7FF)),
                      decoration: InputDecoration(
                        hintText: 'you@example.com',
                        hintStyle: const TextStyle(color: Color(0xFF64748B)),
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.04),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0x28FFFFFF)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0x28FFFFFF)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Favorite way to play',
                      style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 12.5, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: interests
                          .map(
                            (item) => ChoiceChip(
                              label: Text(item),
                              selected: _interest == item,
                              onSelected: (_) => setState(() => _interest = item),
                              selectedColor: const Color(0xFF7C3AED).withValues(alpha: 0.35),
                              backgroundColor: Colors.white.withValues(alpha: 0.05),
                              labelStyle: TextStyle(
                                color: _interest == item ? Colors.white : const Color(0xFF9AA3BA),
                                fontWeight: FontWeight.w600,
                              ),
                              side: BorderSide(
                                color: _interest == item ? const Color(0xFF8B5CF6) : const Color(0x18FFFFFF),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: _GradientButton(
                        label: 'Continue to Playvia',
                        onPressed: () {
                          if (_emailController.text.trim().isEmpty) return;
                          setState(() => _submitted = true);
                        },
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
