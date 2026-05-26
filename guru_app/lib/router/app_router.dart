import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/auth_provider.dart';
import '../features/auth/auth_state.dart';
import '../features/auth/home_screen.dart';
import '../features/auth/onboarding_screen.dart';
import '../features/auth/profile_setup_screen.dart';
import '../features/auth/splash_screen.dart';
import '../features/chat/chat_list_screen.dart';
import '../features/chat/conversation_screen.dart';
import '../features/schedule/my_requests_screen.dart';
import '../features/schedule/schedule_screen.dart';
import '../features/sessions/sessions_screen.dart';
import 'package:shared/shared.dart';

import '../core/call_args.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: _AuthRefreshListenable(ref),
    redirect: (context, state) {
      final loc = state.matchedLocation;
      if (auth.isLoading) return null;

      final value = auth.value ?? const AuthState();

      if (!value.onboardingComplete && loc != '/onboarding') {
        return '/onboarding';
      }
      if (value.onboardingComplete &&
          !value.profileComplete &&
          loc != '/profile-setup') {
        return '/profile-setup';
      }
      if (value.isLoggedIn && (loc == '/' || loc == '/onboarding')) {
        return '/home';
      }
      if (value.isLoggedIn && loc == '/profile-setup') {
        return '/home';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/profile-setup',
        builder: (context, state) => const ProfileSetupScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/chat',
        builder: (context, state) => const ChatListScreen(),
      ),
      GoRoute(
        path: '/chat/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return ConversationScreen(chatId: id);
        },
      ),
      GoRoute(
        path: '/schedule',
        builder: (context, state) => const ScheduleScreen(),
      ),
      GoRoute(
        path: '/requests',
        builder: (context, state) => const MyRequestsScreen(),
      ),
      GoRoute(
        path: '/sessions',
        builder: (context, state) => const SessionsScreen(),
      ),
      GoRoute(
        path: '/prejoin',
        builder: (context, state) {
          final args = state.extra as CallRouteArgs? ??
              guruCallArgs(
                roomId: state.uri.queryParameters['roomId'] ?? 'demo-room',
              );
          return PreJoinScreen(args: args);
        },
      ),
      GoRoute(
        path: '/call',
        builder: (context, state) {
          final args = state.extra as CallRouteArgs? ?? guruCallArgs();
          return InCallScreen(args: args);
        },
      ),
      GoRoute(
        path: '/postcall',
        builder: (context, state) {
          final args = state.extra as CallRouteArgs? ?? guruCallArgs();
          return PostCallScreen(args: args);
        },
      ),
    ],
  );
});

class _AuthRefreshListenable extends ChangeNotifier {
  _AuthRefreshListenable(Ref ref) {
    ref.listen<AsyncValue<AuthState>>(authProvider, (_, __) {
      notifyListeners();
    });
  }
}
