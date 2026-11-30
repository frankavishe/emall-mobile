import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../data/auth_repository.dart';
import '../domain/auth_state.dart';
import 'auth_controller.dart';
import 'register_customer_screen.dart';
import 'sign_in_screen.dart';
import 'verify_email_screen.dart';

/// Step 2 of the password reset (US6, T068): the 6-digit code and a new
/// password. On success it returns to sign-in with the email pre-filled
/// (FR-027/028).
class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key, this.email});

  /// From `/reset-password?email=`. When missing, an email field is shown.
  final String? email;

  static const mismatchMessage = 'Passwords do not match.';

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.email ?? '');
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  ApiException? _error;

  bool get _hasEmail => (widget.email ?? '').trim().isNotEmpty;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final email = _email.text.trim();
    try {
      await ref.read(authRepositoryProvider).confirmPasswordReset(
            email: email,
            code: _code.text,
            newPassword: _password.text,
          );
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e);
      return;
    }
    if (!mounted) return;
    context.go(Uri(
      path: Routes.signIn,
      queryParameters: {
        'reason': UnauthReason.passwordReset.name,
        'email': email,
      },
    ).toString());
  }

  /// A 400 without a `new_password` error is a bad code; the server's
  /// wording is replaced by the one generic message (FR-025 style).
  String? get _generalError {
    final e = _error;
    if (e == null) return null;
    if (e.fieldError('new_password') != null) return null;
    if (e.kind == ApiErrorKind.validation) {
      return AuthController.invalidCodeMessage;
    }
    return e.message;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final generalError = _generalError;

    return Scaffold(
      appBar: AppBar(title: const Text('Reset password')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        _hasEmail
                            ? 'Enter the code sent to ${widget.email!.trim()} '
                                'and choose a new password.'
                            : 'Enter your email, the code we sent you and a '
                                'new password.',
                        style: theme.textTheme.bodyLarge,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      if (!_hasEmail) ...[
                        AppTextField(
                          controller: _email,
                          label: 'Email',
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.email],
                          validator: validateEmail,
                        ),
                        const SizedBox(height: 16),
                      ],
                      AppTextField(
                        controller: _code,
                        label: 'Code',
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.oneTimeCode],
                        inputFormatters: codeInputFormatters,
                        validator: validateCode,
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _password,
                        label: 'New password',
                        obscure: true,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.newPassword],
                        validator: validateNewPassword,
                        errorText: _error?.fieldErrors['new_password']
                            ?.join('\n'),
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _confirm,
                        label: 'Confirm password',
                        obscure: true,
                        textInputAction: TextInputAction.done,
                        validator: (v) => v == _password.text
                            ? null
                            : ResetPasswordScreen.mismatchMessage,
                        onSubmitted: (_) => _submit(),
                      ),
                      const SizedBox(height: 24),
                      if (generalError != null) ...[
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            generalError,
                            key: const Key('resetError'),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.error,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      PrimaryButton(
                        label: 'Reset password',
                        onPressed: _submit,
                      ),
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
      ),
    );
  }
}
