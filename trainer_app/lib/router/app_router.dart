import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/auth_provider.dart';
import '../features/auth/auth_state.dart';
import '../features/auth/home_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/splash_screen.dart';
import '../features/chat/trainer_chat_screen.dart';
import '../features/members/members_list_screen.dart';
import '../features/requests/requests_screen.dart';
import 'package:shared/shared.dart';

import '../core/call_args.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(trainerAuthProvider);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: _TrainerAuthRefresh(ref),
    redirect: (context, state) {
      final loc = state.matchedLocation;
      if (auth.isLoading) return null;

      final value = auth.value ?? const TrainerAuthState();
      final isAuthRoute = loc == '/' || loc == '/login';

      if (!value.isLoggedIn && !isAuthRoute && loc != '/login') {
        return '/login';
      }
      if (value.isLoggedIn && (loc == '/' || loc == '/login')) {
        return '/home';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const TrainerSplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const TrainerLoginScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const TrainerHomeScreen(),
      ),
      GoRoute(
        path: '/members',
        builder: (context, state) => const MembersListScreen(),
      ),
      GoRoute(
        path: '/chat/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return TrainerChatScreen(memberId: id);
        },
      ),
      GoRoute(
        path: '/requests',
        builder: (context, state) => const TrainerRequestsScreen(),
      ),
      GoRoute(
        path: '/sessions',
        builder: (context, state) => const _StubScreen(title: 'Sessions'),
      ),
      GoRoute(
        path: '/prejoin',
        builder: (context, state) {
          final args = state.extra as CallRouteArgs? ??
              trainerCallArgs(
                roomId: state.uri.queryParameters['roomId'] ?? 'demo-room',
              );
          return PreJoinScreen(args: args);
        },
      ),
      GoRoute(
        path: '/call',
        builder: (context, state) {
          final args = state.extra as CallRouteArgs? ?? trainerCallArgs();
          return InCallScreen(args: args);
        },
      ),
      GoRoute(
        path: '/postcall',
        builder: (context, state) {
          final args = state.extra as CallRouteArgs? ?? trainerCallArgs();
          return PostCallScreen(args: args);
        },
      ),
    ],
  );
});

class _TrainerAuthRefresh extends ChangeNotifier {
  _TrainerAuthRefresh(Ref ref) {
    ref.listen<AsyncValue<TrainerAuthState>>(trainerAuthProvider, (_, __) {
      notifyListeners();
    });
  }
}

class _StubScreen extends StatelessWidget {
  const _StubScreen({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(child: Text('$title — coming soon')),
    );
  }
}
