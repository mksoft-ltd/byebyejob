import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'core/constants/app_strings.dart';
import 'providers/entitlement_provider.dart';

class RedundancyToolkitApp extends ConsumerWidget {
  const RedundancyToolkitApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Bring the entitlement up on launch rather than on the first locked
    // screen. Nothing else here needs it, but `EntitlementNotifier.init()` is
    // what subscribes to the store's purchase stream, and `completePurchase` —
    // which is the acknowledgement Google Play waits for — only ever runs from
    // that subscription. A purchase left PENDING (slow card, carrier billing)
    // and cleared while the app was shut would otherwise go unacknowledged on
    // every launch that never opened a Pro screen, and Play auto-refunds an
    // unacknowledged purchase after three days.
    //
    // Selecting a constant keeps the provider alive without rebuilding the
    // whole app each time the store answers.
    ref.watch(entitlementProvider.select((_) => null));

    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: AppStrings.appName,
      theme: AppTheme.lightTheme,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
