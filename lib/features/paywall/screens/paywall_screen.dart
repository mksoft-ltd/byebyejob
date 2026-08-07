import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_info.dart';
import '../../../providers/entitlement_provider.dart';

/// One honest offer: a single payment, restorable, and the calculator stays
/// free for anyone who closes this screen.
///
/// No countdown, no struck-through "was" price, nothing pre-ticked. Someone
/// reading this has just lost their job — the app has to be useful before it
/// asks them for money, which is why every number they need to check their
/// payout is on the free side of the table below.
class PaywallScreen extends ConsumerStatefulWidget {
  const PaywallScreen({super.key});

  @override
  ConsumerState<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends ConsumerState<PaywallScreen> {
  String? _shownError;

  @override
  Widget build(BuildContext context) {
    final entitlement = ref.watch(entitlementProvider);

    // A purchase that is declined or abandoned resolves on the store's stream,
    // long after the tap that started it returned, so the message has to reach
    // the user this way rather than as a return value.
    final error = entitlement.errorMessage;
    if (error != null && error != _shownError) {
      _shownError = error;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _notify(context, error);
        ref.read(entitlementProvider.notifier).acknowledgeError();
        _shownError = null;
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppInfo.proDisplayName),
        leading: IconButton(
          icon: const Icon(Icons.close),
          tooltip: 'Close',
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            const _Hero(),
            const SizedBox(height: 24),
            if (entitlement.isPro)
              const _AlreadyUnlocked()
            else ...[
              const _ComparisonTable(),
              const SizedBox(height: 20),
              const _Reassurance(),
              const SizedBox(height: 24),
              _BuyButton(entitlement: entitlement),
              if (entitlement.isPending) ...[
                const SizedBox(height: 10),
                const _PendingNotice(),
              ],
              const SizedBox(height: 4),
              _RestoreButton(entitlement: entitlement),
              const SizedBox(height: 12),
              const _SmallPrint(),
            ],
            const SizedBox(height: 8),
            const _PrivacyLink(),
          ],
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 76,
          height: 76,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.primary.withValues(alpha: 0.1),
          ),
          child: const Icon(
            Icons.workspace_premium_outlined,
            size: 36,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'The paperwork half,\nfor one payment',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 22,
            height: 1.3,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          // No currency figure here on purpose: this screen ships to every
          // storefront in one English string, so a "£4.99" quoted to a US or
          // eurozone user is simply wrong.
          'An hour of an employment solicitor costs many times more. Pro is a '
          'one-time unlock, not a subscription.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
        ),
      ],
    );
  }
}

/// The free-vs-Pro split, stated plainly. Everything needed to work out what
/// you are owed sits in the free column on purpose — this app exists for people
/// who have just been made redundant, and a calculator behind a paywall would
/// be indefensible.
class _ComparisonTable extends StatelessWidget {
  const _ComparisonTable();

  static const _rows = <(String, bool)>[
    ('Redundancy and severance calculator', false),
    ('Tax and National Insurance breakdown', false),
    ('Eligibility and red-flag checks', false),
    ('Checklist, meeting prep and reminders', false),
    ('Export your calculation as a PDF', true),
    ('Letter and email templates', true),
    ('Compare an offer against statutory', true),
    ('Plain-English clause explainer', true),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.surfaceVariant),
      ),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Expanded(child: SizedBox()),
              SizedBox(
                width: 52,
                child: Text(
                  'Free',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ),
              SizedBox(
                width: 52,
                child: Text(
                  'Pro',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.accent,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 18),
          for (final (label, proOnly) in _rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 52,
                    child: Icon(
                      proOnly ? Icons.remove : Icons.check,
                      size: 20,
                      color:
                          proOnly ? AppColors.textTertiary : AppColors.accent,
                    ),
                  ),
                  const SizedBox(
                    width: 52,
                    child: Icon(Icons.check, size: 20, color: AppColors.accent),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Reassurance extends StatelessWidget {
  const _Reassurance();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.surfaceVariant),
      ),
      padding: const EdgeInsets.all(16),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lock_outline, size: 22, color: AppColors.accent),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'One payment. No subscription.',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 6),
                // Deliberately a claim about the user's own data rather than
                // about the network: the release binary carries store billing,
                // so "never touches the internet" would be false. What is true
                // is that nothing the user types is uploaded anywhere.
                Text(
                  'No ads, no account, nothing to cancel. Your figures, '
                  'documents and letters stay on this phone — ByeByeJob never '
                  'uploads them.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BuyButton extends ConsumerWidget {
  const _BuyButton({required this.entitlement});

  final EntitlementState entitlement;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FilledButton(
      onPressed: entitlement.isBusy
          ? null
          : () => ref.read(entitlementProvider.notifier).purchase(),
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.textOnPrimary,
        minimumSize: const Size.fromHeight(56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: entitlement.isBusy
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.4,
                color: AppColors.textOnPrimary,
              ),
            )
          // No price means the store has not answered yet. "Unlock Pro" on its
          // own is the honest label — the alternative is printing a figure and
          // a currency this user may never be charged, which Play rejects.
          : Text(
              entitlement.price == null
                  ? 'Unlock Pro'
                  : 'Unlock Pro — ${entitlement.price}',
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
    );
  }
}

/// What a purchase the store has taken on but not settled looks like.
///
/// Play holds slow payment methods here — cash at a kiosk, some carrier billing
/// — and it can sit for days. The buy button is a spinner throughout, so without
/// this the screen is an unexplained dead end and the obvious reading is that
/// the app has hung and the money has gone somewhere.
class _PendingNotice extends StatelessWidget {
  const _PendingNotice();

  @override
  Widget build(BuildContext context) {
    final store = !kIsWeb && Platform.isIOS ? 'the App Store' : 'Google Play';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.surfaceVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.schedule, size: 20, color: AppColors.accent),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Your payment is still going through with $store. Pro unlocks by '
              'itself as soon as it clears — you can close this screen, and the '
              'calculator works in the meantime.',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RestoreButton extends ConsumerWidget {
  const _RestoreButton({required this.entitlement});

  final EntitlementState entitlement;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TextButton(
      onPressed: entitlement.isBusy
          ? null
          : () async {
              final message =
                  await ref.read(entitlementProvider.notifier).restore();
              if (!context.mounted) return;
              _notify(context, message ?? 'Your purchase has been restored.');
            },
      child: const Text('Restore purchase'),
    );
  }
}

class _AlreadyUnlocked extends StatelessWidget {
  const _AlreadyUnlocked();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.4)),
      ),
      child: const Column(
        children: [
          Icon(Icons.check_circle, size: 36, color: AppColors.accent),
          SizedBox(height: 12),
          Text(
            'Pro is active',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'PDF export, letter templates, offer comparison and the clause '
            'explainer are unlocked on this device. Thank you for buying it.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _SmallPrint extends StatelessWidget {
  const _SmallPrint();

  @override
  Widget build(BuildContext context) {
    final store = !kIsWeb && Platform.isIOS ? 'App Store' : 'Google Play';
    return Text(
      'A one-time purchase billed through your $store account. There is no '
      'subscription to cancel, and the redundancy calculator stays free '
      'without it.',
      textAlign: TextAlign.center,
      style: const TextStyle(color: AppColors.textTertiary, fontSize: 12),
    );
  }
}

/// The second of the app's two privacy-policy links, the other being
/// More → Legal & About. It is here because this screen is the in-app
/// purchase's review screenshot on both stores, so a reviewer checking Apple
/// 5.1.1(i) is already looking at it.
class _PrivacyLink extends StatelessWidget {
  const _PrivacyLink();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: TextButton(
        onPressed: () async {
          final uri = Uri.parse(AppInfo.privacyPolicyUrl);
          if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
            if (!context.mounted) return;
            _notify(context, 'Could not open the privacy policy.');
          }
        },
        child: const Text(
          'Privacy Policy',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
      ),
    );
  }
}

void _notify(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message)),
  );
}
