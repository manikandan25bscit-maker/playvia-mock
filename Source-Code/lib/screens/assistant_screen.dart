import 'package:material_ui/material_ui.dart';

class _ChatMessage {
  const _ChatMessage({required this.text, required this.isUser});
  final String text;
  final bool isUser;
}

class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key, required this.userName});

  final String userName;

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  static const _bg = Color(0xFF07080D);
  static const _surface = Color(0xFF10121C);
  static const _border = Color(0x18FFFFFF);
  static const _text = Color(0xFFF5F7FF);
  static const _muted = Color(0xFF9AA3BA);
  static const _violet = Color(0xFF7C3AED);
  static const _cyan = Color(0xFF06B6D4);

  final _inputCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final List<_ChatMessage> _messages = [];
  bool _thinking = false;

  static const _quickPrompts = [
    'Explain separation of powers',
    'What are fundamental rights?',
    'How does voting work?',
    'How to spot misinformation?',
  ];

  @override
  void initState() {
    super.initState();
    final firstName = widget.userName.split(' ').first;
    _messages.add(
      _ChatMessage(
        text:
            'Hi $firstName! I’m your Playvia AI Civic Assistant. Ask me about democracy, fundamental rights, public services, or any civic concept—I’ll tailor my explanation to you.',
        isUser: false,
      ),
    );
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  String _generateReply(String query) {
    final q = query.toLowerCase();
    final firstName = widget.userName.split(' ').first;

    if (q.contains('separation') || q.contains('branch')) {
      return 'Great question, $firstName! Separation of powers divides government into three branches:\n\n'
          '• Legislative — makes the laws.\n'
          '• Executive — carries out and enforces the laws.\n'
          '• Judicial — interprets laws and resolves disputes.\n\n'
          'This creates checks and balances so no single branch holds unchecked authority.';
    }
    if (q.contains('right')) {
      return 'Fundamental rights protect every citizen’s dignity and freedom, $firstName. Core examples include:\n\n'
          '• Equality before the law.\n'
          '• Freedom of expression and peaceful assembly.\n'
          '• Right to seek legal remedies through independent courts.\n\n'
          'Tip: Try the "Understanding Fundamental Rights" lesson in your Learning Library for a quick practice question!';
    }
    if (q.contains('vote') || q.contains('election')) {
      return 'Here’s how voting works in a nutshell, $firstName:\n\n'
          '1. Register on the official electoral roll.\n'
          '2. Verify your polling station and ID requirements.\n'
          '3. Cast your ballot privately (secret ballot).\n'
          '4. Independent officials count and publish results transparently.\n\n'
          'Every vote helps shape local budgets, laws, and community priorities.';
    }
    if (q.contains('misinfo') || q.contains('fake') || q.contains('rumor')) {
      return 'Before sharing a civic alert, $firstName, run this 3-step check:\n\n'
          '• Source: Is it from an official agency or trusted outlet?\n'
          '• Date: Is it current, or an old clip being reshared?\n'
          '• Evidence: Can you confirm it on a second reliable source?\n\n'
          'Pausing 30 seconds protects your whole community from rumors.';
    }
    if (q.contains('budget') || q.contains('service')) {
      return 'Public services and budgets are funded by taxes and guided by community needs, $firstName. '
          'In participatory budgeting, residents propose and vote on projects like park lighting, clean water, or transit upgrades.\n\n'
          'Always save your reference number when submitting requests on official civic portals!';
    }
    return 'Thanks for asking, $firstName! "$query" is an important civic topic. '
        'A good way to explore it is to consider:\n\n'
        '• Which public institution or right is involved?\n'
        '• How can citizens participate or give feedback transparently?\n'
        '• What reliable official sources cover it?\n\n'
        'Ask me about separation of powers, fundamental rights, elections, public services, or spotting misinformation for a detailed breakdown!';
  }

  Future<void> _sendMessage([String? preset]) async {
    final text = (preset ?? _inputCtrl.text).trim();
    if (text.isEmpty || _thinking) return;
    _inputCtrl.clear();

    setState(() {
      _messages.add(_ChatMessage(text: text, isUser: true));
      _thinking = true;
    });
    _scrollToBottom();

    await Future<void>.delayed(const Duration(milliseconds: 550));
    if (!mounted) return;

    setState(() {
      _messages.add(_ChatMessage(text: _generateReply(text), isUser: false));
      _thinking = false;
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOut,
        );
      }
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
        title: const Row(
          children: [
            Icon(Icons.auto_awesome_rounded, color: Color(0xFF67E8F9), size: 20),
            SizedBox(width: 8),
            Text('AI Civic Assistant', style: TextStyle(color: _text, fontWeight: FontWeight.w800)),
          ],
        ),
      ),
      body: Column(
        children: [
          // Quick prompts
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: _quickPrompts
                  .map(
                    (prompt) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ActionChip(
                        label: Text(prompt),
                        backgroundColor: _surface,
                        labelStyle: const TextStyle(color: Color(0xFFDDD6FE), fontSize: 12.5, fontWeight: FontWeight.w600),
                        side: const BorderSide(color: _border),
                        onPressed: () => _sendMessage(prompt),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          // Chat history
          Expanded(
            child: ListView.builder(
              controller: _scrollCtrl,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length + (_thinking ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _messages.length) {
                  return Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: _surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: _border),
                      ),
                      child: const Text('Thinking...', style: TextStyle(color: _muted, fontStyle: FontStyle.italic)),
                    ),
                  );
                }
                final msg = _messages[index];
                return Align(
                  alignment: msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 520),
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: msg.isUser ? null : _surface,
                      gradient: msg.isUser
                          ? const LinearGradient(colors: [_violet, _cyan])
                          : null,
                      borderRadius: BorderRadius.circular(18),
                      border: msg.isUser ? null : Border.all(color: _border),
                    ),
                    child: Text(
                      msg.text,
                      style: const TextStyle(color: _text, fontSize: 14, height: 1.5),
                    ),
                  ),
                );
              },
            ),
          ),
          // Input bar
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
            decoration: const BoxDecoration(
              color: _surface,
              border: Border(top: BorderSide(color: _border)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _inputCtrl,
                    style: const TextStyle(color: _text, fontSize: 14.5),
                    onSubmitted: (_) => _sendMessage(),
                    decoration: InputDecoration(
                      hintText: 'Ask a civic question...',
                      hintStyle: const TextStyle(color: Color(0xFF64748B)),
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.04),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(999),
                        borderSide: const BorderSide(color: _border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(999),
                        borderSide: const BorderSide(color: _border),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton.filled(
                  onPressed: _thinking ? null : () => _sendMessage(),
                  style: IconButton.styleFrom(backgroundColor: _violet, foregroundColor: Colors.white),
                  icon: const Icon(Icons.send_rounded, size: 20),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
