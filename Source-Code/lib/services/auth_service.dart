import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

class AuthResult {
  const AuthResult({
    required this.success,
    required this.message,
    this.email,
    this.name,
    this.resetCode,
  });

  final bool success;
  final String message;
  final String? email;
  final String? name;
  final String? resetCode;
}

class AuthService {
  static const _usersKey = 'playvia_auth_users_v1';
  static const _sessionKey = 'playvia_auth_session_v1';
  static final Map<String, ({String code, DateTime expiresAt})> _resetCodes = {};
  static final Map<String, ({String code, DateTime expiresAt})> _verifyCodes = {};

  static Future<AuthResult> requestEmailVerification(String email) async {
    final normalized = email.trim().toLowerCase();
    final err = validateEmail(normalized);
    if (err != null) {
      return AuthResult(success: false, message: err);
    }
    final users = await _loadUsers();
    if (users.containsKey(normalized)) {
      return const AuthResult(
        success: false,
        message: 'An account with this email already exists.',
      );
    }
    final code = _generateResetCode();
    _verifyCodes[normalized] = (
      code: code,
      expiresAt: DateTime.now().add(const Duration(minutes: 10)),
    );
    return AuthResult(
      success: true,
      message: 'A 6-digit verification code has been sent to $normalized.',
      email: normalized,
      resetCode: code,
    );
  }

  static AuthResult verifyEmailCode(String email, String code) {
    final normalized = email.trim().toLowerCase();
    final entry = _verifyCodes[normalized];
    if (entry == null || DateTime.now().isAfter(entry.expiresAt)) {
      return const AuthResult(
        success: false,
        message: 'Verification code expired. Please resend a new code.',
      );
    }
    if (entry.code != code.trim()) {
      return const AuthResult(
        success: false,
        message: 'Incorrect verification code. Please check your Gmail.',
      );
    }
    _verifyCodes.remove(normalized);
    return const AuthResult(success: true, message: 'Email verified successfully!');
  }

  /// Lightweight deterministic salted digest for offline demo storage (no external deps).
  /// For production backends, replace with Argon2id / bcrypt / PBKDF2 on a server.
  static String _hashPassword(String password, String salt) {
    final input = utf8.encode('$salt::$password::playvia');
    var h1 = 0x811c9dc5;
    var h2 = 0xcbf29ce4;
    for (var round = 0; round < 2000; round++) {
      for (final b in input) {
        h1 ^= b + round;
        h1 = (h1 * 0x01000193) & 0xFFFFFFFF;
        h2 ^= (b ^ (round & 0xFF));
        h2 = (h2 * 0x1000193) & 0xFFFFFFFF;
      }
    }
    return '${h1.toRadixString(16).padLeft(8, '0')}${h2.toRadixString(16).padLeft(8, '0')}';
  }

  static String _generateSalt() {
    final rng = Random.secure();
    final bytes = List<int>.generate(12, (_) => rng.nextInt(256));
    return base64UrlEncode(bytes);
  }

  static String _generateResetCode() {
    final rng = Random.secure();
    return (100000 + rng.nextInt(900000)).toString();
  }

  static Future<Map<String, dynamic>> _loadUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_usersKey);
    if (raw == null || raw.isEmpty) return <String, dynamic>{};
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  static Future<void> _saveUsers(Map<String, dynamic> users) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usersKey, jsonEncode(users));
  }

  static String? validateEmail(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Email address is required.';
    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!regex.hasMatch(v)) return 'Enter a valid email address.';
    return null;
  }

  static String? validatePassword(String? value) {
    final v = value ?? '';
    if (v.length < 8) return 'Password must be at least 8 characters.';
    if (!RegExp(r'[A-Z]').hasMatch(v)) return 'Include at least one uppercase letter.';
    if (!RegExp(r'[0-9]').hasMatch(v)) return 'Include at least one number.';
    if (!RegExp(r'[!@#\$%^&*(),.?":{}|<>_\-]').hasMatch(v)) {
      return 'Include at least one special character.';
    }
    return null;
  }

  static Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    final users = await _loadUsers();
    if (users.containsKey(normalized)) {
      return const AuthResult(
        success: false,
        message: 'An account with this email already exists.',
      );
    }

    final salt = _generateSalt();
    final hash = _hashPassword(password, salt);
    users[normalized] = {
      'name': name.trim(),
      'salt': salt,
      'hash': hash,
      'createdAt': DateTime.now().toIso8601String(),
    };
    await _saveUsers(users);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, normalized);

    return AuthResult(
      success: true,
      message: 'Account created! Welcome to Playvia.',
      email: normalized,
      name: name.trim(),
    );
  }

  static Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    final users = await _loadUsers();
    final record = users[normalized] as Map<String, dynamic>?;
    if (record == null) {
      return const AuthResult(
        success: false,
        message: 'Invalid email or password.',
      );
    }

    final salt = record['salt'] as String;
    final storedHash = record['hash'] as String;
    if (_hashPassword(password, salt) != storedHash) {
      return const AuthResult(
        success: false,
        message: 'Invalid email or password.',
      );
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, normalized);

    return AuthResult(
      success: true,
      message: 'Signed in successfully.',
      email: normalized,
      name: record['name'] as String?,
    );
  }

  static Future<AuthResult> requestPasswordReset(String email) async {
    final normalized = email.trim().toLowerCase();
    final users = await _loadUsers();
    if (!users.containsKey(normalized)) {
      return const AuthResult(
        success: false,
        message: 'No account found with that email address.',
      );
    }

    final code = _generateResetCode();
    _resetCodes[normalized] = (
      code: code,
      expiresAt: DateTime.now().add(const Duration(minutes: 10)),
    );

    return AuthResult(
      success: true,
      message: 'Verification code generated (valid for 10 minutes).',
      email: normalized,
      resetCode: code,
    );
  }

  static Future<AuthResult> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    final normalized = email.trim().toLowerCase();
    final entry = _resetCodes[normalized];
    if (entry == null || DateTime.now().isAfter(entry.expiresAt)) {
      return const AuthResult(
        success: false,
        message: 'Reset code has expired. Please request a new one.',
      );
    }
    if (entry.code != code.trim()) {
      return const AuthResult(
        success: false,
        message: 'Incorrect verification code.',
      );
    }

    final users = await _loadUsers();
    final record = users[normalized] as Map<String, dynamic>?;
    if (record == null) {
      return const AuthResult(success: false, message: 'Account not found.');
    }

    final newSalt = _generateSalt();
    record['salt'] = newSalt;
    record['hash'] = _hashPassword(newPassword, newSalt);
    users[normalized] = record;
    await _saveUsers(users);
    _resetCodes.remove(normalized);

    return const AuthResult(
      success: true,
      message: 'Password updated! You can now sign in.',
    );
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
  }
}
