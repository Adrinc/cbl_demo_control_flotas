import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:nethive_neo/models/models.dart';
import 'package:nethive_neo/theme/theme.dart';

/// Crea un marcador de vehículo con animación suave y rotación
Marker createAnimatedVehicleMarker({
  required BuildContext context,
  required Vehicle vehicle,
  required LatLng position,
  double rotation = 0.0,
  VoidCallback? onTap,
  bool isSelected = false,
}) {
  final theme = AppTheme.of(context);

  return Marker(
    point: position,
    width: isSelected ? 60 : 45,
    height: isSelected ? 60 : 45,
    alignment: Alignment.center,
    child: GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        child: Transform.rotate(
          angle: rotation * math.pi / 180,
          child: _VehicleMarkerContent(
            vehicle: vehicle,
            theme: theme,
            isSelected: isSelected,
          ),
        ),
      ),
    ),
  );
}

class _VehicleMarkerContent extends StatefulWidget {
  final Vehicle vehicle;
  final AppTheme theme;
  final bool isSelected;

  const _VehicleMarkerContent({
    required this.vehicle,
    required this.theme,
    required this.isSelected,
  });

  @override
  State<_VehicleMarkerContent> createState() => _VehicleMarkerContentState();
}

class _VehicleMarkerContentState extends State<_VehicleMarkerContent>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.9, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor();

    return Stack(
      alignment: Alignment.center,
      children: [
        // Efecto de pulso para vehículos activos
        if (widget.vehicle.status == VehicleStatus.active)
          AnimatedBuilder(
            animation: _pulseAnimation,
            builder: (context, child) {
              return Container(
                width: 50 * _pulseAnimation.value,
                height: 50 * _pulseAnimation.value,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: statusColor.withOpacity(0.2),
                ),
              );
            },
          ),

        // Marcador principal
        Container(
          width: widget.isSelected ? 50 : 40,
          height: widget.isSelected ? 50 : 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: statusColor,
            border: Border.all(
              color: Colors.white,
              width: widget.isSelected ? 3 : 2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: widget.isSelected ? 12 : 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(
            _getVehicleIcon(),
            color: Colors.white,
            size: widget.isSelected ? 28 : 22,
          ),
        ),

        // Badge de alerta
        if (widget.vehicle.hasAlerts)
          Positioned(
            top: 0,
            right: 0,
            child: Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.theme.error,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Center(
                child: Text(
                  '${widget.vehicle.alertIds.length}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Color _getStatusColor() {
    switch (widget.vehicle.status) {
      case VehicleStatus.active:
        return widget.theme.vehicleActive;
      case VehicleStatus.maintenance:
        return widget.theme.vehicleMaintenance;
      case VehicleStatus.stopped:
        return widget.theme.vehicleStopped;
      case VehicleStatus.alert:
        return widget.theme.vehicleAlert;
    }
  }

  IconData _getVehicleIcon() {
    switch (widget.vehicle.type) {
      case VehicleType.truck:
        return Icons.local_shipping;
      case VehicleType.van:
        return Icons.airport_shuttle;
      case VehicleType.car:
        return Icons.directions_car;
    }
  }
}
