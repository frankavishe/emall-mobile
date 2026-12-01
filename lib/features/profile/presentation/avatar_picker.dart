import 'package:app_settings/app_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

/// What the user chose in the avatar sheet.
enum AvatarAction { camera, gallery, remove }

/// Thrown when the camera or photo library permission is denied.
class AvatarPermissionDenied implements Exception {
  const AvatarPermissionDenied(this.source);

  final ImageSource source;
}

/// Picks a photo, resized for upload (research: maxWidth 1024, quality 85).
/// Behind a provider so tests can replace it.
class AvatarPicker {
  AvatarPicker([ImagePicker? picker]) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  /// Returns the picked file's path, or null when the user cancels.
  /// Throws [AvatarPermissionDenied] when access is refused.
  Future<String?> pick(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        imageQuality: 85,
        preferredCameraDevice: CameraDevice.front,
      );
      return file?.path;
    } on PlatformException catch (e) {
      if (isPermissionDenial(e)) throw AvatarPermissionDenied(source);
      rethrow;
    }
  }

  /// image_picker reports refusals as `camera_access_denied` /
  /// `photo_access_denied` (iOS) or similar codes and messages.
  static bool isPermissionDenial(PlatformException e) {
    final text = '${e.code} ${e.message ?? ''}'.toLowerCase();
    return text.contains('denied') || text.contains('permission');
  }
}

final avatarPickerProvider = Provider<AvatarPicker>((ref) => AvatarPicker());

/// Bottom sheet with Take photo, Choose from gallery and (when there is a
/// photo) Remove photo. Resolves to null when dismissed.
Future<AvatarAction?> showAvatarSheet(
  BuildContext context, {
  required bool hasPhoto,
}) {
  return showModalBottomSheet<AvatarAction>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: const Text('Take photo'),
            onTap: () => Navigator.pop(context, AvatarAction.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: const Text('Choose from gallery'),
            onTap: () => Navigator.pop(context, AvatarAction.gallery),
          ),
          if (hasPhoto)
            ListTile(
              leading: Icon(
                Icons.delete_outline,
                color: Theme.of(context).colorScheme.error,
              ),
              title: const Text('Remove photo'),
              onTap: () => Navigator.pop(context, AvatarAction.remove),
            ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}

/// Explains why the permission is needed and offers the device settings
/// (FR-035).
Future<void> showPermissionDeniedDialog(
  BuildContext context,
  ImageSource source, {
  Future<void> Function()? openSettings,
}) {
  final what = source == ImageSource.camera ? 'camera' : 'photos';
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Allow access to your $what'),
      content: Text(
        'MangiMall needs access to your $what to set your profile photo. '
        'You can allow it in your device settings.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () async {
            Navigator.pop(context);
            await (openSettings ?? AppSettings.openAppSettings)();
          },
          child: const Text('Open settings'),
        ),
      ],
    ),
  );
}
