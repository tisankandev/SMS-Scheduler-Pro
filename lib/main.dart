import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sms_scheduler_pro/core/theme/theme.dart';
import 'package:sms_scheduler_pro/features/contacts/presentation/contacts_screen.dart';
import 'package:sms_scheduler_pro/features/groups/presentation/groups_screen.dart';
import 'package:sms_scheduler_pro/features/groups/presentation/group_detail_screen.dart';
import 'package:sms_scheduler_pro/features/campaigns/presentation/composer_screen.dart';
import 'package:sms_scheduler_pro/features/campaigns/presentation/campaign_list_screen.dart';
import 'package:sms_scheduler_pro/features/campaigns/presentation/campaign_detail_screen.dart';
import 'package:sms_scheduler_pro/features/templates/presentation/templates_screen.dart';
import 'package:sms_scheduler_pro/features/analytics/presentation/dashboard_screen.dart';
import 'package:sms_scheduler_pro/features/settings/presentation/settings_screen.dart';

import 'package:sms_scheduler_pro/core/services/scheduler_service.dart';

import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AndroidAlarmManager.initialize();
  runApp(const ProviderScope(child: SmsSchedulerApp()));
}

// Router Configuration
final _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const DashboardScreen(),
      routes: [
         GoRoute(
          path: 'settings',
          builder: (context, state) => const SettingsScreen(),
        ),
      ]
    ),
    GoRoute(
      path: '/contacts',
      builder: (context, state) => const ContactsScreen(),
    ),
    GoRoute(
      path: '/groups',
      builder: (context, state) => const GroupsScreen(),
      routes: [
        GoRoute(
          path: ':id',
          builder: (context, state) {
            final id = int.parse(state.pathParameters['id']!);
            return GroupDetailScreen(groupId: id);
          },
        ),
      ],
    ),
    GoRoute(
      path: '/composer',
      builder: (context, state) => const ComposerScreen(),
    ),
    GoRoute(
      path: '/campaigns',
      builder: (context, state) => const CampaignListScreen(),
      routes: [
        GoRoute(
          path: ':id',
          builder: (context, state) {
            final id = int.parse(state.pathParameters['id']!);
            return CampaignDetailScreen(campaignId: id);
          },
        ),
      ],
    ),
    GoRoute(
      path: '/templates',
      builder: (context, state) => const TemplatesScreen(),
    ),
  ],
);

class SmsSchedulerApp extends ConsumerWidget {
  const SmsSchedulerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'SMS Scheduler Pro',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
    );
  }
}
