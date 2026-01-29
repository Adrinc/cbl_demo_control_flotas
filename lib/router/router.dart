import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:nethive_neo/pages/pages.dart';
import 'package:nethive_neo/pages/fleet_dashboard/fleet_dashboard_page.dart';
import 'package:nethive_neo/services/navigation_service.dart';
import 'package:nethive_neo/widgets/app_layout.dart';
import 'package:nethive_neo/widgets/page_transition.dart';

/// The route configuration.
final GoRouter router = GoRouter(
  debugLogDiagnostics: true,
  navigatorKey: NavigationService.navigatorKey,
  initialLocation: '/',
  errorBuilder: (context, state) => const AppLayout(child: PageNotFoundPage()),
  routes: <RouteBase>[
    GoRoute(
      path: '/',
      name: 'dashboard',
      pageBuilder: (BuildContext context, GoRouterState state) {
        return CustomTransitionPage(
          key: state.pageKey,
          child: const AppLayout(child: FleetDashboardPage()),
          transitionsBuilder: PageTransitions.fadeTransition,
        );
      },
    ),
    GoRoute(
      path: '/map',
      name: 'map',
      pageBuilder: (BuildContext context, GoRouterState state) {
        return CustomTransitionPage(
          key: state.pageKey,
          child: const AppLayout(child: FleetDashboardPage()),
          transitionsBuilder: PageTransitions.fadeTransition,
        );
      },
    ),
    GoRoute(
      path: '/vehicles',
      name: 'vehicles',
      pageBuilder: (BuildContext context, GoRouterState state) {
        return CustomTransitionPage(
          key: state.pageKey,
          child: const AppLayout(child: VehiclesPage()),
          transitionsBuilder: PageTransitions.fadeTransition,
        );
      },
    ),
    GoRoute(
      path: '/routes',
      name: 'routes',
      pageBuilder: (BuildContext context, GoRouterState state) {
        return CustomTransitionPage(
          key: state.pageKey,
          child: const AppLayout(child: RoutesPage()),
          transitionsBuilder: PageTransitions.fadeTransition,
        );
      },
    ),
    GoRoute(
      path: '/alerts',
      name: 'alerts',
      pageBuilder: (BuildContext context, GoRouterState state) {
        return CustomTransitionPage(
          key: state.pageKey,
          child: const AppLayout(child: AlertsPage()),
          transitionsBuilder: PageTransitions.fadeTransition,
        );
      },
    ),
    GoRoute(
      path: '/reports',
      name: 'reports',
      pageBuilder: (BuildContext context, GoRouterState state) {
        return CustomTransitionPage(
          key: state.pageKey,
          child: const AppLayout(child: ReportsPage()),
          transitionsBuilder: PageTransitions.fadeTransition,
        );
      },
    ),
  ],
);
