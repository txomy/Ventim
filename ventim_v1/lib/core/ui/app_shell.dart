import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppShell extends StatelessWidget {
  final Widget child;
  const AppShell({super.key, required this.child});

  // Hier definierst du, bei welchen Routen KEINE Navbar erscheint
  bool _shouldShowNavBar(String location) {
    const hideFor = [
      '/login',
      '/register',
      '/onboarding',
    ];
    return !hideFor.any((path) => location.startsWith(path));
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();

    return Scaffold(
      body: child,
      bottomNavigationBar: _shouldShowNavBar(location)
          ? BottomNavigationBar(
              currentIndex: _getIndexFromLocation(location),
              onTap: (index) {
                switch (index) {
                  case 0:
                    context.go('/home');
                    break;
                  case 1:
                    context.go('/events');
                    break;
                  case 2:
                    context.go('/profile');
                    break;
                }
              },
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.home),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.event),
                  label: 'Events',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.person),
                  label: 'Profil',
                ),
              ],
            )
          : null,
    );
  }

  int _getIndexFromLocation(String location) {
    if (location.startsWith('/events')) return 1;
    if (location.startsWith('/profile')) return 2;
    return 0;
  }
}
