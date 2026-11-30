import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../data/auth_repository.dart';
import 'sign_in_screen.dart';

/// Step 1 of the password reset (US6, T068). The confirmation is identical
/// whether or not the email is registered (FR-026).
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key, this.email});

  /// Optional prefill, e.g. from the sign-in screen.
  final String? email;

  static const sentMessage =
      'If that email is registered, a reset code has been sent.';

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.email ?? '');
  String? _error;
  String? _sentTo;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final email = _email.text.trim();
    try {
      await ref.read(authRepositoryProvider).requestPasswordReset(email);
    } on ApiException catch (e) {
      // Only problems the user can act on are shown. Anything else gets the
      // same confirmation, so the reply never reveals whether the email is
      // registered.
      if (e.kind == ApiErrorKind.throttled || e.isOffline) {
        if (mounted) setState(() => _error = e.message);
        return;
      }
    }
    if (mounted) setState(() => _sentTo = email);
  }

  void _enterCode() {
    context.push(Uri(
      path: Routes.resetPassword,
      queryParameters: {'email': _sentTo ?? _email.text.trim()},
    ).toString());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sent = _sentTo != null;

    return Scaffold(
      appBar: AppBar(title: const Text('Forgot password')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      sent
                          ? 'Check your email'
                          : 'Enter your email and we will send you a '
                              '6-digit code to reset your password.',
                      style: sent
                          ? theme.textTheme.headlineSmall
                          : theme.textTheme.bodyLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    if (sent) ...[
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          ForgotPasswordScreen.sentMessage,
                          key: const Key('resetSent'),
                          style: theme.textTheme.bodyLarge,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 24),
                      FilledButton(
                        onPressed: _enterCode,
                        child: const Text('Enter code'),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () => setState(() => _sentTo = null),
                        child: const Text('Use a different email'),
                      ),
                    ] else ...[
                      AppTextField(
                        controller: _email,
                        label: 'Email',
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.email],
                        validator: validateEmail,
                        onSubmitted: (_) => _send(),
                      ),
                      const SizedBox(height: 16),
                      if (_error case final error?) ...[
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            error,
                            key: const Key('forgotError'),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.error,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      PrimaryButton(label: 'Send reset code', onPressed: _send),
                    ],
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => context.go(Routes.signIn),
                      child: const Text('Back to sign in'),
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
