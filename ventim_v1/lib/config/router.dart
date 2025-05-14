// import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:ventim_v1/core/ui/app_shell.dart';
import 'package:ventim_v1/features/home/presentation/screens/home_screen.dart';
import 'package:ventim_v1/features/search/presentation/screens/search_screen.dart';

import 'package:ventim_v1/features/user/presentation/screens/login_screen.dart';
import 'package:ventim_v1/features/user/presentation/screens/profile_screen.dart';
import 'package:ventim_v1/features/user/presentation/screens/choose_username_screen.dart';
import 'package:ventim_v1/features/user/presentation/screens/upload_profile_image_screen.dart';

import 'package:ventim_v1/features/events/presentation/screens/event_feed_screen.dart';
import 'package:ventim_v1/features/events/presentation/screens/create_open_ventim_screen.dart';
import 'package:ventim_v1/features/events/presentation/screens/create_friends_ventim_screen.dart';
import 'package:ventim_v1/features/events/presentation/screens/create_private_ventim_screen.dart';
// import 'package:ventim_v1/features/events/presentation/screens/event_detail_screen.dart';

import 'package:ventim_v1/features/friends/presentation/screens/friends_screen.dart';
import 'package:ventim_v1/features/friends/presentation/screens/friend_requests_screen.dart';
import 'package:ventim_v1/features/user/presentation/screens/user_profile_screen.dart';

// import 'package:ventim_v1/features/search/presentation/screens/search_screen.dart';

final router = GoRouter(
  initialLocation: '/login',
  debugLogDiagnostics: true,

  // 🔐 Auth-Redirect
    redirect: (context, state) {
    final user = FirebaseAuth.instance.currentUser;
    final isLoggedIn = user != null;
    final isLoggingIn = state.uri.path == '/login';

    if (!isLoggedIn && !isLoggingIn) {
      return '/login';
    }

    if (isLoggedIn && isLoggingIn) {
      return '/home';
    }

    return null;
  },


  routes: [
    GoRoute(
      path: '/login',
      name: 'login',
      builder: (context, state) => const LoginScreen(),
    ),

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
        GoRoute(
          path: '/friends',
          name: 'friends',
          builder: (context, state) => const FriendsScreen(),
        ),
        GoRoute(
          path: '/friendRequests',
          name: 'friendRequests',
          builder: (context, state) => const FriendRequestsScreen(),
        ),
        GoRoute(
          path: '/setupUsername',
          builder: (context, state) => const ChooseUsernameScreen(),
        ),
        GoRoute(
          path: '/setupProfileImage',
          builder: (context, state) => const UploadProfileImageScreen(),
        ),
      ],
    ),

    GoRoute(
      path: '/createVentimOpen',
      name: 'createVentimOpen',
      builder: (context, state) => const CreateOpenVentimScreen(),
    ),
    GoRoute(
      path: '/createVentimFriends',
      name: 'createVentimFriends',
      builder: (context, state) => const CreateFriendsVentimScreen(),
    ),
    GoRoute(
      path: '/createVentimPrivate',
      name: 'createVentimPrivate',
      builder: (context, state) => const CreatePrivateVentimScreen(),
    ),
    GoRoute(
      path: '/search',
      builder: (context, state) => const SearchScreen(),
    ),
    GoRoute(
      path: '/userProfile/:userId',
      builder: (context, state) {
        final userId = state.pathParameters['userId']!;
        return UserProfileScreen(userId: userId);
      },
    ),


    // GoRoute(
    //   path: '/ventim/:id',
    //   builder: (context, state) {
    //     final ventimId = state.params['id']!;
    //     return VentimDetailScreen(eventId: ventimId);
    //   },
    // ),
    // GoRoute(
    //   path: '/official/:id',
    //   builder: (context, state) {
    //     final officialId = state.params['id']!;
    //     return OfficialDetailScreen(eventId: officialId);
    //   },
    // ),
  ]
);
