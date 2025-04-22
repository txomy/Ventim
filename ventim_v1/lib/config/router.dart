import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:ventim_v1/core/ui/app_shell.dart';
import 'package:ventim_v1/features/home/presentation/screens/home_screen.dart';
import 'package:ventim_v1/features/user/presentation/screens/login_screen.dart';
import 'package:ventim_v1/features/user/presentation/screens/profile_screen.dart';
import 'package:ventim_v1/features/events/presentation/screens/event_feed_screen.dart';

// Globaler Router
final GoRouter router = GoRouter(
  initialLocation: '/login',
  debugLogDiagnostics: true,
  routes: [

    // Screens ohne Navigation Bar (z. B. Login)
    GoRoute(
      path: '/login',
      name: 'login',
      builder: (context, state) => const LoginScreen(),
    ),

    // Screens mit Navigation Bar (Home, Events, Profile)
    ShellRoute(
      builder: (context, state, child) => AppShell(child: child),
      routes: [
        GoRoute(
          path: '/home',
          name: 'home',
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: '/events',
          name: 'events',
          builder: (context, state) => const EventFeedScreen(),
        ),
        GoRoute(
          path: '/profile',
          name: 'profile',
          builder: (context, state) => const ProfileScreen(),
        ),
      ],
    ),
  ],
);
