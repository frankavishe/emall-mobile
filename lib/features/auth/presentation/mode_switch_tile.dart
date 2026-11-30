import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../domain/app_mode.dart';
import '../domain/auth_state.dart';
import 'app_mode_provider.dart';
import 'auth_controller.dart';

/// Switches a vendor between Seller and Shop modes (navigation.md "Vendor
/// switching"). Renders nothing for users who are not vendors.
class ModeSwitchTile extends ConsumerWidget {
  const ModeSwitchTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider).value;
    if (auth is! AuthAuthenticated || !auth.user.isVendor) {
      return const SizedBox.shrink();
    }
    final user = auth.user;
    final mode = ref.watch(appModeProvider);
    final toShopping = mode == AppMode.seller;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: Icon(
          toShopping ? Icons.shopping_bag_outlined : Icons.storefront_outlined,
        ),
        title: Text(toShopping ? 'Switch to shopping' : 'Switch to selling'),
        trailing: const Icon(Icons.swap_horiz),
        onTap: () {
          final next = toShopping ? AppMode.shopper : AppMode.seller;
          ref.read(appModeProvider.notifier).set(next);
          context.go(homeFor(user, next));
        },
      ),
    );
  }
}
