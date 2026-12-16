import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/alerts/alert_detail_screen.dart';
import '../../features/alerts/alerts_screen.dart';
import '../../features/area_details/area_details_screen.dart';
import '../../features/authentication/auth_provider.dart';
import '../../features/authentication/forgot_password_screen.dart';
import '../../features/authentication/login_screen.dart';
import '../../features/authentication/register_screen.dart';
import '../../features/awareness/article_screen.dart';
import '../../features/awareness/awareness_screen.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/health_map/health_map_screen.dart';
import '../../features/notifications/notification_preferences_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/onboarding/splash_screen.dart';
import '../../features/onboarding/welcome_screen.dart';
import '../../features/profile/edit_profile_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/risk_analysis/risk_analysis_screen.dart';
import '../../features/settings/info_screens.dart';
import '../../features/settings/settings_provider.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/symptom_history/history_detail_screen.dart';
import '../../features/symptom_history/history_screen.dart';
import '../../features/symptom_reporting/report_review_screen.dart';
import '../../features/symptom_reporting/report_screen.dart';
import '../../features/symptom_reporting/report_success_screen.dart';
import '../widgets/app_shell.dart';

/// Route paths in one place.
class Routes {
  Routes._();
  static const splash = '/splash';
  static const welcome = '/welcome';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const register = '/register';
  static const forgot = '/forgot-password';
  static const home = '/home';
  static const report = '/report';
  static const reportReview = '/report/review';
  static const reportSuccess = '/report/success';
  static const map = '/map';
  static const alerts = '/alerts';
  static const profile = '/profile';
  static const editProfile = '/profile/edit';
  static const history = '/history';
  static const analysis = '/analysis';
  static const awareness = '/awareness';
  static const settings = '/settings';
  static const notificationPrefs = '/settings/notifications';
  static const privacy = '/settings/privacy';
  static const data = '/settings/data';
  static const about = '/settings/about';
  static const help = '/settings/help';

  static String area(String id) => '/area/$id';
  static String alert(String id) => '/alerts/$id';
  static String article(String id) => '/awareness/$id';
  static String historyItem(String id) => '/history/$id';
}

const _publicPaths = {
  Routes.splash,
  Routes.welcome,
  Routes.onboarding,
  Routes.login,
  Routes.register,
  Routes.forgot,
};
const _authPaths = {
  Routes.welcome,
  Routes.onboarding,
  Routes.login,
  Routes.register,
  Routes.forgot,
};

final _rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(authProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: Routes.splash,
    refreshListenable: refresh,
    redirect: (context, state) {
      final path = state.uri.path;
      final signedIn = ref.read(authProvider) != null;
      if (!signedIn && !_publicPaths.contains(path)) {
        return ref.read(settingsProvider).onboardingDone
            ? Routes.login
            : Routes.welcome;
      }
      if (signedIn && _authPaths.contains(path)) return Routes.home;
      return null;
    },
    routes: [
      GoRoute(path: Routes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(path: Routes.welcome, builder: (_, _) => const WelcomeScreen()),
      GoRoute(
        path: Routes.onboarding,
        builder: (_, _) => const OnboardingScreen(),
      ),
      GoRoute(path: Routes.login, builder: (_, _) => const LoginScreen()),
      GoRoute(path: Routes.register, builder: (_, _) => const RegisterScreen()),
      GoRoute(
        path: Routes.forgot,
        builder: (_, _) => const ForgotPasswordScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.home,
                builder: (_, _) => const DashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.report,
                builder: (_, _) => const ReportScreen(),
                routes: [
                  GoRoute(
                    path: 'review',
                    parentNavigatorKey: _rootKey,
                    builder: (_, _) => const ReportReviewScreen(),
                  ),
                  GoRoute(
                    path: 'success',
                    parentNavigatorKey: _rootKey,
                    builder: (_, s) =>
                        ReportSuccessScreen(reportId: s.extra as String?),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.map,
                builder: (_, _) => const HealthMapScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.alerts,
                builder: (_, _) => const AlertsScreen(),
                routes: [
                  GoRoute(
                    path: ':id',
                    parentNavigatorKey: _rootKey,
                    builder: (_, s) =>
                        AlertDetailScreen(id: s.pathParameters['id']!),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.profile,
                builder: (_, _) => const ProfileScreen(),
                routes: [
                  GoRoute(
                    path: 'edit',
                    parentNavigatorKey: _rootKey,
                    builder: (_, _) => const EditProfileScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: Routes.history,
        builder: (_, _) => const HistoryScreen(),
        routes: [
          GoRoute(
            path: ':id',
            builder: (_, s) => HistoryDetailScreen(id: s.pathParameters['id']!),
          ),
        ],
      ),
      GoRoute(
        path: '/area/:id',
        builder: (_, s) => AreaDetailsScreen(id: s.pathParameters['id']!),
      ),
      GoRoute(
        path: Routes.analysis,
        builder: (_, _) => const RiskAnalysisScreen(),
      ),
      GoRoute(
        path: Routes.awareness,
        builder: (_, _) => const AwarenessScreen(),
        routes: [
          GoRoute(
            path: ':id',
            builder: (_, s) => ArticleScreen(id: s.pathParameters['id']!),
          ),
        ],
      ),
      GoRoute(
        path: Routes.settings,
        builder: (_, _) => const SettingsScreen(),
        routes: [
          GoRoute(
            path: 'notifications',
            builder: (_, _) => const NotificationPreferencesScreen(),
          ),
          GoRoute(path: 'privacy', builder: (_, _) => const PrivacyScreen()),
          GoRoute(
            path: 'data',
            builder: (_, _) => const DataManagementScreen(),
          ),
          GoRoute(path: 'about', builder: (_, _) => const AboutScreen()),
          GoRoute(path: 'help', builder: (_, _) => const HelpScreen()),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Page not found')),
      body: Center(
        child: TextButton(
          onPressed: () => context.go(Routes.home),
          child: const Text('Go to Home'),
        ),
      ),
    ),
  );
});
