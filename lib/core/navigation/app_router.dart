import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:magic_fit/features/session/presentation/screens/workout_list_screen.dart';
import 'package:magic_fit/features/session/presentation/screens/workout_screen.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const WorkoutListScreen(),
      ),
      GoRoute(
        path: '/session',
        name: 'new-session',
        builder: (context, state) => const WorkoutScreen(),
      ),
      GoRoute(
        path: '/session/:id',
        name: 'edit-session',
        builder: (context, state) {
          final sessionId = state.pathParameters['id'];
          return WorkoutScreen(sessionId: sessionId);
        },
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(child: Text('Page not found: ${state.uri.toString()}')),
    ),
  );
}
