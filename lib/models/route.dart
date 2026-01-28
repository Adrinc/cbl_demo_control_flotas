import 'package:latlong2/latlong.dart';

/// Modelo de ruta con waypoints predefinidos
class FleetRoute {
  final String id;
  final String name;
  final List<LatLng> waypoints;
  final String origin;
  final String destination;
  final Duration estimatedTime;
  final double distanceKm;

  const FleetRoute({
    required this.id,
    required this.name,
    required this.waypoints,
    required this.origin,
    required this.destination,
    required this.estimatedTime,
    required this.distanceKm,
  });

  /// Obtiene el número de waypoints en la ruta
  int get waypointCount => waypoints.length;

  /// Obtiene la distancia formateada
  String get distanceFormatted => '${distanceKm.toStringAsFixed(1)} km';

  /// Obtiene el tiempo estimado formateado
  String get timeFormatted {
    final hours = estimatedTime.inHours;
    final minutes = estimatedTime.inMinutes % 60;
    if (hours > 0) {
      return '${hours}h ${minutes}min';
    }
    return '${minutes}min';
  }

  /// Alias para compatibilidad
  String get estimatedTimeFormatted => timeFormatted;

  /// Obtiene un punto específico de la ruta
  LatLng? getWaypoint(int index) {
    if (index < 0 || index >= waypoints.length) return null;
    return waypoints[index];
  }

  /// Calcula la posición interpolada entre dos waypoints
  LatLng interpolate(int startIndex, double progress) {
    if (startIndex < 0 || startIndex >= waypoints.length - 1) {
      return waypoints.last;
    }

    final start = waypoints[startIndex];
    final end = waypoints[startIndex + 1];

    final lat = start.latitude + (end.latitude - start.latitude) * progress;
    final lng = start.longitude + (end.longitude - start.longitude) * progress;

    return LatLng(lat, lng);
  }
}
