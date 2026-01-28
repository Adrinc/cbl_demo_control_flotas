import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:nethive_neo/pages/pages.dart';
import 'package:nethive_neo/pages/fleet_dashboard/fleet_dashboard_page.dart';
import 'package:nethive_neo/services/navigation_service.dart';

/// The route configuration.
final GoRouter router = GoRouter(
  debugLogDiagnostics: true,
  navigatorKey: NavigationService.navigatorKey,
  initialLocation: '/',
  errorBuilder: (context, state) => const PageNotFoundPage(),
  routes: <RouteBase>[
    GoRoute(
      path: '/',
      name: 'dashboard',
      builder: (BuildContext context, GoRouterState state) {
        return const FleetDashboardPage();
      },
    ),
    GoRoute(
      path: '/map',
      name: 'map',
      builder: (BuildContext context, GoRouterState state) {
        // TODO: Implementar vista dedicada de mapa
        return const FleetDashboardPage();
      },
    ),
    GoRoute(
      path: '/vehicles',
      name: 'vehicles',
      builder: (BuildContext context, GoRouterState state) {
        // TODO: Implementar vista de lista de vehículos
        return const FleetDashboardPage();
      },
    ),
    GoRoute(
      path: '/routes',
      name: 'routes',
      builder: (BuildContext context, GoRouterState state) {
        // TODO: Implementar vista de rutas
        return const FleetDashboardPage();
      },
    ),
    GoRoute(
      path: '/alerts',
      name: 'alerts',
      builder: (BuildContext context, GoRouterState state) {
        // TODO: Implementar vista de alertas
        return const FleetDashboardPage();
      },
    ),
    GoRoute(
      path: '/reports',
      name: 'reports',
      builder: (BuildContext context, GoRouterState state) {
        // TODO: Implementar vista de reportes
        return const FleetDashboardPage();
      },
    ),
  ],
);
