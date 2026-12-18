import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../storage/secure_prefs.dart';
import '../../features/auth/login_screen.dart';
import '../../features/dashboard/home_screen.dart';
import '../../features/applications/applications_screen.dart';
import '../../features/graduates/graduates_screen.dart';
import '../../features/jobs/jobs_screen.dart';
import '../../features/more/more_screen.dart';
import '../../features/portal/public_portal_screen.dart';

final appRouter = GoRouter(
  initialLocation: SecurePrefs.isLoggedIn ? '/home' : '/login',
  routes: [
    GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
    GoRoute(path: '/portal', builder: (_, __) => const PublicPortalScreen()),
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => _MainShellScaffold(shell: shell),
      branches: [
        StatefulShellBranch(routes: [GoRoute(path: '/home', builder: (_, __) => const HomeScreen())]),
        StatefulShellBranch(routes: [GoRoute(path: '/apps', builder: (_, __) => const ApplicationsScreen())]),
        StatefulShellBranch(routes: [GoRoute(path: '/grads', builder: (_, __) => const GraduatesScreen())]),
        StatefulShellBranch(routes: [GoRoute(path: '/jobs', builder: (_, __) => const JobsScreen())]),
        StatefulShellBranch(routes: [GoRoute(path: '/more', builder: (_, __) => const MoreScreen())]),
      ],
    ),
  ],
);

class _MainShellScaffold extends StatelessWidget {
  final StatefulNavigationShell shell;
  const _MainShellScaffold({required this.shell});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: SecurePrefs.sessionVersion,
      builder: (_, __, ___) {
        final visibleBranches = <int>[0];
        final destinations = <NavigationDestination>[
          const NavigationDestination(icon: Icon(Icons.dashboard_rounded), label: 'الرئيسية'),
        ];
        if (SecurePrefs.hasPermission('Applications')) {
          visibleBranches.add(1);
          destinations.add(const NavigationDestination(icon: Icon(Icons.assignment_ind_rounded), label: 'الطلبات'));
        }
        if (SecurePrefs.hasPermission('Graduates')) {
          visibleBranches.add(2);
          destinations.add(const NavigationDestination(icon: Icon(Icons.school_rounded), label: 'الخريجين'));
        }
        if (SecurePrefs.hasPermission('Jobs')) {
          visibleBranches.add(3);
          destinations.add(const NavigationDestination(icon: Icon(Icons.work_rounded), label: 'الوظائف'));
        }
        visibleBranches.add(4);
        destinations.add(const NavigationDestination(icon: Icon(Icons.menu_rounded), label: 'المزيد'));

        final idxInVisible = visibleBranches.indexOf(shell.currentIndex);
        final selectedPos = idxInVisible >= 0 ? idxInVisible : 0;

        return Scaffold(
          body: shell,
          bottomNavigationBar: NavigationBar(
            selectedIndex: selectedPos,
            onDestinationSelected: (idx) => shell.goBranch(visibleBranches[idx]),
            destinations: destinations,
          ),
        );
      },
    );
  }
}
