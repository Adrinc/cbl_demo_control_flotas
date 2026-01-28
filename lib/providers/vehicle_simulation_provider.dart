import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:nethive_neo/models/models.dart';
import 'package:nethive_neo/data/routes_data.dart';
import 'package:nethive_neo/providers/fleet_provider.dart';

/// Provider para simulación de movimiento de vehículos en tiempo real
/// Maneja la animación de vehículos a lo largo de sus rutas asignadas
class VehicleSimulationProvider extends ChangeNotifier {
  /// Referencia al FleetProvider para actualizar posiciones
  final FleetProvider fleetProvider;

  /// Timer para actualización periódica
  Timer? _simulationTimer;

  /// Estado de la simulación
  bool _isPlaying = false;

  /// Velocidad de simulación (1x, 2x, 4x)
  double _speed = 1.0;

  /// Progreso de cada vehículo en su ruta (vehicleId -> {routeIndex, progress})
  final Map<String, VehicleProgress> _vehicleProgress = {};

  /// Intervalo base de actualización (milisegundos)
  static const int _baseInterval = 1500;

  VehicleSimulationProvider(this.fleetProvider) {
    _initializeVehicleProgress();
  }

  // Getters
  bool get isPlaying => _isPlaying;
  double get speed => _speed;

  /// Inicializa el progreso de vehículos que tienen ruta asignada
  void _initializeVehicleProgress() {
    for (final vehicle in fleetProvider.vehicles) {
      if (vehicle.currentRouteId != null) {
        _vehicleProgress[vehicle.id] = VehicleProgress(
          routeId: vehicle.currentRouteId!,
          currentWaypointIndex: 0,
          progressToNextWaypoint: 0.0,
        );
      }
    }
  }

  /// Inicia la simulación
  void startSimulation() {
    if (_isPlaying) return;

    _isPlaying = true;
    final interval = (_baseInterval / _speed).round();

    _simulationTimer = Timer.periodic(
      Duration(milliseconds: interval),
      (_) => _updateAllVehicles(),
    );

    notifyListeners();
  }

  /// Pausa la simulación
  void pauseSimulation() {
    if (!_isPlaying) return;

    _simulationTimer?.cancel();
    _simulationTimer = null;
    _isPlaying = false;

    notifyListeners();
  }

  /// Cambia la velocidad de simulación
  void setSpeed(double newSpeed) {
    if (newSpeed < 0.5 || newSpeed > 4.0) return;

    final wasPlaying = _isPlaying;

    if (wasPlaying) {
      pauseSimulation();
    }

    _speed = newSpeed;

    if (wasPlaying) {
      startSimulation();
    }

    notifyListeners();
  }

  /// Actualiza la posición de todos los vehículos activos
  void _updateAllVehicles() {
    for (final vehicle in fleetProvider.vehicles) {
      if (vehicle.status == VehicleStatus.active &&
          vehicle.currentRouteId != null) {
        _updateVehiclePosition(vehicle);
      }
    }
  }

  /// Actualiza la posición de un vehículo específico
  void _updateVehiclePosition(Vehicle vehicle) {
    final progress = _vehicleProgress[vehicle.id];
    if (progress == null) return;

    final route = RoutesData.getRouteById(progress.routeId);
    if (route == null) return;

    // Incrementar progreso basado en velocidad del vehículo
    // Vehículos más rápidos avanzan más por tick
    final increment = (vehicle.speed / 100.0) * 0.15 * _speed;
    progress.progressToNextWaypoint += increment;

    // Si llegó al siguiente waypoint
    if (progress.progressToNextWaypoint >= 1.0) {
      progress.currentWaypointIndex++;
      progress.progressToNextWaypoint = 0.0;

      // Si completó la ruta, reiniciar
      if (progress.currentWaypointIndex >= route.waypoints.length - 1) {
        progress.currentWaypointIndex = 0;
        progress.progressToNextWaypoint = 0.0;
      }
    }

    // Calcular nueva posición interpolada
    final newPosition = route.interpolate(
      progress.currentWaypointIndex,
      progress.progressToNextWaypoint,
    );

    // Actualizar en el FleetProvider
    fleetProvider.updateVehiclePosition(vehicle.id, newPosition);
  }

  /// Asigna una nueva ruta a un vehículo e inicia su seguimiento
  void assignRouteToVehicle(String vehicleId, String routeId) {
    final route = RoutesData.getRouteById(routeId);
    if (route == null) return;

    // Actualizar en FleetProvider
    fleetProvider.assignRoute(vehicleId, routeId);

    // Inicializar progreso
    _vehicleProgress[vehicleId] = VehicleProgress(
      routeId: routeId,
      currentWaypointIndex: 0,
      progressToNextWaypoint: 0.0,
    );

    // Si está en simulación, empezar a mover inmediatamente
    if (_isPlaying) {
      final vehicle = fleetProvider.getVehicleById(vehicleId);
      if (vehicle != null) {
        final startPosition = route.waypoints.first;
        fleetProvider.updateVehiclePosition(vehicleId, startPosition);
      }
    }

    notifyListeners();
  }

  /// Quita la ruta de un vehículo
  void removeRouteFromVehicle(String vehicleId) {
    _vehicleProgress.remove(vehicleId);
    fleetProvider.assignRoute(vehicleId, ''); // String vacío = sin ruta
    notifyListeners();
  }

  /// Obtiene el progreso de un vehículo (para debugging o UI)
  VehicleProgress? getVehicleProgress(String vehicleId) {
    return _vehicleProgress[vehicleId];
  }

  /// Resetea toda la simulación
  void resetSimulation() {
    pauseSimulation();
    _vehicleProgress.clear();
    _speed = 1.0;
    _initializeVehicleProgress();
    notifyListeners();
  }

  @override
  void dispose() {
    _simulationTimer?.cancel();
    super.dispose();
  }
}

/// Clase para rastrear el progreso de un vehículo en su ruta
class VehicleProgress {
  final String routeId;
  int currentWaypointIndex;
  double progressToNextWaypoint; // 0.0 a 1.0

  VehicleProgress({
    required this.routeId,
    required this.currentWaypointIndex,
    required this.progressToNextWaypoint,
  });

  /// Obtiene el porcentaje total de la ruta completada
  double getTotalProgress(int totalWaypoints) {
    if (totalWaypoints <= 1) return 0.0;
    return (currentWaypointIndex + progressToNextWaypoint) /
        (totalWaypoints - 1);
  }
}
