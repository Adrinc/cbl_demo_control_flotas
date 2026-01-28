import 'package:flutter/material.dart';
import 'package:nethive_neo/models/models.dart';
import 'package:nethive_neo/theme/theme.dart';

/// Tooltip personalizado que aparece al hacer hover sobre un vehículo en el mapa
class MapTooltip extends StatelessWidget {
  final Vehicle vehicle;
  final Offset position;

  const MapTooltip({
    Key? key,
    required this.vehicle,
    required this.position,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);

    return Positioned(
      left: position.dx,
      top: position.dy - 120,
      child: Material(
        color: Colors.transparent,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 250),
          decoration: BoxDecoration(
            color: theme.cardBackground,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: theme.divider, width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header con ID y estado
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _getStatusColor(theme).withOpacity(0.1),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _getVehicleIcon(),
                      color: _getStatusColor(theme),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      vehicle.id,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: theme.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: _getStatusColor(theme),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        vehicle.status.displayName,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Información del vehículo
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _InfoRow(
                      icon: Icons.person,
                      label: 'Conductor',
                      value: vehicle.driver,
                      theme: theme,
                    ),
                    const SizedBox(height: 6),
                    _InfoRow(
                      icon: Icons.speed,
                      label: 'Velocidad',
                      value: vehicle.speedFormatted,
                      theme: theme,
                    ),
                    const SizedBox(height: 6),
                    _InfoRow(
                      icon: Icons.local_gas_station,
                      label: 'Combustible',
                      value: vehicle.fuelFormatted,
                      theme: theme,
                      valueColor: _getFuelColor(theme),
                    ),
                    if (vehicle.hasAlerts) ...[
                      const SizedBox(height: 6),
                      _InfoRow(
                        icon: Icons.warning,
                        label: 'Alertas',
                        value: '${vehicle.alertIds.length} activas',
                        theme: theme,
                        valueColor: theme.error,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(AppTheme theme) {
    switch (vehicle.status) {
      case VehicleStatus.active:
        return theme.vehicleActive;
      case VehicleStatus.maintenance:
        return theme.vehicleMaintenance;
      case VehicleStatus.stopped:
        return theme.vehicleStopped;
      case VehicleStatus.alert:
        return theme.vehicleAlert;
    }
  }

  Color _getFuelColor(AppTheme theme) {
    if (vehicle.fuel < 20) return theme.error;
    if (vehicle.fuel < 40) return theme.warning;
    return theme.success;
  }

  IconData _getVehicleIcon() {
    switch (vehicle.type) {
      case VehicleType.truck:
        return Icons.local_shipping;
      case VehicleType.van:
        return Icons.airport_shuttle;
      case VehicleType.car:
        return Icons.directions_car;
    }
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final AppTheme theme;
  final Color? valueColor;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.theme,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: theme.textSecondary),
        const SizedBox(width: 6),
        Text(
          '$label:',
          style: TextStyle(
            fontSize: 12,
            color: theme.textSecondary,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: valueColor ?? theme.textPrimary,
          ),
        ),
      ],
    );
  }
}
