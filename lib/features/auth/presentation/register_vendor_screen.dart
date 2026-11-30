import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../domain/user_role.dart';
import 'auth_controller.dart';
import 'register_customer_screen.dart';
import 'sign_in_screen.dart';

/// Shop name: trimmed, non-empty, at most 255 characters.
String? validateShopName(String? value) {
  final v = value?.trim() ?? '';
  if (v.isEmpty) return 'Enter a shop name.';
  if (v.length > 255) return 'Shop name must be 255 characters or fewer.';
  return null;
}

/// Vendor registration (US4, T059). On success the controller becomes
/// authenticated in Seller mode and the router moves to the Seller home.
/// An existing customer who registers with the same email and password gets
/// the shop added to their account (HTTP 200) and is told so (FR-019).
class RegisterVendorScreen extends ConsumerStatefulWidget {
  const RegisterVendorScreen({super.key});

  static const upgradeMessage =
      'Your shop was added to your existing account.';

  @override
  ConsumerState<RegisterVendorScreen> createState() =>
      _RegisterVendorScreenState();
}

class _RegisterVendorScreenState extends ConsumerState<RegisterVendorScreen> {
  static const _fields = {
    'name',
    'email',
    'password',
    'shop_name',
    'business_type',
  };

  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _shopName = TextEditingController();
  BusinessType _businessType = BusinessType.goods;
  ApiException? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _shopName.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    // Captured before the await: on success the router leaves this screen,
    // but the app-level messenger survives the navigation.
    final messenger = ScaffoldMessenger.of(context);
    try {
      final wasUpgrade =
          await ref.read(authControllerProvider.notifier).registerVendor(
                name: _name.text,
                email: _email.text,
                password: _password.text,
                shopName: _shopName.text,
                businessType: _businessType,
              );
      if (wasUpgrade) {
        messenger.showSnackBar(
          const SnackBar(content: Text(RegisterVendorScreen.upgradeMessage)),
        );
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final error = _error;
    final generalError =
        error != null && _fields.every((f) => error.fieldError(f) == null)
            ? error.message
            : null;
    final businessTypeError = error?.fieldError('business_type');

    return Scaffold(
      appBar: AppBar(title: const Text('Sell on MangiMall')),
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
                        'Open your shop',
                        style: theme.textTheme.headlineSmall,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Already shop on MangiMall? Use the same email and '
                        'password to add a shop to your account.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      AppTextField(
                        controller: _name,
                        label: 'Name',
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.name],
                        validator: validateName,
                        errorText: error?.fieldError('name'),
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _email,
                        label: 'Email',
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.email],
                        validator: validateEmail,
                        errorText: error?.fieldError('email'),
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _password,
                        label: 'Password',
                        obscure: true,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.newPassword],
                        validator: validateNewPassword,
                        errorText: error?.fieldError('password'),
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _shopName,
                        label: 'Shop name',
                        textInputAction: TextInputAction.done,
                        validator: validateShopName,
                        errorText: error?.fieldError('shop_name'),
                        onSubmitted: (_) => _submit(),
                      ),
                      const SizedBox(height: 16),
                      Text('What will you sell?',
                          style: theme.textTheme.titleSmall),
                      const SizedBox(height: 8),
                      SegmentedButton<BusinessType>(
                        key: const Key('businessType'),
                        segments: const [
                          ButtonSegment(
                            value: BusinessType.goods,
                            label: Text('Goods'),
                            icon: Icon(Icons.inventory_2_outlined),
                          ),
                          ButtonSegment(
                            value: BusinessType.services,
                            label: Text('Services'),
                            icon: Icon(Icons.handyman_outlined),
                          ),
                        ],
                        selected: {_businessType},
                        onSelectionChanged: (s) =>
                            setState(() => _businessType = s.first),
                      ),
                      if (businessTypeError != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          businessTypeError,
                          style: theme.textTheme.bodySmall
                              ?.copyWith(color: theme.colorScheme.error),
                        ),
                      ],
                      const SizedBox(height: 24),
                      if (generalError != null) ...[
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            generalError,
                            key: const Key('registerError'),
                            style: theme.textTheme.bodyMedium
                                ?.copyWith(color: theme.colorScheme.error),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      PrimaryButton(label: 'Create shop', onPressed: _submit),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Flexible(
                            child: Text('Already have an account?'),
                          ),
                          TextButton(
                            onPressed: () => context.go(Routes.signIn),
                            child: const Text('Sign in'),
                          ),
                        ],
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
