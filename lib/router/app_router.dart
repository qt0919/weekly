import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/app_providers.dart';
import '../screens/onboarding_screen.dart';
import '../screens/weekly_overview_screen.dart';
import '../screens/daily_log_screen.dart';
import '../screens/weekly_review_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/focus_timer_screen.dart';
import '../screens/terms_of_use_screen.dart';
import '../screens/privacy_policy_screen.dart';

// GoRouter provider
final routerProvider = Provider<GoRouter>((ref) {
  final hasCompletedOnboardingAsync = ref.watch(hasCompletedOnboardingProvider);

  return GoRouter(
    initialLocation: '/weekly',
    redirect: (context, state) {
      // Check if we're still loading
      if (hasCompletedOnboardingAsync is AsyncLoading) {
        return null; // Let it load
      }

      // Check if onboarding is completed
      final hasCompletedOnboarding = hasCompletedOnboardingAsync.value ?? false;
      
      final isOnOnboarding = state.matchedLocation == '/onboarding';

      // If not completed onboarding and not on onboarding screen, redirect to onboarding
      if (!hasCompletedOnboarding && !isOnOnboarding) {
        return '/onboarding';
      }

      // If completed onboarding and on onboarding screen, redirect to weekly
      if (hasCompletedOnboarding && isOnOnboarding) {
        return '/weekly';
      }

      return null; // No redirect needed
    },
    routes: [
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/weekly',
        name: 'weekly',
        builder: (context, state) => const WeeklyOverviewScreen(),
      ),
      GoRoute(
        path: '/day/:date',
        name: 'day',
        builder: (context, state) {
          final date = state.pathParameters['date']!;
          return DailyLogScreen(date: date);
        },
      ),
      GoRoute(
        path: '/review/:weekStart',
        name: 'review',
        builder: (context, state) {
          final weekStart = state.pathParameters['weekStart']!;
          return WeeklyReviewScreen(weekStart: weekStart);
        },
      ),
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/focus-timer',
        name: 'focus-timer',
        builder: (context, state) => const FocusTimerScreen(),
      ),
      GoRoute(
        path: '/terms',
        name: 'terms',
        builder: (context, state) => const TermsOfUseScreen(),
      ),
      GoRoute(
        path: '/privacy',
        name: 'privacy',
        builder: (context, state) => const PrivacyPolicyScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Error')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text('Page not found: ${state.uri}'),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.go('/weekly'),
              child: const Text('返回首页'),
            ),
          ],
        ),
      ),
    ),
  );
});
