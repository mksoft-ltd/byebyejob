import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../constants/app_colors.dart';

/// Small "Pro" chip for list rows whose destination is locked, so the lock is
/// visible before the tap rather than after it.
class ProBadge extends StatelessWidget {
  const ProBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.lock, size: 11, color: AppColors.accentDark),
          SizedBox(width: 4),
          Text(
            'Pro',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.accentDark,
            ),
          ),
        ],
      ),
    );
  }
}

/// What a locked feature shows instead of nothing.
///
/// The rule this encodes: a locked screen still has to explain itself and show
/// the user something real. [preview] is the actual content, faded out at the
/// bottom rather than replaced by a placeholder — someone deciding whether
/// £4.99 is worth it should be looking at the thing they would be buying, not
/// at a padlock.
class ProTeaser extends StatelessWidget {
  const ProTeaser({
    super.key,
    required this.title,
    required this.pitch,
    required this.bullets,
    this.preview,
  });

  /// What the locked feature is called.
  final String title;

  /// One or two sentences on what it does for the user.
  final String pitch;

  /// The concrete things Pro gives them here.
  final List<String> bullets;

  /// A genuine sample of the feature's output. Rendered behind a fade so it
  /// reads as "there is more of this", not as a broken screen.
  final Widget? preview;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (preview != null) ...[
          _FadedPreview(child: preview!),
          const SizedBox(height: 20),
        ],
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.surfaceVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.workspace_premium_outlined,
                      color: AppColors.accent),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const ProBadge(),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                pitch,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.45,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              for (final bullet in bullets)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.check, size: 18, color: AppColors.accent),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          bullet,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => context.push('/pro'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: AppColors.textOnPrimary,
                  minimumSize: const Size.fromHeight(52),
                ),
                // No price: the store's localised figure lives on the paywall,
                // and this string ships to every storefront unchanged.
                child: const Text(
                  'See what Pro includes',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Center(
          child: Text(
            'The redundancy calculator and every check stay free.',
            style: TextStyle(fontSize: 12, color: AppColors.textTertiary),
          ),
        ),
      ],
    );
  }
}

/// Shows real content, cut off under a fade to the page background.
class _FadedPreview extends StatelessWidget {
  const _FadedPreview({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Clipped rather than scrollable on purpose: this is a sample, and a
        // preview the user can scroll invites them to try to reach the rest.
        SizedBox(
          height: 260,
          width: double.infinity,
          child: ClipRect(
            child: OverflowBox(
              alignment: Alignment.topCenter,
              maxHeight: double.infinity,
              child: IgnorePointer(child: child),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 120,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.background.withValues(alpha: 0),
                    AppColors.background,
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
