import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleController extends ChangeNotifier {
  LocaleController._();

  static final LocaleController instance = LocaleController._();
  static const _prefKey = 'playvia_locale_v1';

  String _code = 'en'; // 'en' or 'ta'
  String get code => _code;
  bool get isTamil => _code == 'ta';
  String get label => isTamil ? 'தமிழ்' : 'EN';

  static const Map<String, Map<String, String>> _strings = {
    'en': {
      'sign_out': 'Sign Out',
      'analytics': 'Analytics',
      'alerts': 'Alerts',
      'for_you': 'For You',
      'battle': 'Battle',
      'rewards': 'Rewards',
      'ranks': 'Ranks',
      'ai_tutor': 'AI Tutor',
      'library': 'Library',
      'scenarios': 'Scenarios',
      'daily': 'Daily',
      'challenges': 'Challenges',
      'quiz': 'Quiz',
      'profile': 'Profile',
      'total_points': 'Total Points (XP)',
      'completed_challenges': 'Completed Challenges',
      'overall_progress': 'Overall Progress',
      'active_streak': 'Active Streak',
      'daily_activity': 'Daily Activity',
    },
    'ta': {
      'sign_out': 'வெளியேறு',
      'analytics': 'பகுப்பாய்வு',
      'alerts': 'அறிவிப்புகள்',
      'for_you': 'உங்களுக்காக',
      'battle': 'போட்டி',
      'rewards': 'பரிசுகள்',
      'ranks': 'தரவரிசை',
      'ai_tutor': 'AI ஆசிரியர்',
      'library': 'நூலகம்',
      'scenarios': 'சூழ்நிலைகள்',
      'daily': 'தினசரி',
      'challenges': 'சவால்கள்',
      'quiz': 'வினாடி வினா',
      'profile': 'சுயவிவரம்',
      'total_points': 'மொத்த புள்ளிகள் (XP)',
      'completed_challenges': 'முடித்த சவால்கள்',
      'overall_progress': 'மொத்த முன்னேற்றம்',
      'active_streak': 'தொடர் நாட்கள்',
      'daily_activity': 'தினசரி செயல்பாடு',
    },
  };

  String tr(String key) => _strings[_code]?[key] ?? _strings['en']?[key] ?? key;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefKey);
    if (saved == 'ta' || saved == 'en') {
      _code = saved!;
      notifyListeners();
    }
  }

  Future<void> setLanguage(String code) async {
    if (code != 'en' && code != 'ta') return;
    _code = code;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, _code);
  }

  Future<void> toggleLanguage() => setLanguage(_code == 'en' ? 'ta' : 'en');
}
