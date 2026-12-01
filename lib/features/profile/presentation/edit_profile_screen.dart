import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../../auth/domain/auth_state.dart';
import '../../auth/domain/user_profile.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../auth/presentation/register_customer_screen.dart';
import '../data/profile_repository.dart';
import 'avatar_picker.dart';
import 'user_avatar.dart';

/// Edit name, phone and profile photo (US7, T073, FR-033/034/035).
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  static const savedMessage = 'Profile updated';

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  static const _fields = {'name', 'phone'};

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  ApiException? _error;
  bool _photoBusy = false;

  UserProfile? get _user {
    final auth = ref.read(authControllerProvider).value;
    return auth is AuthAuthenticated ? auth.user : null;
  }

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: _user?.name ?? '');
    _phone = TextEditingController(text: _user?.phone ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    // Captured before the await: the save updates the signed-in user, the
    // router refreshes and this screen's element may be rebuilt, so
    // `mounted`/`context` can't be relied on afterwards.
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    try {
      await ref.read(profileRepositoryProvider).updateProfile(
            name: _name.text,
            phone: _phone.text,
          );
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e);
      return;
    }
    messenger.showSnackBar(
      const SnackBar(content: Text(EditProfileScreen.savedMessage)),
    );
    if (router.canPop()) router.pop();
  }

  Future<void> _changePhoto() async {
    final user = _user;
    if (user == null || _photoBusy) return;
    final action = await showAvatarSheet(
      context,
      hasPhoto: (user.avatarUrl ?? '').isNotEmpty,
    );
    if (action == null || !mounted) return;
    if (action == AvatarAction.remove) return _run(_removePhoto);

    final source =
        action == AvatarAction.camera ? ImageSource.camera : ImageSource.gallery;
    final String? path;
    try {
      path = await ref.read(avatarPickerProvider).pick(source);
    } on AvatarPermissionDenied catch (e) {
      if (mounted) await showPermissionDeniedDialog(context, e.source);
      return;
    } catch (_) {
      _showError(ApiException.genericMessage);
      return;
    }
    if (path == null) return; // cancelled
    await _run(() => _upload(path!));
  }

  Future<void> _run(Future<void> Function() task) async {
    setState(() => _photoBusy = true);
    try {
      await task();
    } finally {
      if (mounted) setState(() => _photoBusy = false);
    }
  }

  /// On failure the current photo stays (the user is only replaced on
  /// success) and the error offers Retry with the same file.
  Future<void> _upload(String path) async {
    try {
      await ref.read(profileRepositoryProvider).uploadAvatar(path);
    } on ApiException catch (e) {
      _showError(
        e.fieldError('avatar') ?? e.message,
        onRetry: () => _run(() => _upload(path)),
      );
    }
  }

  Future<void> _removePhoto() async {
    try {
      await ref.read(profileRepositoryProvider).removeAvatar();
    } on ApiException catch (e) {
      _showError(e.message, onRetry: () => _run(_removePhoto));
    }
  }

  void _showError(String message, {VoidCallback? onRetry}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      action: onRetry == null
          ? null
          : SnackBarAction(label: 'Retry', onPressed: onRetry),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = ref.watch(authControllerProvider).value;
    final user = auth is AuthAuthenticated ? auth.user : null;
    final error = _error;
    final generalError =
        error != null && _fields.every((f) => error.fieldError(f) == null)
            ? error.message
            : null;

    return Scaffold(
      appBar: AppBar(title: const Text('Edit profile')),
      body: SafeArea(
        child: user == null
            ? const SizedBox.shrink()
            : Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                UserAvatar(user: user, radius: 48),
                                if (_photoBusy)
                                  const SizedBox(
                                    width: 96,
                                    height: 96,
                                    child: CircularProgressIndicator(),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Center(
                            child: TextButton.icon(
                              icon: const Icon(Icons.photo_camera_outlined),
                              label: const Text('Change photo'),
                              onPressed: _photoBusy ? null : _changePhoto,
                            ),
                          ),
                          const SizedBox(height: 16),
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
                            controller: _phone,
                            label: 'Phone (optional)',
                            keyboardType: TextInputType.phone,
                            textInputAction: TextInputAction.done,
                            autofillHints: const [
                              AutofillHints.telephoneNumber,
                            ],
                            errorText: error?.fieldError('phone'),
                            onSubmitted: (_) => _save(),
                          ),
                          const SizedBox(height: 24),
                          if (generalError != null) ...[
                            Semantics(
                              liveRegion: true,
                              child: Text(
                                generalError,
                                key: const Key('editProfileError'),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.error,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          PrimaryButton(label: 'Save', onPressed: _save),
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
