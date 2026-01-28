import 'package:flutter/material.dart';
import 'package:nethive_neo/models/models.dart';
import 'package:nethive_neo/pages/routes/widgets/route_card.dart';

/// Vista de tarjetas para móviles
class RoutesMobileCardView extends StatelessWidget {
  final List<FleetRoute> routes;
  final Map<String, int> routeVehicleCounts;

  const RoutesMobileCardView({
    super.key,
    required this.routes,
    required this.routeVehicleCounts,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: routes.length,
      itemBuilder: (context, index) {
        final route = routes[index];
        final vehicleCount = routeVehicleCounts[route.id] ?? 0;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: RouteCard(
            route: route,
            vehicleCount: vehicleCount,
          ),
        );
      },
    );
  }
}
