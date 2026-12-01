import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../auth/domain/user_profile.dart';

/// The user's profile photo in a circle, falling back to their initials
/// while loading, when there is no photo, or when it fails to load.
class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.user, this.radius = 32});

  final UserProfile user;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final initials = CircleAvatar(
      key: const Key('avatarInitials'),
      radius: radius,
      backgroundColor: scheme.secondaryContainer,
      foregroundColor: scheme.onSecondaryContainer,
      child: Text(
        user.initials,
        style: TextStyle(fontSize: radius * 0.7, fontWeight: FontWeight.w600),
      ),
    );
    final url = user.avatarUrl;
    final Widget child = url == null || url.isEmpty
        ? initials
        : CachedNetworkImage(
            key: ValueKey(url),
            imageUrl: url,
            imageBuilder: (context, image) => CircleAvatar(
              key: const Key('avatarPhoto'),
              radius: radius,
              backgroundImage: image,
            ),
            placeholder: (_, _) => initials,
            errorWidget: (_, _, _) => initials,
          );
    return Semantics(
      label: 'Profile photo of ${user.name}',
      image: true,
      child: ExcludeSemantics(child: child),
    );
  }
}
