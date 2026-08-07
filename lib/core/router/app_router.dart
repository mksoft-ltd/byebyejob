import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/home/home_screen.dart';
import '../../features/calculator/screens/calculator_screen.dart';
import '../../features/offer_comparison/screens/comparison_screen.dart';
import '../../features/eligibility/screens/eligibility_screen.dart';
import '../../features/checklist/screens/checklist_screen.dart';
import '../../features/red_flags/screens/red_flags_screen.dart';
import '../../features/templates/screens/templates_list_screen.dart';
import '../../features/templates/screens/template_editor_screen.dart';
import '../../features/documents/screens/documents_screen.dart';
import '../../features/document_explainer/screens/explainer_screen.dart';
import '../../features/meeting_prep/screens/meeting_prep_screen.dart';
import '../../features/reminders/screens/reminders_screen.dart';
import '../../features/legal/screens/legal_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/paywall/screens/paywall_screen.dart';
import '../../providers/settings_provider.dart';
import '../widgets/main_scaffold.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final settings = ref.watch(settingsProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: settings.onboardingCompleted ? '/' : '/onboarding',
    routes: [
      // Onboarding (outside shell)
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),

      // Main app with bottom navigation
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => MainScaffold(child: child),
        routes: [
          // Home tab
          GoRoute(
            path: '/',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: HomeScreen(),
            ),
          ),

          // Calculator tab
          GoRoute(
            path: '/calculator',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: CalculatorScreen(),
            ),
          ),

          // Documents tab
          GoRoute(
            path: '/documents',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: DocumentsScreen(),
            ),
          ),

          // More tab (settings/tools)
          GoRoute(
            path: '/more',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: MoreScreen(),
            ),
            routes: [
              GoRoute(
                path: 'eligibility',
                builder: (context, state) => const EligibilityScreen(),
              ),
              GoRoute(
                path: 'checklist',
                builder: (context, state) => const ChecklistScreen(),
              ),
              GoRoute(
                path: 'red-flags',
                builder: (context, state) => const RedFlagsScreen(),
              ),
              GoRoute(
                path: 'templates',
                builder: (context, state) => const TemplatesListScreen(),
              ),
              GoRoute(
                path: 'meeting-prep',
                builder: (context, state) => const MeetingPrepScreen(),
              ),
              GoRoute(
                path: 'reminders',
                builder: (context, state) => const RemindersScreen(),
              ),
              GoRoute(
                path: 'legal',
                builder: (context, state) => const LegalScreen(),
              ),
            ],
          ),
        ],
      ),

      // Full-screen routes (outside shell)
      GoRoute(
        path: '/offer-comparison',
        builder: (context, state) => const ComparisonScreen(),
      ),
      GoRoute(
        path: '/template-editor/:templateId',
        builder: (context, state) {
          final templateId = state.pathParameters['templateId']!;
          return TemplateEditorScreen(templateId: templateId);
        },
      ),
      GoRoute(
        path: '/document-explainer',
        builder: (context, state) => const ExplainerScreen(),
      ),
      GoRoute(
        path: '/pro',
        builder: (context, state) => const PaywallScreen(),
      ),
    ],
  );
});

// More screen with tool list
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tools & Resources'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _ToolCard(
            icon: Icons.checklist,
            title: 'Guided Checklist',
            description: 'Step-by-step guidance for your situation',
            onTap: () => context.go('/more/checklist'),
          ),
          _ToolCard(
            icon: Icons.verified_user,
            title: 'Eligibility Check',
            description: 'Check what you may be entitled to',
            onTap: () => context.go('/more/eligibility'),
          ),
          _ToolCard(
            icon: Icons.flag,
            title: 'Red Flags Detector',
            description: 'Identify potential concerns',
            onTap: () => context.go('/more/red-flags'),
          ),
          _ToolCard(
            icon: Icons.description,
            title: 'Letter Templates',
            description: 'Ready-to-use letters and emails',
            onTap: () => context.go('/more/templates'),
          ),
          _ToolCard(
            icon: Icons.groups,
            title: 'Meeting Prep',
            description: 'Prepare for consultations',
            onTap: () => context.go('/more/meeting-prep'),
          ),
          _ToolCard(
            icon: Icons.notifications,
            title: 'Reminders',
            description: 'Track important dates',
            onTap: () => context.go('/more/reminders'),
          ),
          const Divider(height: 32),
          _ToolCard(
            icon: Icons.workspace_premium_outlined,
            title: 'ByeByeJob Pro',
            description: 'One-time unlock, or restore a previous purchase',
            // Pushed, not gone to: /pro sits outside the shell, and the user
            // should come back to this list when they close it.
            onTap: () => context.push('/pro'),
          ),
          _ToolCard(
            icon: Icons.info_outline,
            title: 'Legal & About',
            description: 'Privacy policy, terms, and contact',
            onTap: () => context.go('/more/legal'),
          ),
        ],
      ),
    );
  }
}

class _ToolCard extends StatelessWidget {
  const _ToolCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).primaryColor),
        title: Text(title),
        subtitle: Text(description),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
