import 'package:flutter/material.dart';
import 'package:nethive_neo/models/models.dart';
import 'package:nethive_neo/theme/theme.dart';
import 'vehicle_card.dart';

/// Vista de tarjetas para dispositivos móviles
class VehicleMobileCardView extends StatelessWidget {
  final List<Vehicle> vehicles;
  final Function(Vehicle) onVehicleTap;

  const VehicleMobileCardView({
    super.key,
    required this.vehicles,
    required this.onVehicleTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: vehicles.length,
      itemBuilder: (context, index) {
        final vehicle = vehicles[index];
        return VehicleCard(
          vehicle: vehicle,
          onTap: () => onVehicleTap(vehicle),
        );
      },
    );
  }
}
