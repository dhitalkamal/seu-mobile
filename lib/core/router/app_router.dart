import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/mode/app_mode_provider.dart';
import 'package:mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:mobile/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:mobile/features/auth/presentation/screens/login_screen.dart';
import 'package:mobile/features/auth/presentation/screens/mfa_screen.dart';
import 'package:mobile/features/auth/presentation/screens/register_screen.dart';
import 'package:mobile/features/auth/presentation/screens/verify_email_screen.dart';
import 'package:mobile/features/events/presentation/screens/event_detail_screen.dart';
import 'package:mobile/features/events/presentation/screens/home_screen.dart';
import 'package:mobile/features/events/presentation/screens/live_event_screen.dart';
import 'package:mobile/features/events/presentation/screens/rate_event_screen.dart';
import 'package:mobile/features/events/presentation/screens/search_screen.dart';
import 'package:mobile/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:mobile/features/profile/presentation/screens/account_screen.dart';
import 'package:mobile/features/registration/presentation/screens/registration_screen.dart';
import 'package:mobile/features/profile/presentation/screens/profile_screen.dart';
import 'package:mobile/features/saved/presentation/screens/saved_screen.dart';
import 'package:mobile/features/scanner/presentation/screens/scanner_screen.dart';
import 'package:mobile/features/tickets/presentation/screens/tickets_screen.dart';
import 'package:mobile/features/checkout/presentation/screens/cart_screen.dart';
import 'package:mobile/features/institutions/presentation/screens/institution_screen.dart';
import 'package:mobile/features/onboarding/presentation/screens/splash_screen.dart';
import 'package:mobile/features/payment/presentation/screens/payment_methods_screen.dart';
import 'package:mobile/features/saved/presentation/screens/following_screen.dart';
import 'package:mobile/features/volunteer/presentation/screens/achievements_screen.dart';
import 'package:mobile/features/volunteer/presentation/screens/volunteer_apply_screen.dart';
import 'package:mobile/features/volunteer/presentation/screens/volunteer_home_screen.dart';
import 'package:mobile/features/volunteer/presentation/screens/volunteer_training_screen.dart';
import 'package:mobile/shell/main_shell.dart';

class Routes {
  // auth
  static const login = '/login';
  static const register = '/register';
  static const verifyEmail = '/verify-email';
  static const forgotPassword = '/forgot-password';
  static const mfa = '/mfa';

  // attendee shell
  static const home = '/home';
  static const search = '/search';
  static const saved = '/saved';
  static const tickets = '/tickets';
  static const profile = '/profile';

  // volunteer shell
  static const volunteerHome = '/volunteer';
  static const volunteerTraining = '/volunteer/training';

  // shared (push routes, no shell)
  static const splash = '/splash';
  static const notifications = '/notifications';
  static const scanner = '/scanner';
  static const achievements = '/volunteer/achievements';
  static const volunteerApply = '/volunteer/apply';
  static String volunteerApplyForRole(String roleId, {required String eventId}) =>
      '/volunteer/apply/$roleId?eventId=$eventId';
  static const account = '/account';
  static const paymentMethods = '/payment-methods';
  static const institution = '/institutions';

  /// Build a URL for the institution screen with organizer name and ID.
  static String institutionRoute({required String name, required String organizerId}) =>
      '/institutions?name=${Uri.encodeComponent(name)}&organizerId=${Uri.encodeComponent(organizerId)}';

  static const following = '/following';
  static String cart(String eventId, String eventTitle) =>
      '/checkout/cart?eventId=$eventId&title=$eventTitle';

  static String registration(String eventId, String eventTitle) =>
      '/events/$eventId/register?title=$eventTitle';

  static String eventDetail(String id) => '/events/$id';
  static String liveEvent(String title, {String? eventId}) =>
      '/events/live?title=$title${eventId != null ? '&eventId=$eventId' : ''}';
  static String rateEvent(String title, {String? eventId}) =>
      "/events/rate?title=${Uri.encodeComponent(title)}${eventId != null ? "&eventId=$eventId" : ""}";
}

// ---------------------------------------------------------------------------
// Notifier that fires whenever auth or mode state changes so GoRouter
// re-evaluates its redirect without being recreated.
// ---------------------------------------------------------------------------
class _RouterNotifier extends ChangeNotifier {
  _RouterNotifier(this._ref) {
    _ref.listen(authProvider, (_, _) => notifyListeners());
    _ref.listen(appModeProvider, (_, _) => notifyListeners());
  }
  final Ref _ref;
}

final _routerNotifierProvider = Provider<_RouterNotifier>(
  (ref) => _RouterNotifier(ref),
);

/// Stable GoRouter - created once, redirect re-runs via refreshListenable.
final routerProvider = Provider<GoRouter>((ref) {
  final notifier = ref.watch(_routerNotifierProvider);

  return GoRouter(
    initialLocation: Routes.home,
    refreshListenable: notifier,
    redirect: (context, state) {
      final authState = ref.read(authProvider);
      final mode = ref.read(appModeProvider).valueOrNull ?? AppMode.attendee;

      // While auth is loading (cold start token check), don't redirect -
      // the current route stays, and the splash/loading widget handles UI.
      if (authState.isLoading) return null;

      // If auth errored (network down, server error) but tokens still exist,
      // also don't redirect - let the error-retry screen handle it.
      if (authState.hasError) return null;

      final isAuth = authState.valueOrNull != null;
      final loc = state.matchedLocation;
      final isOnAuthRoute = loc.startsWith('/login') ||
          loc.startsWith('/register') ||
          loc.startsWith('/verify-email') ||
          loc.startsWith('/forgot-password') ||
          loc.startsWith('/mfa');

      if (!isAuth && !isOnAuthRoute) return Routes.login;
      if (isAuth && isOnAuthRoute) return Routes.home;

      // Redirect to correct home based on mode when at root
      if (isAuth && loc == '/') {
        return mode == AppMode.volunteer ? Routes.volunteerHome : Routes.home;
      }
      return null;
    },
    routes: [
      GoRoute(path: Routes.login, builder: (_, _) => const LoginScreen()),
      GoRoute(path: Routes.register, builder: (_, _) => const RegisterScreen()),
      GoRoute(
        path: Routes.verifyEmail,
        builder: (_, state) => VerifyEmailScreen(email: state.extra as String? ?? ''),
      ),
      GoRoute(path: Routes.forgotPassword, builder: (_, _) => const ForgotPasswordScreen()),
      GoRoute(
        path: Routes.mfa,
        builder: (_, state) => MfaScreen(userId: state.extra as String? ?? ''),
      ),
      // ! static /events/* routes must come before /events/:id to avoid capture
      GoRoute(
        path: '/events/live',
        builder: (_, state) => LiveEventScreen(
          eventTitle: state.uri.queryParameters['title'] ?? 'Event',
          eventId: state.uri.queryParameters['eventId'],
        ),
      ),
      GoRoute(
        path: '/events/rate',
        builder: (_, state) => RateEventScreen(
          eventTitle: state.uri.queryParameters["title"] ?? "Event",
          eventId: state.uri.queryParameters["eventId"],
        ),
      ),
      // ! /events/:id/register must come before /events/:id to avoid capture
      GoRoute(
        path: '/events/:id/register',
        builder: (_, state) => RegistrationScreen(
          eventId: state.pathParameters['id']!,
          eventTitle: state.uri.queryParameters['title'] ?? 'Event',
        ),
      ),
      GoRoute(
        path: '/events/:id',
        builder: (_, state) => EventDetailScreen(eventId: state.pathParameters['id']!),
      ),
      GoRoute(path: Routes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(path: Routes.scanner, builder: (_, _) => const ScannerScreen()),
      GoRoute(path: Routes.notifications, builder: (_, _) => const NotificationsScreen()),
      GoRoute(path: Routes.achievements, builder: (_, _) => const AchievementsScreen()),
      GoRoute(
        path: '${Routes.volunteerApply}/:roleId',
        builder: (_, state) => VolunteerApplyScreen(
          roleId: state.pathParameters['roleId'] ?? '',
          eventId: state.uri.queryParameters['eventId'] ?? '',
        ),
      ),
      GoRoute(path: Routes.account, builder: (_, _) => const AccountScreen()),
      GoRoute(
        path: Routes.institution,
        builder: (_, state) => InstitutionScreen(
          name: state.uri.queryParameters['name'],
          organizerId: state.uri.queryParameters['organizerId'],
        ),
      ),
      GoRoute(path: Routes.following, builder: (_, _) => const FollowingScreen()),
      GoRoute(path: Routes.paymentMethods, builder: (_, _) => const PaymentMethodsScreen()),
      GoRoute(
        path: '/checkout/cart',
        builder: (_, state) => CartScreen(
          eventId: state.uri.queryParameters['eventId'] ?? '',
          eventTitle: state.uri.queryParameters['title'] ?? 'Event',
        ),
      ),
      ShellRoute(
        builder: (_, _, child) => MainShell(child: child),
        routes: [
          // attendee routes
          GoRoute(path: Routes.home, builder: (_, _) => const HomeScreen()),
          GoRoute(path: Routes.search, builder: (_, _) => const SearchScreen()),
          GoRoute(path: Routes.saved, builder: (_, _) => const SavedScreen()),
          GoRoute(path: Routes.tickets, builder: (_, _) => const TicketsScreen()),
          // volunteer routes
          GoRoute(path: Routes.volunteerHome, builder: (_, _) => const VolunteerHomeScreen()),
          GoRoute(path: Routes.volunteerTraining, builder: (_, _) => const VolunteerTrainingScreen()),
          // shared
          GoRoute(path: Routes.profile, builder: (_, _) => const ProfileScreen()),
        ],
      ),
    ],
  );
});
