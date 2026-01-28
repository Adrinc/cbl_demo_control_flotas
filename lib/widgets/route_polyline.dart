import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:nethive_neo/data/routes_data.dart';
import 'package:nethive_neo/theme/theme.dart';

/// Widget para dibujar rutas (polylines) en el mapa
/// Muestra el trayecto que sigue un vehículo
class RoutePolyline extends StatelessWidget {
  final String routeId;
  final bool isSelected;
  final double strokeWidth;
  final bool showStartEnd;

  const RoutePolyline({
    super.key,
    required this.routeId,
    this.isSelected = false,
    this.strokeWidth = 3.0,
    this.showStartEnd = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final route = RoutesData.getRouteById(routeId);

    if (route == null) return const SizedBox.shrink();

    return Stack(
      children: [
        // Línea de la ruta
        PolylineLayer(
          polylines: [
            Polyline(
              points: route.waypoints,
              strokeWidth: isSelected ? strokeWidth + 2 : strokeWidth,
              color: isSelected
                  ? theme.routeColor
                  : theme.routeColor.withOpacity(0.6),
              borderStrokeWidth: isSelected ? 1.5 : 0,
              borderColor: isSelected ? Colors.white : Colors.transparent,
            ),
          ],
        ),

        // Marcadores de inicio y fin (opcional)
        if (showStartEnd)
          MarkerLayer(
            markers: [
              // Marcador de inicio
              Marker(
                point: route.waypoints.first,
                width: 30,
                height: 30,
                child: _RouteEndpointMarker(
                  icon: Icons.play_arrow,
                  color: theme.success,
                  label: 'Inicio',
                ),
              ),
              // Marcador de fin
              Marker(
                point: route.waypoints.last,
                width: 30,
                height: 30,
                child: _RouteEndpointMarker(
                  icon: Icons.flag,
                  color: theme.error,
                  label: 'Destino',
                ),
              ),
            ],
          ),
      ],
    );
  }
}

/// Marcador para inicio/fin de ruta
class _RouteEndpointMarker extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;

  const _RouteEndpointMarker({
    required this.icon,
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Container(
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(
          icon,
          size: 16,
          color: Colors.white,
        ),
      ),
    );
  }
}

/// Widget para dibujar múltiples rutas a la vez
class MultipleRoutesPolyline extends StatelessWidget {
  final List<String> routeIds;
  final String? selectedRouteId;
  final double strokeWidth;

  const MultipleRoutesPolyline({
    super.key,
    required this.routeIds,
    this.selectedRouteId,
    this.strokeWidth = 3.0,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: routeIds.map((routeId) {
        return RoutePolyline(
          routeId: routeId,
          isSelected: routeId == selectedRouteId,
          strokeWidth: strokeWidth,
        );
      }).toList(),
    );
  }
}

/// Widget para mostrar información de una ruta
class RouteInfoCard extends StatelessWidget {
  final String routeId;
  final VoidCallback? onClose;

  const RouteInfoCard({
    super.key,
    required this.routeId,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final route = RoutesData.getRouteById(routeId);

    if (route == null) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardBackground,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Encabezado con título y botón cerrar
          Row(
            children: [
              Icon(Icons.route, size: 20, color: theme.routeColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  route.name,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: theme.textPrimary,
                  ),
                ),
              ),
              if (onClose != null)
                IconButton(
                  icon: Icon(Icons.close, size: 20, color: theme.textSecondary),
                  onPressed: onClose,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
            ],
          ),
          const SizedBox(height: 12),

          // Información de la ruta
          _InfoRow(
            icon: Icons.location_on,
            label: 'Origen',
            value: route.origin,
            theme: theme,
          ),
          const SizedBox(height: 8),
          _InfoRow(
            icon: Icons.flag,
            label: 'Destino',
            value: route.destination,
            theme: theme,
          ),
          const SizedBox(height: 8),
          _InfoRow(
            icon: Icons.straighten,
            label: 'Distancia',
            value: route.distanceFormatted,
            theme: theme,
          ),
          const SizedBox(height: 8),
          _InfoRow(
            icon: Icons.access_time,
            label: 'Tiempo est.',
            value: route.estimatedTimeFormatted,
            theme: theme,
          ),
          const SizedBox(height: 8),
          _InfoRow(
            icon: Icons.alt_route,
            label: 'Puntos',
            value: '${route.waypoints.length} waypoints',
            theme: theme,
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
  final AppTheme theme;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: theme.textSecondary),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(
            fontSize: 13,
            color: theme.textSecondary,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: theme.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
