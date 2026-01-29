import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nethive_neo/providers/fleet_provider.dart';
import 'package:nethive_neo/providers/map_controller_provider.dart';
import 'package:nethive_neo/models/models.dart';
import 'package:nethive_neo/theme/theme.dart';
import 'package:nethive_neo/data/routes_data.dart';

/// Drawer/Panel de detalles de un vehículo específico
/// Muestra información completa, alertas y acciones
class VehicleDetailDrawer extends StatelessWidget {
  final String vehicleId;
  final VoidCallback? onClose;

  const VehicleDetailDrawer({
    super.key,
    required this.vehicleId,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final fleetProvider = context.watch<FleetProvider>();
    final vehicle = fleetProvider.getVehicleById(vehicleId);

    if (vehicle == null) {
      return _buildErrorState(context, theme);
    }

    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 768;

    return Container(
      width: isMobile ? double.infinity : 400,
      constraints: BoxConstraints(
        maxHeight: isMobile
            ? MediaQuery.of(context).size.height * 0.8
            : double.infinity,
      ),
      decoration: BoxDecoration(
        color: theme.cardBackground,
        borderRadius: isMobile
            ? const BorderRadius.vertical(top: Radius.circular(20))
            : null,
        boxShadow: !isMobile
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 20,
                  offset: const Offset(-4, 0),
                ),
              ]
            : null,
      ),
      child: Column(
        children: [
          // Handle para arrastrar (mobile)
          if (isMobile)
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: theme.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),

          // Header
          _buildHeader(context, theme, vehicle),

          Divider(height: 1, color: theme.divider),

          // Contenido
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Estado y tipo
                  _buildStatusSection(theme, vehicle),
                  const SizedBox(height: 24),

                  // Información principal
                  _buildInfoSection(theme, vehicle),
                  const SizedBox(height: 24),

                  // Ruta actual
                  if (vehicle.currentRouteId != null) ...[
                    _buildRouteSection(theme, vehicle),
                    const SizedBox(height: 24),
                  ],

                  // Alertas
                  if (vehicle.hasAlerts) ...[
                    _buildAlertsSection(context, theme, vehicle),
                    const SizedBox(height: 24),
                  ],

                  // Acciones rápidas
                  _buildActionsSection(context, theme, vehicle),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, AppTheme theme) {
    return Container(
      width: 400,
      padding: const EdgeInsets.all(40),
      color: theme.cardBackground,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline, size: 64, color: theme.error),
          const SizedBox(height: 16),
          Text(
            'Vehículo no encontrado',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: theme.textPrimary,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: onClose ?? () {},
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppTheme theme, Vehicle vehicle) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          // Imagen del vehículo
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _getStatusColor(theme, vehicle).withOpacity(0.3),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: _getStatusColor(theme, vehicle).withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Image.asset(
                  _getVehicleImagePath(vehicle),
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(
                      _getVehicleIcon(vehicle),
                      size: 32,
                      color: _getStatusColor(theme, vehicle),
                    );
                  },
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          // ID y placa
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  vehicle.id,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: theme.textPrimary,
                  ),
                ),
                Text(
                  vehicle.plate,
                  style: TextStyle(
                    fontSize: 14,
                    color: theme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          // Botón cerrar
          IconButton(
            icon: Icon(Icons.close, color: theme.textSecondary),
            onPressed: onClose ?? () {},
          ),
        ],
      ),
    );
  }

  Widget _buildStatusSection(AppTheme theme, Vehicle vehicle) {
    return Row(
      children: [
        Expanded(
          child: _StatusChip(
            label: vehicle.status.displayName,
            color: _getStatusColor(theme, vehicle),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatusChip(
            label: vehicle.type.displayName,
            color: theme.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoSection(AppTheme theme, Vehicle vehicle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Información',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: theme.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        _InfoRow(
          icon: Icons.person,
          label: 'Conductor',
          value: vehicle.driver,
          theme: theme,
        ),
        const SizedBox(height: 12),
        _InfoRow(
          icon: Icons.speed,
          label: 'Velocidad',
          value: vehicle.speedFormatted,
          theme: theme,
        ),
        const SizedBox(height: 12),
        _InfoRow(
          icon: Icons.local_gas_station,
          label: 'Combustible',
          value: vehicle.fuelFormatted,
          valueColor: _getFuelColor(theme, vehicle.fuel),
          theme: theme,
        ),
        const SizedBox(height: 12),
        _InfoRow(
          icon: Icons.access_time,
          label: 'Última actualización',
          value: vehicle.lastUpdateFormatted,
          theme: theme,
        ),
        const SizedBox(height: 12),
        _InfoRow(
          icon: Icons.location_on,
          label: 'Posición',
          value:
              '${vehicle.position.latitude.toStringAsFixed(5)}, ${vehicle.position.longitude.toStringAsFixed(5)}',
          theme: theme,
        ),
      ],
    );
  }

  Widget _buildRouteSection(AppTheme theme, Vehicle vehicle) {
    final route = RoutesData.getRouteById(vehicle.currentRouteId!);
    if (route == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.route, size: 18, color: theme.routeColor),
            const SizedBox(width: 8),
            Text(
              'Ruta Actual',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: theme.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.routeColor.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: theme.routeColor.withOpacity(0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                route.name,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: theme.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              _RouteInfoRow(
                icon: Icons.location_on,
                label: route.origin,
                theme: theme,
              ),
              const SizedBox(height: 8),
              _RouteInfoRow(
                icon: Icons.flag,
                label: route.destination,
                theme: theme,
              ),
              const SizedBox(height: 8),
              _RouteInfoRow(
                icon: Icons.straighten,
                label: route.distanceFormatted,
                theme: theme,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAlertsSection(
      BuildContext context, AppTheme theme, Vehicle vehicle) {
    final fleetProvider = context.watch<FleetProvider>();
    final vehicleAlerts = fleetProvider.alerts
        .where((alert) => alert.vehicleId == vehicle.id && !alert.isResolved)
        .toList();

    if (vehicleAlerts.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.warning_amber, size: 18, color: theme.vehicleAlert),
            const SizedBox(width: 8),
            Text(
              'Alertas (${vehicleAlerts.length})',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: theme.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...vehicleAlerts.map((alert) => _AlertItem(
              alert: alert,
              theme: theme,
              onResolve: () {
                fleetProvider.resolveAlert(alert.id);
              },
            )),
      ],
    );
  }

  Widget _buildActionsSection(
      BuildContext context, AppTheme theme, Vehicle vehicle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Acciones rápidas',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: theme.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        _ActionButton(
          icon: Icons.my_location,
          label: 'Centrar en mapa',
          onTap: () {
            final mapProvider = context.read<MapControllerProvider>();
            mapProvider.centerOnVehicle(vehicle.position);
            if (onClose != null) onClose!();
          },
          theme: theme,
        ),
        const SizedBox(height: 12),
        _ActionButton(
          icon: Icons.info_outline,
          label: 'Ver detalles completos',
          onTap: () {
            // TODO: Navegar a página de detalle completo
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Función en desarrollo')),
            );
          },
          theme: theme,
        ),
      ],
    );
  }

  Color _getStatusColor(AppTheme theme, Vehicle vehicle) {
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

  IconData _getVehicleIcon(Vehicle vehicle) {
    switch (vehicle.type) {
      case VehicleType.truck:
        return Icons.local_shipping;
      case VehicleType.van:
        return Icons.airport_shuttle;
      case VehicleType.car:
        return Icons.directions_car;
    }
  }

  String _getVehicleImagePath(Vehicle vehicle) {
    switch (vehicle.type) {
      case VehicleType.truck:
        return './images/autos/trk.png';
      case VehicleType.van:
        return './images/autos/van.png';
      case VehicleType.car:
        return './images/autos/car.png';
    }
  }

  Color _getFuelColor(AppTheme theme, double fuel) {
    if (fuel < 20) return theme.vehicleAlert;
    if (fuel < 40) return theme.vehicleMaintenance;
    return theme.vehicleActive;
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusChip({
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  final AppTheme theme;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: theme.textSecondary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: theme.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: valueColor ?? theme.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RouteInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final AppTheme theme;

  const _RouteInfoRow({
    required this.icon,
    required this.label,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: theme.routeColor),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: theme.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

class _AlertItem extends StatelessWidget {
  final Alert alert;
  final AppTheme theme;
  final VoidCallback onResolve;

  const _AlertItem({
    required this.alert,
    required this.theme,
    required this.onResolve,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _getSeverityColor().withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _getSeverityColor().withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getSeverityColor(),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  alert.severity.displayName.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                alert.type.displayName,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: theme.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            alert.message,
            style: TextStyle(
              fontSize: 13,
              color: theme.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            alert.timeAgo,
            style: TextStyle(
              fontSize: 11,
              color: theme.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: onResolve,
            icon: const Icon(Icons.check_circle, size: 16),
            label: const Text('Resolver'),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            ),
          ),
        ],
      ),
    );
  }

  Color _getSeverityColor() {
    switch (alert.severity) {
      case AlertSeverity.low:
        return Colors.blue;
      case AlertSeverity.medium:
        return Colors.orange;
      case AlertSeverity.high:
        return Colors.deepOrange;
      case AlertSeverity.critical:
        return Colors.red;
    }
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final AppTheme theme;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: theme.primary.withOpacity(0.05),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Icon(icon, size: 20, color: theme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: theme.primary,
                  ),
                ),
              ),
              Icon(Icons.arrow_forward_ios, size: 14, color: theme.primary),
            ],
          ),
        ),
      ),
    );
  }
}
