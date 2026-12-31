import 'package:material_ui/material_ui.dart';

class _CommunityPost {
  _CommunityPost({
    required this.author,
    required this.room,
    required this.content,
    required this.timeAgo,
    this.likes = 0,
    this.liked = false,
    List<String>? comments,
  }) : comments = comments ?? [];

  final String author;
  final String room;
  final String content;
  final String timeAgo;
  int likes;
  bool liked;
  final List<String> comments;
}

class _UserQuiz {
  _UserQuiz({
    required this.author,
    required this.question,
    required this.options,
    required this.correctIndex,
    this.attempts = 0,
  });

  final String author;
  final String question;
  final List<String> options;
  final int correctIndex;
  int attempts;
}

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key, required this.userName});

  final String userName;

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  static const _bg = Color(0xFF07080D);
  static const _surface = Color(0xFF10121C);
  static const _border = Color(0x18FFFFFF);
  static const _text = Color(0xFFF5F7FF);
  static const _muted = Color(0xFF9AA3BA);
  static const _violet = Color(0xFF7C3AED);
  static const _cyan = Color(0xFF06B6D4);
  static const _emerald = Color(0xFF10B981);
  static const _pink = Color(0xFFEC4899);

  final List<_CommunityPost> _posts = [
    _CommunityPost(
      author: 'Maya Patel',
      room: 'Democracy',
      content: 'Just attended my first local town hall! Seeing participatory budgeting in action was inspiring.',
      timeAgo: '1h ago',
      likes: 18,
      comments: ['Arjun: That sounds awesome—what project won?', 'Sofia: Thanks for sharing!'],
    ),
    _CommunityPost(
      author: 'Arjun Nair',
      room: 'Awareness',
      content: 'Quick reminder to check official sources before forwarding local flood or power-outage alerts.',
      timeAgo: '3h ago',
      likes: 24,
      comments: ['Liam: Great tip, saved our group chat yesterday.'],
    ),
  ];

  final List<_UserQuiz> _userQuizzes = [
    _UserQuiz(
      author: 'Sofia Chen',
      question: 'Which civic tool lets citizens request public government records?',
      options: ['Freedom of Information (FOI) request', 'A parking ticket', 'A store receipt'],
      correctIndex: 0,
      attempts: 14,
    ),
    _UserQuiz(
      author: 'Liam Brooks',
      question: 'What is the best first step when you spot a broken street light?',
      options: ['Ignore it', 'Report it via the official city portal with location', 'Post without details'],
      correctIndex: 1,
      attempts: 9,
    ),
  ];

  void _newPostDialog() {
    final ctrl = TextEditingController();
    var room = 'Democracy';
    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          backgroundColor: _surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: _border),
          ),
          title: const Text('New Discussion Post', style: TextStyle(color: _text, fontWeight: FontWeight.w800)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                spacing: 6,
                children: ['Democracy', 'Rights', 'Services', 'Awareness']
                    .map(
                      (r) => ChoiceChip(
                        label: Text(r),
                        selected: room == r,
                        onSelected: (_) => setLocal(() => room = r),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: ctrl,
                maxLines: 3,
                style: const TextStyle(color: _text),
                decoration: const InputDecoration(hintText: 'Share a civic idea or question...'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel', style: TextStyle(color: _muted))),
            ElevatedButton(
              onPressed: () {
                final text = ctrl.text.trim();
                if (text.isNotEmpty) {
                  setState(() {
                    _posts.insert(
                      0,
                      _CommunityPost(author: widget.userName, room: room, content: text, timeAgo: 'Just now'),
                    );
                  });
                }
                Navigator.of(ctx).pop();
              },
              child: const Text('Post'),
            ),
          ],
        ),
      ),
    );
  }

  void _addCommentDialog(_CommunityPost post) {
    final ctrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: _border),
        ),
        title: const Text('Add Comment', style: TextStyle(color: _text, fontWeight: FontWeight.w800)),
        content: TextField(
          controller: ctrl,
          style: const TextStyle(color: _text),
          decoration: const InputDecoration(hintText: 'Write a reply...'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel', style: TextStyle(color: _muted))),
          ElevatedButton(
            onPressed: () {
              final text = ctrl.text.trim();
              if (text.isNotEmpty) {
                setState(() => post.comments.add('${widget.userName.split(' ').first}: $text'));
              }
              Navigator.of(ctx).pop();
            },
            child: const Text('Reply'),
          ),
        ],
      ),
    );
  }

  void _submitQuizDialog() {
    final qCtrl = TextEditingController();
    final o1 = TextEditingController();
    final o2 = TextEditingController();
    final o3 = TextEditingController();
    var correct = 0;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          backgroundColor: _surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: _border),
          ),
          title: const Text('Submit Community Quiz', style: TextStyle(color: _text, fontWeight: FontWeight.w800)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: qCtrl, style: const TextStyle(color: _text), decoration: const InputDecoration(hintText: 'Quiz question')),
                const SizedBox(height: 8),
                TextField(controller: o1, style: const TextStyle(color: _text), decoration: const InputDecoration(hintText: 'Option 1')),
                const SizedBox(height: 8),
                TextField(controller: o2, style: const TextStyle(color: _text), decoration: const InputDecoration(hintText: 'Option 2')),
                const SizedBox(height: 8),
                TextField(controller: o3, style: const TextStyle(color: _text), decoration: const InputDecoration(hintText: 'Option 3')),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  children: List.generate(
                    3,
                    (i) => ChoiceChip(
                      label: Text('Answer ${i + 1}'),
                      selected: correct == i,
                      onSelected: (_) => setLocal(() => correct = i),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel', style: TextStyle(color: _muted))),
            ElevatedButton(
              onPressed: () {
                if (qCtrl.text.trim().isNotEmpty && o1.text.trim().isNotEmpty && o2.text.trim().isNotEmpty && o3.text.trim().isNotEmpty) {
                  setState(() {
                    _userQuizzes.insert(
                      0,
                      _UserQuiz(
                        author: widget.userName,
                        question: qCtrl.text.trim(),
                        options: [o1.text.trim(), o2.text.trim(), o3.text.trim()],
                        correctIndex: correct,
                      ),
                    );
                  });
                }
                Navigator.of(ctx).pop();
              },
              child: const Text('Submit'),
            ),
          ],
        ),
      ),
    );
  }

  void _participateQuiz(_UserQuiz quiz) {
    int? picked;
    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          backgroundColor: _surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: _border),
          ),
          title: Text(quiz.question, style: const TextStyle(color: _text, fontSize: 16.5, fontWeight: FontWeight.w700)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(quiz.options.length, (i) {
              final selected = picked == i;
              final isCorrect = i == quiz.correctIndex;
              Color border = _border;
              if (picked != null) {
                if (isCorrect) border = _emerald;
                else if (selected) border = const Color(0xFFEF4444);
              }
              return GestureDetector(
                onTap: picked == null
                    ? () {
                        setLocal(() => picked = i);
                        setState(() => quiz.attempts++);
                      }
                    : null,
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.03),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: border, width: picked != null && (isCorrect || selected) ? 1.5 : 1),
                  ),
                  child: Text(quiz.options[i], style: const TextStyle(color: _text, fontSize: 14)),
                ),
              );
            }),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Close', style: TextStyle(color: Color(0xFF67E8F9)))),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: _bg,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: const IconThemeData(color: _text),
          title: const Text('Community', style: TextStyle(color: _text, fontWeight: FontWeight.w800)),
          bottom: const TabBar(
            labelColor: Color(0xFF67E8F9),
            unselectedLabelColor: _muted,
            indicatorColor: _cyan,
            tabs: [
              Tab(text: 'Discussion Rooms'),
              Tab(text: 'User Quizzes'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildPostsTab(),
            _buildUserQuizzesTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildPostsTab() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        ElevatedButton.icon(
          onPressed: _newPostDialog,
          icon: const Icon(Icons.add_comment_rounded, size: 18),
          label: const Text('New Post'),
          style: ElevatedButton.styleFrom(backgroundColor: _violet, foregroundColor: Colors.white),
        ),
        const SizedBox(height: 16),
        ..._posts.map(
          (p) => Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: _surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: _violet.withValues(alpha: 0.3),
                      child: Text(p.author[0], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.author, style: const TextStyle(color: _text, fontWeight: FontWeight.w700, fontSize: 14)),
                          Text('${p.room} • ${p.timeAgo}', style: const TextStyle(color: _muted, fontSize: 11.5)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(p.content, style: const TextStyle(color: _text, fontSize: 14, height: 1.45)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    TextButton.icon(
                      onPressed: () => setState(() {
                        p.liked = !p.liked;
                        p.likes += p.liked ? 1 : -1;
                      }),
                      icon: Icon(p.liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          color: p.liked ? _pink : _muted, size: 18),
                      label: Text('${p.likes}', style: TextStyle(color: p.liked ? _pink : _muted)),
                    ),
                    TextButton.icon(
                      onPressed: () => _addCommentDialog(p),
                      icon: const Icon(Icons.chat_bubble_outline_rounded, color: _muted, size: 17),
                      label: Text('${p.comments.length} Comments', style: const TextStyle(color: _muted)),
                    ),
                  ],
                ),
                if (p.comments.isNotEmpty) ...[
                  const Divider(color: _border),
                  ...p.comments.map(
                    (c) => Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(c, style: const TextStyle(color: _muted, fontSize: 12.5)),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUserQuizzesTab() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        ElevatedButton.icon(
          onPressed: _submitQuizDialog,
          icon: const Icon(Icons.add_rounded, size: 18),
          label: const Text('Submit a Quiz Question'),
          style: ElevatedButton.styleFrom(backgroundColor: _cyan, foregroundColor: const Color(0xFF07080D)),
        ),
        const SizedBox(height: 16),
        ..._userQuizzes.map(
          (q) => Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: _surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(q.question, style: const TextStyle(color: _text, fontSize: 15.5, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text('By ${q.author} • ${q.attempts} attempts', style: const TextStyle(color: _muted, fontSize: 12)),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () => _participateQuiz(q),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _violet,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  ),
                  child: const Text('Participate'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
