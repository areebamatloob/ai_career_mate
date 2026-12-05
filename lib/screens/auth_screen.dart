import 'package:flutter/material.dart';
import '../theme.dart';
import '../services/auth_service.dart';
import '../services/email_check.dart';
import 'auth_gate.dart';

/// One screen for both "Create account" and "Sign in".
class AuthScreen extends StatefulWidget {
  final bool isSignUp;
  const AuthScreen({super.key, required this.isSignUp});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _auth = AuthService();
  late bool _isSignUp;
  bool _isLoading = false;
  bool _sendingReset = false;
  bool _hidePassword = true;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _isSignUp = widget.isSignUp;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorText = null;
    });

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    final String? error = _isSignUp
        ? await _auth.signUp(_nameController.text.trim(), email, password)
        : await _auth.signIn(email, password);

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (error != null) {
      setState(() => _errorText = error);
      return;
    }

    // AuthGate decides: profile, quiz or home.
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AuthGate()),
          (route) => false,
    );
  }

  Future<void> _forgotPassword() async {
    final email = _emailController.text.trim();
    final emailError = checkEmail(email);
    if (emailError != null) {
      setState(() => _errorText = emailError);
      return;
    }
    if (_sendingReset) return;

    setState(() {
      _sendingReset = true;
      _errorText = null;
    });
    final error = await _auth.resetPassword(email);
    if (!mounted) return;
    setState(() => _sendingReset = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 7),
        content: Text(error ??
            'If an account exists for $email, a reset link has been sent. '
                'Check your inbox and also your spam folder.'),
      ),
    );
  }

  // Logo, app name and a short line at the top.
  Widget _header() {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1F000000),
                blurRadius: 14,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Image.asset(
              'assets/icon/icon.png',
              width: 84,
              height: 84,
              cacheWidth: 252,
              errorBuilder: (context, error, stack) => Container(
                width: 84,
                height: 84,
                color: kPrimary,
                child: const Icon(Icons.explore, color: Colors.white, size: 44),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        const Text('AI Career Mate',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text(
          _isSignUp ? 'Find the career that fits you' : 'Welcome back',
          style: const TextStyle(color: kMuted),
        ),
        const SizedBox(height: 18),
      ],
    );
  }
  // Small feature hints at the bottom (plain icon and text, not buttons).
  Widget _perk(IconData icon, String text) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: kPrimary, size: 26),
          const SizedBox(height: 6),
          Text(text,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: kMuted)),
        ],
      ),
    );
  }
  // Sign in / Create account button with an icon.
  Widget _authButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: FilledButton.icon(
        onPressed: _submit,
        style: FilledButton.styleFrom(
          backgroundColor: kPrimary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18)),
          textStyle:
          const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        icon: Icon(_isSignUp ? Icons.person_add_alt_1 : Icons.login, size: 20),
        label: Text(_isSignUp ? 'Create account' : 'Sign in'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isSignUp ? 'Create account' : 'Sign in')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: ConstrainedBox(
              constraints:
              BoxConstraints(minHeight: constraints.maxHeight - 36),
              child: Center(
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _header(),
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (_isSignUp) ...[
                              TextFormField(
                                controller: _nameController,
                                textCapitalization: TextCapitalization.words,
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(
                                  hintText: 'Name',
                                  prefixIcon: Icon(Icons.person_outline,
                                      color: kMuted),
                                ),
                                validator: (v) =>
                                (v == null || v.trim().isEmpty)
                                    ? 'Enter your name'
                                    : null,
                              ),
                              const SizedBox(height: 14),
                            ],
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              autocorrect: false,
                              enableSuggestions: false,
                              decoration: const InputDecoration(
                                hintText: 'Email',
                                prefixIcon:
                                Icon(Icons.mail_outline, color: kMuted),
                              ),
                              validator: checkEmail,
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _passwordController,
                              obscureText: _hidePassword,
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) {
                                if (!_isLoading) _submit();
                              },
                              decoration: InputDecoration(
                                hintText: 'Password',
                                helperText:
                                _isSignUp ? 'At least 8 characters' : null,
                                prefixIcon: const Icon(Icons.lock_outline,
                                    color: kMuted),
                                suffixIcon: IconButton(
                                  tooltip: _hidePassword
                                      ? 'Show password'
                                      : 'Hide password',
                                  icon: Icon(
                                    _hidePassword
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                    color: kMuted,
                                  ),
                                  onPressed: () => setState(
                                          () => _hidePassword = !_hidePassword),
                                ),
                              ),
                              validator: (v) => (v == null || v.length < 8)
                                  ? 'Use at least 8 characters'
                                  : null,
                            ),
                          ],
                        ),
                      ),
                      if (_errorText != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Text(
                            _errorText!,
                            style: const TextStyle(color: Colors.red),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      if (_isLoading)
                        const Padding(
                          padding: EdgeInsets.all(12),
                          child: CircularProgressIndicator(),
                        )
                      else
                        _authButton(),
                      if (_isSignUp)
                        const Padding(
                          padding: EdgeInsets.only(top: 6),
                          child: Text(
                            'Your profile details are sent to an AI service '
                                '(Google Gemini) to create your results.',
                            style: TextStyle(color: kMuted, fontSize: 12),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      if (!_isSignUp)
                        TextButton(
                          onPressed: _sendingReset ? null : _forgotPassword,
                          child: Text(_sendingReset
                              ? 'Sending...'
                              : 'Forgot password?'),
                        ),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                              _isSignUp
                                  ? 'Already have an account?'
                                  : 'New here?',
                              style: const TextStyle(color: kMuted)),
                          TextButton(
                            onPressed: () => setState(() {
                              _isSignUp = !_isSignUp;
                              _errorText = null;
                            }),
                            child: Text(
                                _isSignUp ? 'Sign in' : 'Create account'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _perk(Icons.quiz_outlined, 'Skills quiz'),
                          _perk(Icons.track_changes, 'Career matches'),
                          _perk(Icons.map_outlined, 'Roadmap'),
                          _perk(Icons.mic_none, 'Interview prep'),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}