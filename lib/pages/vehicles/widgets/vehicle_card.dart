import 'package:flutter/material.dart';
import 'package:nethive_neo/models/models.dart';
import 'package:nethive_neo/theme/theme.dart';

/// Tarjeta de vehículo para vista móvil con diseño mejorado y responsivo
class VehicleCard extends StatelessWidget {
  final Vehicle vehicle;
  final VoidCallback onTap;

  const VehicleCard({
    super.key,
    required this.vehicle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final screenWidth = MediaQuery.of(context).size.width;

    // Determinar tipo de vehículo
    String vehicleType = 'Auto';
    if (vehicle.id.startsWith('TRK')) {
      vehicleType = 'Camión';
    } else if (vehicle.id.startsWith('VAN')) {
      vehicleType = 'Furgoneta';
    }

    String imagePath = '/images/autos/';
    switch (vehicleType.toLowerCase()) {
      case 'camión':
        imagePath += 'trk.png';
        break;
      case 'furgoneta':
        imagePath += 'van.png';
        break;
      default:
        imagePath += 'car.png';
        break;
    }

    // Colores según estado
    Color statusColor;
    IconData statusIcon;
    String statusText;
    switch (vehicle.status) {
      case VehicleStatus.active:
        statusColor = theme.success;
        statusIcon = Icons.check_circle;
        statusText = 'Activo';
        break;
      case VehicleStatus.maintenance:
        statusColor = Colors.amber.shade700;
        statusIcon = Icons.build_circle;
        statusText = 'Mantenimiento';
        break;
      case VehicleStatus.stopped:
        statusColor = theme.textSecondary;
        statusIcon = Icons.pause_circle;
        statusText = 'Detenido';
        break;
      case VehicleStatus.alert:
        statusColor = theme.error;
        statusIcon = Icons.warning;
        statusText = 'Alerta';
        break;
    }

    // Ajustar tamaño de imagen según ancho de pantalla
    final bool isVerySmall = screenWidth < 360;
    final imageSize = isVerySmall ? 70.0 : 80.0;
    final cardPadding = isVerySmall ? 12.0 : 16.0;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      color: theme.cardBackground,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: EdgeInsets.all(cardPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Imagen del vehículo con sombra mejorada
                  Container(
                    width: imageSize,
                    height: imageSize,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: statusColor.withOpacity(0.3),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: statusColor.withOpacity(0.15),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Image.asset(
                          imagePath,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(
                              Icons.local_shipping,
                              size: imageSize * 0.5,
                              color: theme.textSecondary,
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: isVerySmall ? 10 : 14),
                  // Información del vehículo
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ID del vehículo
                        Text(
                          vehicle.id,
                          style: TextStyle(
                            fontSize: isVerySmall ? 16 : 18,
                            fontWeight: FontWeight.bold,
                            color: theme.textPrimary,
                            letterSpacing: 0.3,
                          ),
                        ),
                        const SizedBox(height: 4),
                        // Tipo de vehículo con icono
                        Row(
                          children: [
                            Icon(
                              Icons.category,
                              size: isVerySmall ? 12 : 14,
                              color: theme.textSecondary,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                vehicleType,
                                style: TextStyle(
                                  fontSize: isVerySmall ? 12 : 13,
                                  color: theme.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        // Badge de estado mejorado
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: isVerySmall ? 8 : 10,
                            vertical: isVerySmall ? 5 : 6,
                          ),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                statusColor.withOpacity(0.2),
                                statusColor.withOpacity(0.1),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: statusColor.withOpacity(0.4),
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                statusIcon,
                                color: statusColor,
                                size: isVerySmall ? 12 : 14,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                statusText,
                                style: TextStyle(
                                  color: statusColor,
                                  fontWeight: FontWeight.w700,
                                  fontSize: isVerySmall ? 11 : 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: cardPadding),
              Divider(color: theme.divider, height: 1),
              SizedBox(height: cardPadding),
              // Información adicional en grid 2x2
              Row(
                children: [
                  Expanded(
                    child: _InfoItem(
                      theme: theme,
                      icon: Icons.person,
                      label: 'Conductor',
                      value: vehicle.driver ?? 'Sin asignar',
                      isVerySmall: isVerySmall,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _InfoItem(
                      theme: theme,
                      icon: Icons.speed,
                      label: 'Velocidad',
                      value: '${vehicle.speed?.toStringAsFixed(0) ?? '0'} km/h',
                      isVerySmall: isVerySmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _InfoItem(
                      theme: theme,
                      icon: Icons.local_gas_station,
                      label: 'Combustible',
                      value: '${vehicle.fuel?.toStringAsFixed(0) ?? '0'}%',
                      isVerySmall: isVerySmall,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _InfoItem(
                      theme: theme,
                      icon: Icons.location_on,
                      label: 'Ubicación',
                      value:
                          '${vehicle.position.latitude.toStringAsFixed(2)}, ${vehicle.position.longitude.toStringAsFixed(2)}',
                      isVerySmall: isVerySmall,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Item de información con mejor manejo de overflow
class _InfoItem extends StatelessWidget {
  final AppTheme theme;
  final IconData icon;
  final String label;
  final String value;
  final bool isVerySmall;

  const _InfoItem({
    required this.theme,
    required this.icon,
    required this.label,
    required this.value,
    required this.isVerySmall,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isVerySmall ? 8 : 10),
      decoration: BoxDecoration(
        color: theme.surfaceContainer.withOpacity(0.5),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: theme.divider.withOpacity(0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon,
                  size: isVerySmall ? 12 : 14, color: theme.textSecondary),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: isVerySmall ? 9 : 10,
                    color: theme.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: isVerySmall ? 11 : 12,
              color: theme.textPrimary,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ],
      ),
    );
  }
}
