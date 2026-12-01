import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../domain/auth_state.dart';
import 'app_mode_provider.dart';
import 'auth_controller.dart';

final _sixDigits = RegExp(r'^\d{6}$');

/// A one-time code: exactly 6 digits.
String? validateCode(String? value) =>
    _sixDigits.hasMatch(value?.trim() ?? '') ? null : 'Enter the 6-digit code.';

/// Input formatters for a 6-digit code field. Pasting "123 456" or
/// "123-456" keeps only the digits.
final codeInputFormatters = <TextInputFormatter>[
  FilteringTextInputFormatter.digitsOnly,
  LengthLimitingTextInputFormatter(6),
];

/// Email verification (US5, T065): enter the 6-digit code, or resend it at
/// most once every 60 seconds (FR-024/025).
class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({super.key});

  static const successMessage = 'Email verified';
  static const resentMessage = 'A new code is on its way.';
  static const resendCooldown = 60;

  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen> {
  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();
  String? _error;
  bool _resending = false;
  int _cooldown = 0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    super.dispose();
  }

  void _leave([GoRouter? router]) {
    final r = router ?? GoRouter.of(context);
    if (r.canPop()) {
      r.pop();
      return;
    }
    final auth = ref.read(authControllerProvider).value;
    if (auth is AuthAuthenticated) {
      r.go(homeFor(auth.user, ref.read(appModeProvider)));
    }
  }

  Future<void> _verify() async {
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    // Captured before the await: verifying updates the signed-in user, the
    // router refreshes and this screen may be rebuilt.
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    try {
      await ref
          .read(authControllerProvider.notifier)
          .confirmVerification(_code.text);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
      return;
    }
    messenger.showSnackBar(
      const SnackBar(content: Text(VerifyEmailScreen.successMessage)),
    );
    _leave(router);
  }

  Future<void> _resend() async {
    if (_resending || _cooldown > 0) return;
    setState(() {
      _resending = true;
      _error = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(authControllerProvider.notifier).requestVerification();
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(content: Text(VerifyEmailScreen.resentMessage)),
      );
      _startCooldown();
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  void _startCooldown() {
    _timer?.cancel();
    setState(() => _cooldown = VerifyEmailScreen.resendCooldown);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      setState(() => _cooldown--);
      if (_cooldown <= 0) t.cancel();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = ref.watch(authControllerProvider).value;
    final user = auth is AuthAuthenticated ? auth.user : null;

    return Scaffold(
      appBar: AppBar(title: const Text('Verify email')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: user != null && user.isEmailVerified
                  ? _AlreadyVerified(onDone: _leave)
                  : Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Icon(
                            Icons.mark_email_unread_outlined,
                            size: 48,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            user == null
                                ? 'Enter the 6-digit code we emailed you.'
                                : 'We sent a 6-digit code to ${user.email}.',
                            style: theme.textTheme.bodyLarge,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),
                          AppTextField(
                            controller: _code,
                            label: 'Code',
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.done,
                            autofillHints: const [AutofillHints.oneTimeCode],
                            inputFormatters: codeInputFormatters,
                            validator: validateCode,
                            onSubmitted: (_) => _verify(),
                          ),
                          const SizedBox(height: 16),
                          if (_error case final error?) ...[
                            Semantics(
                              liveRegion: true,
                              child: Text(
                                error,
                                key: const Key('verifyError'),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.error,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          PrimaryButton(label: 'Verify', onPressed: _verify),
                          const SizedBox(height: 8),
                          TextButton(
                            key: const Key('resendCode'),
                            onPressed:
                                _cooldown > 0 || _resending ? null : _resend,
                            child: Text(
                              _cooldown > 0
                                  ? 'Resend code in ${_cooldown}s'
                                  : 'Resend code',
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AlreadyVerified extends StatelessWidget {
  const _AlreadyVerified({required this.onDone});

  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Icon(Icons.verified_outlined, size: 48, color: theme.colorScheme.primary),
        const SizedBox(height: 16),
        Text(
          'Your email is already verified.',
          style: theme.textTheme.bodyLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        FilledButton(onPressed: onDone, child: const Text('Done')),
      ],
    );
  }
}
