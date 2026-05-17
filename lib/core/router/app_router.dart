import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sansaar_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:sansaar_mobile/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:sansaar_mobile/features/auth/presentation/screens/login_screen.dart';
import 'package:sansaar_mobile/features/auth/presentation/screens/mfa_screen.dart';
import 'package:sansaar_mobile/features/auth/presentation/screens/register_screen.dart';
import 'package:sansaar_mobile/features/auth/presentation/screens/verify_email_screen.dart';
import 'package:sansaar_mobile/features/events/presentation/screens/event_detail_screen.dart';
import 'package:sansaar_mobile/features/events/presentation/screens/search_screen.dart';
import 'package:sansaar_mobile/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:sansaar_mobile/features/profile/presentation/screens/profile_screen.dart';
import 'package:sansaar_mobile/features/scanner/presentation/screens/scanner_screen.dart';
import 'package:sansaar_mobile/features/tickets/presentation/screens/tickets_screen.dart';
import 'package:sansaar_mobile/shell/main_shell.dart';
import 'package:sansaar_mobile/features/events/presentation/screens/home_screen.dart';

/// Route name constants.
class Routes {
  static const login = '/login';
  static const register = '/register';
  static const verifyEmail = '/verify-email';
  static const forgotPassword = '/forgot-password';
  static const mfa = '/mfa';

  static const home = '/home';
  static const search = '/search';
  static const tickets = '/tickets';
  static const notifications = '/notifications';
  static const profile = '/profile';
  static const scanner = '/scanner';

  static String eventDetail(String id) => '/events/$id';
}

/// Builds and provides the router, refreshing on auth state changes.
final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: Routes.home,
    redirect: (context, state) {
      final isLoading = authState.isLoading;
      if (isLoading) return null;

      final isAuth = authState.valueOrNull != null;
      final isOnAuthRoute = state.matchedLocation.startsWith('/login') ||
          state.matchedLocation.startsWith('/register') ||
          state.matchedLocation.startsWith('/verify-email') ||
          state.matchedLocation.startsWith('/forgot-password') ||
          state.matchedLocation.startsWith('/mfa');

      if (!isAuth && !isOnAuthRoute) return Routes.login;
      if (isAuth && isOnAuthRoute) return Routes.home;
      return null;
    },
    routes: [
      // auth routes
      GoRoute(path: Routes.login, builder: (_, __) => const LoginScreen()),
      GoRoute(path: Routes.register, builder: (_, __) => const RegisterScreen()),
      GoRoute(
        path: Routes.verifyEmail,
        builder: (_, state) {
          final email = state.extra as String? ?? '';
          return VerifyEmailScreen(email: email);
        },
      ),
      GoRoute(path: Routes.forgotPassword, builder: (_, __) => const ForgotPasswordScreen()),
      GoRoute(
        path: Routes.mfa,
        builder: (_, state) {
          final userId = state.extra as String? ?? '';
          return MfaScreen(userId: userId);
        },
      ),

      // event detail (accessible from shell)
      GoRoute(
        path: '/events/:id',
        builder: (_, state) => EventDetailScreen(eventId: state.pathParameters['id']!),
      ),

      // scanner (full-screen, no shell)
      GoRoute(path: Routes.scanner, builder: (_, __) => const ScannerScreen()),

      // main shell with bottom nav
      ShellRoute(
        builder: (_, __, child) => MainShell(child: child),
        routes: [
          GoRoute(path: Routes.home, builder: (_, __) => const HomeScreen()),
          GoRoute(path: Routes.search, builder: (_, __) => const SearchScreen()),
          GoRoute(path: Routes.tickets, builder: (_, __) => const TicketsScreen()),
          GoRoute(path: Routes.notifications, builder: (_, __) => const NotificationsScreen()),
          GoRoute(path: Routes.profile, builder: (_, __) => const ProfileScreen()),
        ],
      ),
    ],
  );
});
