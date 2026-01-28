import 'package:flutter/material.dart';
import 'package:nethive_neo/models/models.dart';
import 'package:nethive_neo/theme/theme.dart';

/// Marcador personalizado para mostrar vehículos en el mapa
/// Cambia de color según el estado del vehículo
class VehicleMarker extends StatelessWidget {
  final Vehicle vehicle;
  final bool isSelected;
  final VoidCallback? onTap;
  final bool showLabel;

  const VehicleMarker({
    super.key,
    required this.vehicle,
    this.isSelected = false,
    this.onTap,
    this.showLabel = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final statusColor = _getStatusColor(theme);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            // Pulso animado para vehículo seleccionado
            if (isSelected)
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.8, end: 1.2),
                duration: const Duration(milliseconds: 800),
                curve: Curves.easeInOut,
                builder: (context, scale, child) {
                  return Transform.scale(
                    scale: scale,
                    child: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: statusColor.withOpacity(0.2),
                      ),
                    ),
                  );
                },
                onEnd: () {
                  // Reiniciar animación
                  if (isSelected) {
                    // La animación se repite automáticamente con TweenAnimationBuilder
                  }
                },
              ),

            // Marcador principal
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: statusColor,
                shape: BoxShape.circle,
                border: Border.all(
                  color:
                      isSelected ? Colors.white : statusColor.withOpacity(0.5),
                  width: isSelected ? 3 : 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                  if (isSelected)
                    BoxShadow(
                      color: statusColor.withOpacity(0.5),
                      blurRadius: 12,
                      spreadRadius: 2,
                    ),
                ],
              ),
              child: Center(
                child: Icon(
                  _getVehicleIcon(),
                  size: 20,
                  color: Colors.white,
                ),
              ),
            ),

            // Badge de alerta si tiene alertas
            if (vehicle.hasAlerts)
              Positioned(
                top: -2,
                right: -2,
                child: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: theme.vehicleAlert,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.warning,
                      size: 8,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

            // Etiqueta con ID del vehículo
            if (showLabel || isSelected)
              Positioned(
                top: -24,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: theme.cardBackground,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: statusColor, width: 1),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Text(
                    vehicle.id,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: theme.textPrimary,
                    ),
                  ),
                ),
              ),

            // Indicador de dirección (flecha) si está en movimiento
            if (vehicle.isMoving)
              Positioned(
                bottom: -8,
                child: CustomPaint(
                  size: const Size(12, 8),
                  painter: _DirectionArrowPainter(color: statusColor),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Obtiene el color según el estado del vehículo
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

  /// Obtiene el icono según el tipo de vehículo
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

/// Painter para dibujar una flecha de dirección
class _DirectionArrowPainter extends CustomPainter {
  final Color color;

  _DirectionArrowPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(size.width / 2, size.height) // Punta
      ..lineTo(0, 0) // Izquierda
      ..lineTo(size.width, 0) // Derecha
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Variante compacta del marcador (para zoom alejado)
class VehicleMarkerCompact extends StatelessWidget {
  final Vehicle vehicle;
  final VoidCallback? onTap;

  const VehicleMarkerCompact({
    super.key,
    required this.vehicle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final statusColor = _getStatusColor(theme);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          color: statusColor,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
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
}

/// Marcador agrupado para múltiples vehículos en la misma área
class VehicleClusterMarker extends StatelessWidget {
  final int vehicleCount;
  final VoidCallback? onTap;

  const VehicleClusterMarker({
    super.key,
    required this.vehicleCount,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: theme.primary,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: Text(
            vehicleCount.toString(),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
