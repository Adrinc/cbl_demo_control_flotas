import 'package:flutter/material.dart';
import 'package:nethive_neo/models/models.dart';
import 'package:nethive_neo/theme/theme.dart';

/// Card de vehículo para lista lateral o grid
/// Muestra información compacta: ID, estado, velocidad, combustible
class VehicleListItem extends StatelessWidget {
  /// Datos del vehículo
  final Vehicle vehicle;

  /// Callback al hacer click
  final VoidCallback? onTap;

  /// Si está seleccionado actualmente
  final bool isSelected;

  /// Si debe mostrar vista compacta
  final bool compact;

  const VehicleListItem({
    Key? key,
    required this.vehicle,
    this.onTap,
    this.isSelected = false,
    this.compact = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: EdgeInsets.all(compact ? 10 : 12),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.primaryColor.withOpacity(0.1)
              : theme.secondaryBackground,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? theme.primaryColor : theme.tertiaryBackground,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: ID + Status Badge
            Row(
              children: [
                // Ícono del tipo de vehículo
                _buildVehicleTypeIcon(theme),
                const SizedBox(width: 8),

                // ID del vehículo
                Expanded(
                  child: Text(
                    vehicle.id,
                    style: TextStyle(
                      fontSize: compact ? 14 : 16,
                      fontWeight: FontWeight.bold,
                      color: theme.primaryText,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),

                // Badge de estado
                _buildStatusBadge(theme),
              ],
            ),

            if (!compact) ...[
              const SizedBox(height: 8),

              // Placa
              Text(
                vehicle.plate,
                style: TextStyle(
                  fontSize: 12,
                  color: theme.secondaryText,
                ),
              ),

              const SizedBox(height: 8),

              // Métricas: Velocidad y Combustible
              Row(
                children: [
                  // Velocidad
                  Expanded(
                    child: _buildMetric(
                      theme,
                      icon: Icons.speed,
                      label: 'Velocidad',
                      value: vehicle.speedFormatted,
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Combustible
                  Expanded(
                    child: _buildMetric(
                      theme,
                      icon: Icons.local_gas_station,
                      label: 'Combustible',
                      value: vehicle.fuelFormatted,
                      color: _getFuelColor(vehicle.fuel, theme),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              // Conductor
              Row(
                children: [
                  Icon(
                    Icons.person_outline,
                    size: 14,
                    color: theme.tertiaryText,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      vehicle.driver,
                      style: TextStyle(
                        fontSize: 11,
                        color: theme.tertiaryText,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),

              // Alertas si tiene
              if (vehicle.hasAlerts) ...[
                const SizedBox(height: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                    color: theme.error.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        size: 12,
                        color: theme.error,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${vehicle.alertIds.length} alerta${vehicle.alertIds.length > 1 ? 's' : ''}',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: theme.error,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildVehicleTypeIcon(AppTheme theme) {
    IconData iconData;
    switch (vehicle.type) {
      case VehicleType.truck:
        iconData = Icons.local_shipping;
        break;
      case VehicleType.van:
        iconData = Icons.airport_shuttle;
        break;
      case VehicleType.car:
        iconData = Icons.directions_car;
        break;
    }

    return Icon(
      iconData,
      size: compact ? 18 : 22,
      color: theme.primaryColor,
    );
  }

  Widget _buildStatusBadge(AppTheme theme) {
    Color statusColor;
    switch (vehicle.status) {
      case VehicleStatus.active:
        statusColor = theme.vehicleActive;
        break;
      case VehicleStatus.maintenance:
        statusColor = theme.vehicleMaintenance;
        break;
      case VehicleStatus.stopped:
        statusColor = theme.vehicleStopped;
        break;
      case VehicleStatus.alert:
        statusColor = theme.vehicleAlert;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.2),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: statusColor,
              shape: BoxShape.circle,
            ),
          ),
          if (!compact) ...[
            const SizedBox(width: 4),
            Text(
              vehicle.status.label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: statusColor,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMetric(
    AppTheme theme, {
    required IconData icon,
    required String label,
    required String value,
    Color? color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              icon,
              size: 12,
              color: theme.tertiaryText,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: theme.tertiaryText,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: color ?? theme.primaryText,
          ),
        ),
      ],
    );
  }

  Color _getFuelColor(double fuel, AppTheme theme) {
    if (fuel < 20) return theme.error;
    if (fuel < 40) return theme.warning;
    return theme.success;
  }
}

/// Versión compacta para vista de lista densa
class VehicleListItemCompact extends StatelessWidget {
  final Vehicle vehicle;
  final VoidCallback? onTap;

  const VehicleListItemCompact({
    Key? key,
    required this.vehicle,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return VehicleListItem(
      vehicle: vehicle,
      onTap: onTap,
      compact: true,
    );
  }
}
