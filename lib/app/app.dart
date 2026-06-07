import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/calendar/batch_generate_page.dart';
import '../features/calendar/calendar_page.dart';
import '../features/calendar/trip_detail_page.dart';
import '../features/onboarding/onboarding_page.dart';
import '../features/profile/profile_page.dart';
import '../features/projects/projects_page.dart';
import '../features/settings/backup_page.dart';
import '../features/settings/holiday_settings_page.dart';
import '../features/settings/import_export_page.dart';
import '../features/stats/distribution_stats_page.dart';
import '../features/stats/overtime_stats_page.dart';
import '../features/stats/stats_page.dart';
import '../models/app_models.dart';
import '../state/trip_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import '../features/calendar/trip_edit_sheet.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final onboarded =
      ref.watch(tripControllerProvider.select((state) => state.onboarded));
  return GoRouter(
    initialLocation: onboarded ? '/calendar' : '/onboarding',
    redirect: (context, state) {
      final path = state.uri.path;
      if (!onboarded && path != '/onboarding') {
        return '/onboarding';
      }
      if (onboarded && path == '/onboarding') {
        return '/calendar';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/onboarding',
        pageBuilder: (context, state) => _noTransitionPage(
          state,
          const OnboardingPage(),
        ),
      ),
      ShellRoute(
        builder: (context, state, child) => _MainTabShell(
          location: state.uri.path,
          child: child,
        ),
        routes: [
          GoRoute(
            path: '/calendar',
            pageBuilder: (context, state) => _noTransitionPage(
              state,
              const CalendarPage(),
            ),
          ),
          GoRoute(
            path: '/stats',
            pageBuilder: (context, state) => _noTransitionPage(
              state,
              const StatsPage(),
            ),
          ),
          GoRoute(
            path: '/projects',
            pageBuilder: (context, state) => _noTransitionPage(
              state,
              const ProjectsPage(),
            ),
          ),
          GoRoute(
            path: '/profile',
            pageBuilder: (context, state) => _noTransitionPage(
              state,
              const ProfilePage(),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/trip/:date',
        pageBuilder: (context, state) {
          final date = DateTime.tryParse(state.pathParameters['date'] ?? '') ??
              DateTime.now();
          return _noTransitionPage(state, TripDetailPage(date: dayOnly(date)));
        },
      ),
      GoRoute(
        path: '/batch-generate',
        pageBuilder: (context, state) => _noTransitionPage(
          state,
          const BatchGeneratePage(),
        ),
      ),
      GoRoute(
        path: '/stats/city',
        pageBuilder: (context, state) => _noTransitionPage(
          state,
          const DistributionStatsPage(kind: DistributionKind.city),
        ),
      ),
      GoRoute(
        path: '/stats/project',
        pageBuilder: (context, state) => _noTransitionPage(
          state,
          const DistributionStatsPage(kind: DistributionKind.project),
        ),
      ),
      GoRoute(
        path: '/stats/overtime',
        pageBuilder: (context, state) => _noTransitionPage(
          state,
          const OvertimeStatsPage(),
        ),
      ),
      GoRoute(
        path: '/settings/import-export',
        pageBuilder: (context, state) => _noTransitionPage(
          state,
          const ImportExportPage(),
        ),
      ),
      GoRoute(
        path: '/settings/backup',
        pageBuilder: (context, state) => _noTransitionPage(
          state,
          const BackupPage(),
        ),
      ),
      GoRoute(
        path: '/settings/holidays',
        pageBuilder: (context, state) => _noTransitionPage(
          state,
          const HolidaySettingsPage(),
        ),
      ),
    ],
  );
});

NoTransitionPage<void> _noTransitionPage(GoRouterState state, Widget child) {
  return NoTransitionPage<void>(key: state.pageKey, child: child);
}

class _MainTabShell extends ConsumerWidget {
  const _MainTabShell({
    required this.location,
    required this.child,
  });

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(tripControllerProvider);
    return Scaffold(
      body: child,
      bottomNavigationBar: AppBottomNav(
        currentIndex: _tabIndex(location),
        onCreate: () => showTripEditSheet(
          context,
          date: state.selectedDay,
          record: state.recordOn(state.selectedDay),
        ),
      ),
    );
  }

  int _tabIndex(String location) {
    if (location.startsWith('/stats')) {
      return 1;
    }
    if (location.startsWith('/projects')) {
      return 2;
    }
    if (location.startsWith('/profile')) {
      return 3;
    }
    return 0;
  }
}

class TravelCalendarApp extends ConsumerWidget {
  const TravelCalendarApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: '出差日历',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      locale: const Locale('zh', 'CN'),
      supportedLocales: const [Locale('zh', 'CN'), Locale('en', 'US')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);
        return MediaQuery(
          data: mediaQuery.copyWith(textScaler: const TextScaler.linear(0.9)),
          child: child ?? const SizedBox.shrink(),
        );
      },
      routerConfig: router,
    );
  }
}
