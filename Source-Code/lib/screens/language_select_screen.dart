import 'package:material_ui/material_ui.dart';

import '../services/locale_controller.dart';
import 'dashboard_screen.dart';
import 'onboarding_screen.dart';

class LanguageSelectScreen extends StatefulWidget {
  const LanguageSelectScreen({
    super.key,
    required this.userName,
    required this.userEmail,
    required this.isNewUser,
  });

  final String userName;
  final String userEmail;
  final bool isNewUser;

  @override
  State<LanguageSelectScreen> createState() => _LanguageSelectScreenState();
}

class _LanguageSelectScreenState extends State<LanguageSelectScreen> {
  static const _bg = Color(0xFF07080D);
  static const _surface = Color(0xFF10121C);
  static const _border = Color(0x18FFFFFF);
  static const _text = Color(0xFFF5F7FF);
  static const _muted = Color(0xFF9AA3BA);
  static const _violet = Color(0xFF7C3AED);
  static const _cyan = Color(0xFF06B6D4);

  String _selectedCode = LocaleController.instance.code;

  Future<void> _continue() async {
    await LocaleController.instance.setLanguage(_selectedCode);
    if (!mounted) return;
    final Widget destination = widget.isNewUser
        ? OnboardingScreen(userName: widget.userName, userEmail: widget.userEmail)
        : DashboardScreen(userName: widget.userName, userEmail: widget.userEmail);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => destination),
    );
  }

  @override
  Widget build(BuildContext context) {
    final options = [
      (code: 'en', title: 'English', subtitle: 'Continue in English'),
      (code: 'ta', title: 'தமிழ் (Tamil)', subtitle: 'தமிழில் தொடரவும்'),
    ];

    return Scaffold(
      backgroundColor: _bg,
      body: Stack(
        children: [
          Positioned(
            top: -140,
            left: -120,
            child: IgnorePointer(
              child: Container(
                width: 400,
                height: 400,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [_violet.withValues(alpha: 0.28), Colors.transparent]),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -140,
            right: -120,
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
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Icon(Icons.translate_rounded, color: Color(0xFF67E8F9), size: 48),
                      const SizedBox(height: 18),
                      const Text(
                        'Choose your language',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: _text, fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -0.6),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'உங்கள் மொழியைத் தேர்ந்தெடுக்கவும்',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: _muted, fontSize: 15),
                      ),
                      const SizedBox(height: 28),
                      ...options.map((opt) {
                        final selected = _selectedCode == opt.code;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedCode = opt.code),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: selected ? _violet.withValues(alpha: 0.22) : _surface,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: selected ? const Color(0xFF8B5CF6) : _border,
                                width: selected ? 1.6 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  selected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                                  color: selected ? const Color(0xFF67E8F9) : _muted,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(opt.title, style: const TextStyle(color: _text, fontSize: 17, fontWeight: FontWeight.w700)),
                                      Text(opt.subtitle, style: const TextStyle(color: _muted, fontSize: 13)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 22),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          gradient: const LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFF6366F1), _cyan]),
                        ),
                        child: ElevatedButton(
                          onPressed: _continue,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: const StadiumBorder(),
                          ),
                          child: Text(
                            _selectedCode == 'ta' ? 'தொடரவும்' : 'Continue',
                            style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
