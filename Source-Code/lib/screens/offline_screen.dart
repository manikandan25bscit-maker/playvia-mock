import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'library_screen.dart';
import 'quiz_screen.dart';

class _OfflinePack {
  _OfflinePack({
    required this.id,
    required this.title,
    required this.type,
    required this.sizeMb,
    required this.icon,
    this.downloaded = false,
  });

  final String id;
  final String title;
  final String type; // 'Lesson' or 'Quiz'
  final double sizeMb;
  final IconData icon;
  bool downloaded;
}

class OfflineScreen extends StatefulWidget {
  const OfflineScreen({super.key});

  @override
  State<OfflineScreen> createState() => _OfflineScreenState();
}

class _OfflineScreenState extends State<OfflineScreen> {
  static const _bg = Color(0xFF07080D);
  static const _surface = Color(0xFF10121C);
  static const _border = Color(0x18FFFFFF);
  static const _text = Color(0xFFF5F7FF);
  static const _muted = Color(0xFF9AA3BA);
  static const _violet = Color(0xFF7C3AED);
  static const _cyan = Color(0xFF06B6D4);
  static const _emerald = Color(0xFF10B981);
  static const _prefKey = 'playvia_offline_packs_v1';

  final List<_OfflinePack> _packs = [
    _OfflinePack(id: 'l1', title: 'How Elections Work', type: 'Lesson', sizeMb: 1.4, icon: Icons.how_to_vote_rounded, downloaded: true),
    _OfflinePack(id: 'l2', title: 'Understanding Fundamental Rights', type: 'Lesson', sizeMb: 1.8, icon: Icons.balance_rounded),
    _OfflinePack(id: 'l3', title: 'Accessing Public e-Services', type: 'Lesson', sizeMb: 1.2, icon: Icons.account_balance_rounded),
    _OfflinePack(id: 'q1', title: 'Civic Knowledge Quiz Pack (All Levels)', type: 'Quiz', sizeMb: 0.9, icon: Icons.quiz_rounded, downloaded: true),
    _OfflinePack(id: 'q2', title: 'Misinformation Awareness Drills', type: 'Quiz', sizeMb: 0.7, icon: Icons.verified_user_rounded),
  ];

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefKey);
    if (raw == null || raw.isEmpty) return;
    final ids = (jsonDecode(raw) as List<dynamic>).cast<String>().toSet();
    if (!mounted) return;
    setState(() {
      for (final p in _packs) {
        p.downloaded = ids.contains(p.id);
      }
    });
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final ids = _packs.where((p) => p.downloaded).map((p) => p.id).toList();
    await prefs.setString(_prefKey, jsonEncode(ids));
  }

  Future<void> _toggleDownload(_OfflinePack pack) async {
    setState(() => pack.downloaded = !pack.downloaded);
    await _save();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          pack.downloaded
              ? 'Downloaded "${pack.title}" for offline learning.'
              : 'Removed "${pack.title}" from offline storage.',
        ),
        duration: const Duration(milliseconds: 1500),
      ),
    );
  }

  void _openPack(_OfflinePack pack) {
    final Widget page = pack.type == 'Lesson' ? const LibraryScreen() : const QuizScreen();
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final downloadedCount = _packs.where((p) => p.downloaded).length;
    final totalMb = _packs.where((p) => p.downloaded).fold<double>(0, (sum, p) => sum + p.sizeMb);

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: _text),
        title: const Text('Offline Learning', style: TextStyle(color: _text, fontWeight: FontWeight.w800)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Status summary card
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: _emerald.withValues(alpha: 0.35)),
                    gradient: LinearGradient(
                      colors: [_emerald.withValues(alpha: 0.2), _surface, _cyan.withValues(alpha: 0.14)],
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.offline_pin_rounded, color: Color(0xFF34D399), size: 38),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Ready Without Internet',
                              style: TextStyle(color: _text, fontSize: 18, fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$downloadedCount of ${_packs.length} packs downloaded • ${totalMb.toStringAsFixed(1)} MB used',
                              style: const TextStyle(color: _muted, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                ..._packs.map(
                  (pack) => Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: pack.downloaded ? _emerald.withValues(alpha: 0.35) : _border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: _violet.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(pack.icon, color: const Color(0xFFC4B5FD)),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(pack.title, style: const TextStyle(color: _text, fontWeight: FontWeight.w700, fontSize: 14.5)),
                              Text(
                                '${pack.type} • ${pack.sizeMb.toStringAsFixed(1)} MB',
                                style: const TextStyle(color: _muted, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        if (pack.downloaded) ...[
                          TextButton(
                            onPressed: () => _openPack(pack),
                            child: const Text('Open', style: TextStyle(color: Color(0xFF67E8F9), fontWeight: FontWeight.w700)),
                          ),
                          IconButton(
                            onPressed: () => _toggleDownload(pack),
                            icon: const Icon(Icons.delete_outline_rounded, color: _muted, size: 20),
                            tooltip: 'Remove download',
                          ),
                        ] else
                          ElevatedButton.icon(
                            onPressed: () => _toggleDownload(pack),
                            icon: const Icon(Icons.download_rounded, size: 16),
                            label: const Text('Save'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _violet,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              shape: const StadiumBorder(),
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
