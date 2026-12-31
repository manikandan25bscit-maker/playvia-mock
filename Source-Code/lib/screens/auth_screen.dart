import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import 'dashboard_screen.dart';
import 'onboarding_screen.dart';

enum _AuthMode { login, register, registerVerify, forgotRequest, forgotReset }

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, this.initialRegister = false});

  final bool initialRegister;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  static const _bg = Color(0xFF07080D);
  static const _surface = Color(0xFF10121C);
  static const _border = Color(0x18FFFFFF);
  static const _text = Color(0xFFF5F7FF);
  static const _muted = Color(0xFF9AA3BA);
  static const _violet = Color(0xFF7C3AED);
  static const _cyan = Color(0xFF06B6D4);
  static const _emerald = Color(0xFF10B981);

  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();

  late _AuthMode _mode;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _loading = false;
  String? _statusMessage;
  bool _statusIsError = false;
  String? _demoResetCode;
  String? _demoVerifyCode;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialRegister ? _AuthMode.register : _AuthMode.login;
    _passwordCtrl.addListener(() {
      if (_mode == _AuthMode.register || _mode == _AuthMode.forgotReset) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    _codeCtrl.dispose();
    super.dispose();
  }

  void _switchMode(_AuthMode mode) {
    setState(() {
      _mode = mode;
      _statusMessage = null;
      _statusIsError = false;
      if (mode != _AuthMode.forgotReset) _demoResetCode = null;
      if (mode != _AuthMode.registerVerify) _demoVerifyCode = null;
    });
  }

  double _passwordStrength(String value) {
    if (value.isEmpty) return 0;
    var score = 0;
    if (value.length >= 8) score++;
    if (RegExp(r'[A-Z]').hasMatch(value)) score++;
    if (RegExp(r'[0-9]').hasMatch(value)) score++;
    if (RegExp(r'[!@#\$%^&*(),.?":{}|<>_\-]').hasMatch(value)) score++;
    return score / 4;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _statusMessage = null;
    });

    AuthResult result;
    switch (_mode) {
      case _AuthMode.login:
        result = await AuthService.login(
          email: _emailCtrl.text,
          password: _passwordCtrl.text,
        );
      case _AuthMode.register:
        result = await AuthService.requestEmailVerification(_emailCtrl.text);
      case _AuthMode.registerVerify:
        final verified = AuthService.verifyEmailCode(_emailCtrl.text, _codeCtrl.text);
        if (!verified.success) {
          result = verified;
        } else {
          result = await AuthService.register(
            name: _nameCtrl.text,
            email: _emailCtrl.text,
            password: _passwordCtrl.text,
          );
        }
      case _AuthMode.forgotRequest:
        result = await AuthService.requestPasswordReset(_emailCtrl.text);
      case _AuthMode.forgotReset:
        result = await AuthService.resetPassword(
          email: _emailCtrl.text,
          code: _codeCtrl.text,
          newPassword: _passwordCtrl.text,
        );
    }

    if (!mounted) return;
    setState(() {
      _loading = false;
      _statusMessage = result.message;
      _statusIsError = !result.success;
    });

    if (!result.success) return;

    if (_mode == _AuthMode.register) {
      setState(() {
        _demoVerifyCode = result.resetCode;
        _codeCtrl.clear();
        _mode = _AuthMode.registerVerify;
      });
    } else if (_mode == _AuthMode.forgotRequest) {
      setState(() {
        _demoResetCode = result.resetCode;
        _mode = _AuthMode.forgotReset;
        _passwordCtrl.clear();
        _confirmCtrl.clear();
      });
    } else if (_mode == _AuthMode.forgotReset) {
      setState(() {
        _mode = _AuthMode.login;
        _demoResetCode = null;
        _codeCtrl.clear();
        _passwordCtrl.clear();
        _confirmCtrl.clear();
      });
    } else {
      final name = result.name?.isNotEmpty == true ? result.name! : 'Playvia Player';
      final email = result.email ?? _emailCtrl.text.trim();
      final destination = _mode == _AuthMode.registerVerify
          ? OnboardingScreen(userName: name, userEmail: email)
          : DashboardScreen(userName: name, userEmail: email);
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => destination),
      );
    }
  }

  void _showSuccessDialog(String displayName) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: _surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: Color(0x28FFFFFF)),
        ),
        title: const Row(
          children: [
            Icon(Icons.verified_rounded, color: Color(0xFF34D399)),
            SizedBox(width: 10),
            Text('Welcome to Playvia', style: TextStyle(color: _text, fontWeight: FontWeight.w800)),
          ],
        ),
        content: Text(
          'Signed in as $displayName. Your account is protected and ready for your next game.',
          style: const TextStyle(color: _muted, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: const Text('Back to Home', style: TextStyle(color: Color(0xFF67E8F9), fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = switch (_mode) {
      _AuthMode.login => 'Welcome back',
      _AuthMode.register => 'Create your account',
      _AuthMode.registerVerify => 'Verify your Gmail',
      _AuthMode.forgotRequest => 'Reset your password',
      _AuthMode.forgotReset => 'Enter reset code',
    };

    final subtitle = switch (_mode) {
      _AuthMode.login => 'Sign in to access your squads, bookings, and streaks.',
      _AuthMode.register => 'Enter your details. We’ll verify your email with 2-step verification.',
      _AuthMode.registerVerify => 'Enter the 6-digit code sent to ${_emailCtrl.text.trim()} to finish creating your account.',
      _AuthMode.forgotRequest => 'Enter your email to receive a 6-digit verification code.',
      _AuthMode.forgotReset => 'Verify your code and choose a strong new password.',
    };

    final ctaLabel = switch (_mode) {
      _AuthMode.login => 'Sign In',
      _AuthMode.register => 'Send Verification Code',
      _AuthMode.registerVerify => 'Verify & Create Account',
      _AuthMode.forgotRequest => 'Send Reset Code',
      _AuthMode.forgotReset => 'Update Password',
    };

    final showPasswordStrength = _mode == _AuthMode.register || _mode == _AuthMode.forgotReset;
    final strength = _passwordStrength(_passwordCtrl.text);
    final strengthColor = strength <= 0.25
        ? const Color(0xFFEF4444)
        : (strength <= 0.5 ? const Color(0xFFF59E0B) : (strength <= 0.75 ? const Color(0xFF38BDF8) : _emerald));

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
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    children: [
                      if (Navigator.of(context).canPop())
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.arrow_back_rounded, color: _text),
                        )
                      else
                        const SizedBox(width: 12),
                      const Text(
                        'playvia',
                        style: TextStyle(color: _text, fontSize: 18, fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 440),
                        child: Container(
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(
                            color: _surface.withValues(alpha: 0.94),
                            borderRadius: BorderRadius.circular(26),
                            border: Border.all(color: _border),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.45),
                                blurRadius: 40,
                                offset: const Offset(0, 18),
                              ),
                            ],
                          ),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (_mode == _AuthMode.login || _mode == _AuthMode.register) ...[
                                  Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.04),
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(color: _border),
                                    ),
                                    child: Row(
                                      children: [
                                        _TabPill(
                                          label: 'Sign In',
                                          active: _mode == _AuthMode.login,
                                          onTap: () => _switchMode(_AuthMode.login),
                                        ),
                                        _TabPill(
                                          label: 'Register',
                                          active: _mode == _AuthMode.register,
                                          onTap: () => _switchMode(_AuthMode.register),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 22),
                                ],
                                Text(
                                  title,
                                  style: const TextStyle(color: _text, fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: -0.6),
                                ),
                                const SizedBox(height: 6),
                                Text(subtitle, style: const TextStyle(color: _muted, fontSize: 13.5, height: 1.5)),
                                const SizedBox(height: 20),

                                if (_demoVerifyCode != null) ...[
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    margin: const EdgeInsets.only(bottom: 16),
                                    decoration: BoxDecoration(
                                      color: _cyan.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: _cyan.withValues(alpha: 0.35)),
                                    ),
                                    child: Text(
                                      'Demo Gmail 2FA code: $_demoVerifyCode',
                                      style: const TextStyle(color: Color(0xFF67E8F9), fontWeight: FontWeight.w700, fontSize: 13),
                                    ),
                                  ),
                                ],

                                if (_demoResetCode != null) ...[
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    margin: const EdgeInsets.only(bottom: 16),
                                    decoration: BoxDecoration(
                                      color: _cyan.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: _cyan.withValues(alpha: 0.35)),
                                    ),
                                    child: Text(
                                      'Demo verification code: $_demoResetCode',
                                      style: const TextStyle(color: Color(0xFF67E8F9), fontWeight: FontWeight.w700, fontSize: 13),
                                    ),
                                  ),
                                ],

                                if (_statusMessage != null) ...[
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    margin: const EdgeInsets.only(bottom: 16),
                                    decoration: BoxDecoration(
                                      color: (_statusIsError ? const Color(0xFFEF4444) : _emerald).withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: (_statusIsError ? const Color(0xFFEF4444) : _emerald).withValues(alpha: 0.38),
                                      ),
                                    ),
                                    child: Text(
                                      _statusMessage!,
                                      style: TextStyle(
                                        color: _statusIsError ? const Color(0xFFFCA5A5) : const Color(0xFF6EE7B7),
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],

                                if (_mode == _AuthMode.register) ...[
                                  _buildField(
                                    controller: _nameCtrl,
                                    label: 'Full name',
                                    hint: 'Alex Rivera',
                                    icon: Icons.person_outline_rounded,
                                    validator: (v) => (v == null || v.trim().length < 2) ? 'Enter your full name.' : null,
                                  ),
                                  const SizedBox(height: 14),
                                ],

                                _buildField(
                                  controller: _emailCtrl,
                                  label: 'Email address',
                                  hint: 'you@example.com',
                                  icon: Icons.email_outlined,
                                  keyboardType: TextInputType.emailAddress,
                                  validator: AuthService.validateEmail,
                                ),

                                if (_mode == _AuthMode.forgotReset || _mode == _AuthMode.registerVerify) ...[
                                  const SizedBox(height: 14),
                                  _buildField(
                                    controller: _codeCtrl,
                                    label: '6-digit verification code',
                                    hint: '123456',
                                    icon: Icons.verified_user_outlined,
                                    keyboardType: TextInputType.number,
                                    validator: (v) => (v == null || v.trim().length != 6) ? 'Enter the 6-digit code.' : null,
                                  ),
                                ],

                                if (_mode != _AuthMode.forgotRequest && _mode != _AuthMode.registerVerify) ...[
                                  const SizedBox(height: 14),
                                  _buildField(
                                    controller: _passwordCtrl,
                                    label: _mode == _AuthMode.forgotReset ? 'New password' : 'Password',
                                    hint: '••••••••',
                                    icon: Icons.lock_outline_rounded,
                                    obscureText: _obscurePassword,
                                    suffixIcon: IconButton(
                                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                                      icon: Icon(
                                        _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                        color: _muted,
                                        size: 20,
                                      ),
                                    ),
                                    validator: _mode == _AuthMode.login
                                        ? (v) => (v == null || v.isEmpty) ? 'Password is required.' : null
                                        : AuthService.validatePassword,
                                  ),
                                ],

                                if (showPasswordStrength && _passwordCtrl.text.isNotEmpty) ...[
                                  const SizedBox(height: 10),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(99),
                                    child: LinearProgressIndicator(
                                      value: strength,
                                      minHeight: 5,
                                      backgroundColor: Colors.white.withValues(alpha: 0.08),
                                      valueColor: AlwaysStoppedAnimation(strengthColor),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  const Text(
                                    'Use 8+ chars, uppercase, number, and symbol.',
                                    style: TextStyle(color: _muted, fontSize: 11.5),
                                  ),
                                ],

                                if (_mode == _AuthMode.register || _mode == _AuthMode.forgotReset) ...[
                                  const SizedBox(height: 14),
                                  _buildField(
                                    controller: _confirmCtrl,
                                    label: 'Confirm password',
                                    hint: '••••••••',
                                    icon: Icons.lock_reset_rounded,
                                    obscureText: _obscureConfirm,
                                    suffixIcon: IconButton(
                                      onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                                      icon: Icon(
                                        _obscureConfirm ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                        color: _muted,
                                        size: 20,
                                      ),
                                    ),
                                    validator: (v) => v != _passwordCtrl.text ? 'Passwords do not match.' : null,
                                  ),
                                ],

                                if (_mode == _AuthMode.login) ...[
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton(
                                      onPressed: () => _switchMode(_AuthMode.forgotRequest),
                                      child: const Text(
                                        'Forgot password?',
                                        style: TextStyle(color: Color(0xFF67E8F9), fontSize: 13, fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                  ),
                                ] else ...[
                                  const SizedBox(height: 22),
                                ],

                                DecoratedBox(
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
                                  child: ElevatedButton(
                                    onPressed: _loading ? null : _submit,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.transparent,
                                      shadowColor: Colors.transparent,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(vertical: 16),
                                      shape: const StadiumBorder(),
                                    ),
                                    child: _loading
                                        ? const SizedBox(
                                            height: 20,
                                            width: 20,
                                            child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                                          )
                                        : Text(ctaLabel, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                                  ),
                                ),

                                if (_mode == _AuthMode.registerVerify) ...[
                                  const SizedBox(height: 10),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      TextButton(
                                        onPressed: () => _switchMode(_AuthMode.register),
                                        child: const Text('Back', style: TextStyle(color: _muted)),
                                      ),
                                      TextButton(
                                        onPressed: () async {
                                          final res = await AuthService.requestEmailVerification(_emailCtrl.text);
                                          if (!mounted) return;
                                          setState(() {
                                            _demoVerifyCode = res.resetCode;
                                            _statusMessage = res.message;
                                            _statusIsError = !res.success;
                                          });
                                        },
                                        child: const Text('Resend Code', style: TextStyle(color: Color(0xFF67E8F9), fontWeight: FontWeight.w700)),
                                      ),
                                    ],
                                  ),
                                ],

                                if (_mode == _AuthMode.forgotRequest || _mode == _AuthMode.forgotReset) ...[
                                  const SizedBox(height: 12),
                                  TextButton(
                                    onPressed: () => _switchMode(_AuthMode.login),
                                    child: const Text('Back to Sign In', style: TextStyle(color: _muted)),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffixIcon,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 12.5, fontWeight: FontWeight.w600)),
        const SizedBox(height: 7),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscureText,
          validator: validator,
          style: const TextStyle(color: _text, fontSize: 14.5),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFF64748B)),
            prefixIcon: Icon(icon, color: _muted, size: 20),
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.04),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0x22FFFFFF)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0x22FFFFFF)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF8B5CF6), width: 1.4),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFEF4444)),
            ),
          ),
        ),
      ],
    );
  }
}

class _TabPill extends StatelessWidget {
  const _TabPill({required this.label, required this.active, required this.onTap});
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: active ? const Color(0xFF7C3AED).withValues(alpha: 0.35) : Colors.transparent,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: active ? Colors.white : const Color(0xFF9AA3BA),
              fontWeight: FontWeight.w700,
              fontSize: 13.5,
            ),
          ),
        ),
      ),
    );
  }
}
