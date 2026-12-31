import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Structured local database layer for Playvia storing:
/// - user accounts
/// - quiz questions
/// - scores & match history
/// - achievements
/// - learning progress
///
/// Backed by SharedPreferences JSON collections so it runs offline with zero
/// extra native dependencies. Swap [_readTable]/[_writeTable] with SQLite,
/// Supabase, or Firestore when connecting a production backend.
class PlayviaDatabase {
  PlayviaDatabase._();

  static final PlayviaDatabase instance = PlayviaDatabase._();

  static const _schemaVersionKey = 'playvia_db_schema_v1';
  static const _usersTable = 'playvia_db_users';
  static const _questionsTable = 'playvia_db_questions';
  static const _scoresTable = 'playvia_db_scores';
  static const _achievementsTable = 'playvia_db_achievements';
  static const _progressTable = 'playvia_db_progress';

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey(_schemaVersionKey)) {
      await prefs.setInt(_schemaVersionKey, 1);
      await _seedDefaultQuestions();
    }
  }

  Future<List<Map<String, dynamic>>> _readTable(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return <Map<String, dynamic>>[];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<void> _writeTable(String key, List<Map<String, dynamic>> rows) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(rows));
  }

  // ---- User Accounts ----
  Future<void> upsertUser({
    required String email,
    required String name,
    required String passwordHash,
    required String salt,
  }) async {
    final rows = await _readTable(_usersTable);
    final normalized = email.trim().toLowerCase();
    rows.removeWhere((r) => r['email'] == normalized);
    rows.add({
      'email': normalized,
      'name': name.trim(),
      'passwordHash': passwordHash,
      'salt': salt,
      'updatedAt': DateTime.now().toIso8601String(),
    });
    await _writeTable(_usersTable, rows);
  }

  Future<Map<String, dynamic>?> getUserByEmail(String email) async {
    final rows = await _readTable(_usersTable);
    final normalized = email.trim().toLowerCase();
    for (final row in rows) {
      if (row['email'] == normalized) return row;
    }
    return null;
  }

  // ---- Quiz Questions ----
  Future<void> _seedDefaultQuestions() async {
    await _writeTable(_questionsTable, [
      {
        'id': 'q1',
        'difficulty': 'easy',
        'topic': 'Democracy',
        'question': 'What is the primary purpose of voting in an election?',
        'options': ['To pay taxes', 'To choose representatives', 'To print money', 'To apply for a visa'],
        'correctIndex': 1,
      },
      {
        'id': 'q2',
        'difficulty': 'medium',
        'topic': 'Rights',
        'question': 'Which branch of government interprets laws?',
        'options': ['Executive', 'Legislative', 'Judicial', 'Treasury'],
        'correctIndex': 2,
      },
      {
        'id': 'q3',
        'difficulty': 'hard',
        'topic': 'Awareness',
        'question': 'What is the main goal of Freedom of Information (FOI) laws?',
        'options': ['Restrict journalism', 'Enable public access to government records', 'Hide court logs', 'End libraries'],
        'correctIndex': 1,
      },
    ]);
  }

  Future<List<Map<String, dynamic>>> getQuestions({String? difficulty}) async {
    final rows = await _readTable(_questionsTable);
    if (difficulty == null) return rows;
    return rows.where((r) => r['difficulty'] == difficulty).toList();
  }

  // ---- Scores ----
  Future<void> recordScore({
    required String email,
    required String activity,
    required int score,
    required int xpEarned,
  }) async {
    final rows = await _readTable(_scoresTable);
    rows.add({
      'email': email.trim().toLowerCase(),
      'activity': activity,
      'score': score,
      'xpEarned': xpEarned,
      'recordedAt': DateTime.now().toIso8601String(),
    });
    await _writeTable(_scoresTable, rows);
  }

  Future<List<Map<String, dynamic>>> getScoresForUser(String email) async {
    final rows = await _readTable(_scoresTable);
    final normalized = email.trim().toLowerCase();
    return rows.where((r) => r['email'] == normalized).toList();
  }

  // ---- Achievements ----
  Future<void> unlockAchievement({
    required String email,
    required String badgeId,
    required String title,
  }) async {
    final rows = await _readTable(_achievementsTable);
    final normalized = email.trim().toLowerCase();
    final exists = rows.any((r) => r['email'] == normalized && r['badgeId'] == badgeId);
    if (exists) return;
    rows.add({
      'email': normalized,
      'badgeId': badgeId,
      'title': title,
      'unlockedAt': DateTime.now().toIso8601String(),
    });
    await _writeTable(_achievementsTable, rows);
  }

  Future<List<Map<String, dynamic>>> getAchievementsForUser(String email) async {
    final rows = await _readTable(_achievementsTable);
    final normalized = email.trim().toLowerCase();
    return rows.where((r) => r['email'] == normalized).toList();
  }

  // ---- Learning Progress ----
  Future<void> saveProgress({
    required String email,
    required String topic,
    required int masteryPercent,
    required int completedCount,
  }) async {
    final rows = await _readTable(_progressTable);
    final normalized = email.trim().toLowerCase();
    rows.removeWhere((r) => r['email'] == normalized && r['topic'] == topic);
    rows.add({
      'email': normalized,
      'topic': topic,
      'masteryPercent': masteryPercent.clamp(0, 100),
      'completedCount': completedCount,
      'updatedAt': DateTime.now().toIso8601String(),
    });
    await _writeTable(_progressTable, rows);
  }

  Future<List<Map<String, dynamic>>> getProgressForUser(String email) async {
    final rows = await _readTable(_progressTable);
    final normalized = email.trim().toLowerCase();
    return rows.where((r) => r['email'] == normalized).toList();
  }
}
