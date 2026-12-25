import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/store.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../services/config.dart';
import '../theme.dart';
import '../widgets/links.dart';
import '../widgets/country_picker.dart';
import '../widgets/ui.dart';

enum _Mode { choose, create, signIn }

/// Sign in to, or create, a Nestiy account so the Coo journey is saved and never lost.
/// [prompt] is the version shown once after onboarding, with "Not now".
class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key, this.prompt = false, this.onDone});
  final bool prompt;

  /// Called after signing in or choosing "Not now" (when shown as the prompt).
  final VoidCallback? onDone;

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  _Mode _mode = _Mode.choose;
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  String? _country;
  bool _busy = false;
  String? _error;
  String? _info;

  @override
  void initState() {
    super.initState();
    final store = context.read<CooStore>();
    _country = store.profile?.country ?? deviceCountry();
    final parent = store.profile?.parentNames.firstOrNull;
    if (parent != null) _name.text = parent;
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _run(Future<bool> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
      _info = null;
    });
    try {
      final ok = await action();
      if (!mounted) return;
      if (ok) _finished();
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } on PlatformException catch (e) {
      if (mounted) setState(() => _error = googleErrorText(e));
    } catch (e) {
      if (mounted) {
        setState(() => _error = 'Sign-in didn’t work. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _finished() {
    final store = context.read<CooStore>();
    if (_country != null && (store.profile?.country == null)) {
      store.updateProfile((p) => p.copyWith(country: _country));
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${store.profile?.childName ?? 'Your'}’s journey is now saved to your Nestiy account.',
        ),
      ),
    );
    if (widget.onDone != null) {
      widget.onDone!();
    } else {
      Navigator.of(context).maybePop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthService>();
    final child = context.select<CooStore, String>(
      (s) => s.profile?.childName ?? 'your child',
    );
    return Scaffold(
      appBar: widget.prompt
          ? null
          : AppBar(
              backgroundColor: CooColors.white,
              surfaceTintColor: Colors.transparent,
              title: Text('Nestiy account', style: CooText.heading),
            ),
      // Always in sight, however many sign-in buttons there are.
      bottomNavigationBar: widget.prompt
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 6, 24, 10),
                child: CooButton(
                  label: 'Not now',
                  kind: ButtonKind.ghost,
                  onPressed: _busy ? null : widget.onDone,
                ),
              ),
            )
          : null,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          children: [
            Center(
              child: Image.asset(
                'assets/brand/nestiy_logo_mark.png',
                width: 92,
                height: 92,
                semanticLabel: 'Nestiy',
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Keep $child’s journey safe',
              style: CooText.title,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Save Coo to a free Nestiy account. Everything is backed up, never lost when you change phones, '
              'and the same on every phone you sign in to. Your country also sets Coo’s local rules.',
              style: CooText.body.copyWith(color: CooColors.muted),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 22),
            if (_mode == _Mode.choose) ...[
              if (AppConfig.appleSignInAvailable) ...[
                _SocialButton(
                  label: 'Continue with Apple',
                  icon: const Icon(Icons.apple, size: 24),
                  // Apple's guidelines: a black button in light mode, a white one in dark mode.
                  background: CooTheme.isDark ? Colors.white : Colors.black,
                  foreground: CooTheme.isDark ? Colors.black : Colors.white,
                  onPressed: _busy
                      ? null
                      : () =>
                            _run(() => auth.signInWithApple(country: _country)),
                ),
                const SizedBox(height: 10),
              ],
              if (AppConfig.googleSignInAvailable) ...[
                _SocialButton(
                  label: 'Continue with Google',
                  // Google's own logo and button colours (its sign-in branding guidelines).
                  icon: SvgPicture.asset(
                    'assets/brand/google_g.svg',
                    width: 20,
                    height: 20,
                  ),
                  background: CooTheme.isDark
                      ? const Color(0xFF131314)
                      : Colors.white,
                  foreground: CooTheme.isDark
                      ? const Color(0xFFE3E3E3)
                      : const Color(0xFF1F1F1F),
                  border: CooTheme.isDark
                      ? const Color(0xFF8E918F)
                      : const Color(0xFF747775),
                  onPressed: _busy
                      ? null
                      : () => _run(
                          () => auth.signInWithGoogle(country: _country),
                        ),
                ),
                const SizedBox(height: 10),
              ],
              CooButton(
                label: 'Create an account with email',
                onPressed: _busy
                    ? null
                    : () => setState(() => _mode = _Mode.create),
              ),
              const SizedBox(height: 6),
              CooButton(
                label: 'I already have a Nestiy account',
                kind: ButtonKind.ghost,
                onPressed: _busy
                    ? null
                    : () => setState(() => _mode = _Mode.signIn),
              ),
            ] else
              ..._emailForm(auth),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: CooText.small.copyWith(color: CooColors.danger),
                textAlign: TextAlign.center,
              ),
            ],
            if (_info != null) ...[
              const SizedBox(height: 12),
              Text(
                _info!,
                style: CooText.small.copyWith(color: CooColors.teal),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 18),
            Text(
              'One account for every Nestiy app and nestiy.com. By continuing you agree to the Nestiy Terms of Use '
              'and Privacy Policy. You can delete your account at any time in Coo › Family.',
              style: CooText.small.copyWith(color: CooColors.muted),
              textAlign: TextAlign.center,
            ),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              children: [
                TextButton(
                  onPressed: () => openLink(context, termsUrl),
                  child: const Text('Terms of Use'),
                ),
                TextButton(
                  onPressed: () => openLink(context, privacyPolicyUrl),
                  child: const Text('Privacy Policy'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _emailForm(AuthService auth) {
    final create = _mode == _Mode.create;
    return [
      if (create) ...[
        LabeledField(label: 'Your name', controller: _name, hint: 'e.g. Nesti'),
        const SizedBox(height: 14),
      ],
      LabeledField(
        label: 'Email',
        controller: _email,
        hint: 'you@example.com',
        keyboardType: TextInputType.emailAddress,
      ),
      const SizedBox(height: 14),
      _PasswordField(
        controller: _password,
        hint: create ? 'At least 8 characters' : null,
      ),
      if (create) ...[
        const SizedBox(height: 14),
        CountryField(
          value: _country,
          onChanged: (c) => setState(() => _country = c),
        ),
      ],
      const SizedBox(height: 18),
      CooButton(
        label: create ? 'Create account' : 'Sign in',
        onPressed: _busy
            ? null
            : () {
                if (_email.text.trim().isEmpty || _password.text.isEmpty) {
                  setState(
                    () => _error = 'Please enter your email and password.',
                  );
                  return;
                }
                if (create && _country == null) {
                  setState(() => _error = 'Please choose your country.');
                  return;
                }
                _run(() async {
                  if (create) {
                    await auth.register(
                      name: _name.text,
                      email: _email.text,
                      password: _password.text,
                      country: _country!,
                    );
                  } else {
                    await auth.login(_email.text, _password.text);
                  }
                  return true;
                });
              },
      ),
      if (!create)
        CooButton(
          label: 'Forgot password?',
          kind: ButtonKind.ghost,
          onPressed: _busy
              ? null
              : () async {
                  if (_email.text.trim().isEmpty) {
                    setState(() => _error = 'Enter your email first.');
                    return;
                  }
                  try {
                    final msg = await auth.forgotPassword(_email.text);
                    if (mounted) setState(() => _info = msg);
                  } on ApiException catch (e) {
                    if (mounted) setState(() => _error = e.message);
                  }
                },
        ),
      CooButton(
        label: 'Back',
        kind: ButtonKind.ghost,
        onPressed: _busy
            ? null
            : () => setState(() {
                _mode = _Mode.choose;
                _error = null;
              }),
      ),
    ];
  }
}

class _PasswordField extends StatefulWidget {
  const _PasswordField({required this.controller, this.hint});
  final TextEditingController controller;
  final String? hint;

  @override
  State<_PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<_PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Password', style: CooText.smallBold),
      const SizedBox(height: 6),
      TextField(
        controller: widget.controller,
        obscureText: _hidden,
        autofillHints: const [AutofillHints.password],
        style: CooText.body.copyWith(fontSize: 16, fontWeight: FontWeight.w500),
        decoration: InputDecoration(
          hintText: widget.hint,
          suffixIcon: IconButton(
            tooltip: _hidden ? 'Show password' : 'Hide password',
            icon: Icon(
              _hidden
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
            ),
            onPressed: () => setState(() => _hidden = !_hidden),
          ),
        ),
      ),
    ],
  );
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.label,
    required this.icon,
    required this.background,
    required this.foreground,
    required this.onPressed,
    this.border,
  });
  final String label;
  final Widget icon;
  final Color background;
  final Color foreground;
  final VoidCallback? onPressed;
  final Color? border;

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    onPressed: onPressed,
    icon: icon,
    label: Text(
      label,
      style: const TextStyle(
        fontFamily: cooFont,
        fontSize: 16,
        fontWeight: FontWeight.w700,
      ),
    ),
    style: FilledButton.styleFrom(
      backgroundColor: background,
      foregroundColor: foreground,
      minimumSize: const Size(double.infinity, 52),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(CooRadius.sm),
        side: border != null ? BorderSide(color: border!) : BorderSide.none,
      ),
    ),
  );
}
