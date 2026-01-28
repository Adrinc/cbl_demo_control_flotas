import 'package:latlong2/latlong.dart';

/// Tipos de vehículos en la flota
enum VehicleType {
  truck('Camión', 'local_shipping'),
  van('Van', 'airport_shuttle'),
  car('Auto', 'directions_car');

  final String label;
  final String iconName;
  const VehicleType(this.label, this.iconName);

  String get displayName => label;
}

/// Estados posibles de un vehículo
enum VehicleStatus {
  active('Activo', 'activo'),
  maintenance('Mantenimiento', 'mantenimiento'),
  stopped('Detenido', 'detenido'),
  alert('Alerta', 'alerta');

  final String label;
  final String key;
  const VehicleStatus(this.label, this.key);

  String get displayName => label;
}

/// Modelo de vehículo en la flota
class Vehicle {
  final String id;
  final String plate;
  final VehicleType type;
  final VehicleStatus status;
  final LatLng position;
  final double speed; // km/h
  final double fuel; // Porcentaje 0-100
  final String driver;
  final DateTime lastUpdate;
  final List<String> alertIds;
  final String? currentRouteId;

  const Vehicle({
    required this.id,
    required this.plate,
    required this.type,
    required this.status,
    required this.position,
    required this.speed,
    required this.fuel,
    required this.driver,
    required this.lastUpdate,
    this.alertIds = const [],
    this.currentRouteId,
  });

  /// Crea una copia del vehículo con campos actualizados
  Vehicle copyWith({
    String? id,
    String? plate,
    VehicleType? type,
    VehicleStatus? status,
    LatLng? position,
    double? speed,
    double? fuel,
    String? driver,
    DateTime? lastUpdate,
    List<String>? alertIds,
    String? currentRouteId,
  }) {
    return Vehicle(
      id: id ?? this.id,
      plate: plate ?? this.plate,
      type: type ?? this.type,
      status: status ?? this.status,
      position: position ?? this.position,
      speed: speed ?? this.speed,
      fuel: fuel ?? this.fuel,
      driver: driver ?? this.driver,
      lastUpdate: lastUpdate ?? this.lastUpdate,
      alertIds: alertIds ?? this.alertIds,
      currentRouteId: currentRouteId ?? this.currentRouteId,
    );
  }

  /// Verifica si el vehículo está en movimiento
  bool get isMoving => status == VehicleStatus.active && speed > 0;

  /// Verifica si el vehículo tiene alertas activas
  bool get hasAlerts => alertIds.isNotEmpty;

  /// Obtiene el nivel de combustible como string formateado
  String get fuelFormatted => '${fuel.toStringAsFixed(1)}%';

  /// Obtiene la velocidad como string formateado
  String get speedFormatted => '${speed.toStringAsFixed(0)} km/h';

  /// Obtiene la última actualización como string formateado
  String get lastUpdateFormatted {
    final now = DateTime.now();
    final difference = now.difference(lastUpdate);

    if (difference.inMinutes < 1) {
      return 'Hace ${difference.inSeconds}s';
    } else if (difference.inHours < 1) {
      return 'Hace ${difference.inMinutes}m';
    } else if (difference.inDays < 1) {
      return 'Hace ${difference.inHours}h';
    } else {
      return 'Hace ${difference.inDays}d';
    }
  }
}
