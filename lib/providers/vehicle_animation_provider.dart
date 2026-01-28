import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import 'package:nethive_neo/models/models.dart';
import 'package:nethive_neo/data/routes_data.dart';

/// Provider para manejar la animación de movimiento de vehículos en el mapa
/// Simula el movimiento suave de vehículos a lo largo de sus rutas asignadas
class VehicleAnimationProvider extends ChangeNotifier {
  /// Velocidad de animación (1x, 2x, 4x)
  double _animationSpeed = 1.0;

  /// Indica si la animación está en ejecución
  bool _isAnimating = false;

  /// Timer para la animación
  Timer? _animationTimer;

  /// Progreso de cada vehículo en su ruta (0.0 a 1.0)
  final Map<String, double> _vehicleProgress = {};

  /// Segmento actual de la ruta para cada vehículo
  final Map<String, int> _vehicleSegment = {};

  /// Dirección (ángulo) de cada vehículo en grados
  final Map<String, double> _vehicleDirection = {};

  /// Posiciones animadas de cada vehículo
  final Map<String, LatLng> _animatedPositions = {};

  // Getters
  double get animationSpeed => _animationSpeed;
  bool get isAnimating => _isAnimating;

  /// Obtiene el progreso de un vehículo en su ruta (0.0 a 1.0)
  double getVehicleProgress(String vehicleId) =>
      _vehicleProgress[vehicleId] ?? 0.0;

  /// Obtiene la dirección (ángulo) de un vehículo en grados
  double getVehicleDirection(String vehicleId) =>
      _vehicleDirection[vehicleId] ?? 0.0;

  /// Obtiene la posición animada de un vehículo
  LatLng? getAnimatedPosition(String vehicleId) =>
      _animatedPositions[vehicleId];

  /// Inicializa el progreso de los vehículos con rutas asignadas
  void initializeVehicles(List<Vehicle> vehicles) {
    for (final vehicle in vehicles) {
      if (vehicle.currentRouteId != null) {
        _vehicleProgress[vehicle.id] = 0.0;
        _vehicleSegment[vehicle.id] = 0;
        _vehicleDirection[vehicle.id] = 0.0;
        _animatedPositions[vehicle.id] = vehicle.position;
      }
    }
    notifyListeners();
  }

  /// Inicia la animación de vehículos
  void startAnimation(List<Vehicle> vehicles) {
    if (_isAnimating) return;

    _isAnimating = true;

    // Inicializar vehículos si es necesario
    if (_vehicleProgress.isEmpty) {
      initializeVehicles(vehicles);
    }

    // Timer que actualiza posiciones cada 50ms
    _animationTimer = Timer.periodic(
      Duration(milliseconds: 50),
      (_) => _updateVehiclePositions(vehicles),
    );

    notifyListeners();
  }

  /// Pausa la animación
  void pauseAnimation() {
    _isAnimating = false;
    _animationTimer?.cancel();
    _animationTimer = null;
    notifyListeners();
  }

  /// Alterna entre pausar y reanudar la animación
  void toggleAnimation(List<Vehicle> vehicles) {
    if (_isAnimating) {
      pauseAnimation();
    } else {
      startAnimation(vehicles);
    }
  }

  /// Cambia la velocidad de animación (1x, 2x, 4x)
  void setAnimationSpeed(double speed) {
    _animationSpeed = speed;
    notifyListeners();
  }

  /// Reinicia la animación desde el inicio
  void resetAnimation(List<Vehicle> vehicles) {
    pauseAnimation();
    _vehicleProgress.clear();
    _vehicleSegment.clear();
    _vehicleDirection.clear();
    _animatedPositions.clear();
    initializeVehicles(vehicles);
  }

  /// Actualiza las posiciones de todos los vehículos en animación
  void _updateVehiclePositions(List<Vehicle> vehicles) {
    for (final vehicle in vehicles) {
      if (vehicle.currentRouteId == null) continue;
      if (vehicle.status != VehicleStatus.active) continue;

      final route = RoutesData.getRouteById(vehicle.currentRouteId!);
      if (route == null || route.waypoints.length < 2) continue;

      // Incremento de progreso basado en velocidad de animación
      final increment = 0.002 * _animationSpeed;
      var progress = _vehicleProgress[vehicle.id] ?? 0.0;
      progress += increment;

      // Si llegó al final, reiniciar al inicio
      if (progress >= 1.0) {
        progress = 0.0;
        _vehicleSegment[vehicle.id] = 0;
      }

      _vehicleProgress[vehicle.id] = progress;

      // Calcular posición interpolada en la ruta
      final position = _interpolatePosition(route.waypoints, progress);
      _animatedPositions[vehicle.id] = position;

      // Calcular dirección basada en el movimiento
      final direction = _calculateDirection(route.waypoints, progress);
      _vehicleDirection[vehicle.id] = direction;
    }

    notifyListeners();
  }

  /// Interpola la posición en la ruta basándose en el progreso (0.0 a 1.0)
  LatLng _interpolatePosition(List<LatLng> waypoints, double progress) {
    if (waypoints.isEmpty) return const LatLng(0, 0);
    if (waypoints.length == 1) return waypoints[0];

    // Calcular en qué segmento de la ruta estamos
    final totalSegments = waypoints.length - 1;
    final segmentProgress = progress * totalSegments;
    final segmentIndex = segmentProgress.floor().clamp(0, totalSegments - 1);
    final localProgress = segmentProgress - segmentIndex;

    // Interpolar entre dos waypoints
    final start = waypoints[segmentIndex];
    final end = waypoints[(segmentIndex + 1).clamp(0, waypoints.length - 1)];

    final lat =
        start.latitude + (end.latitude - start.latitude) * localProgress;
    final lng =
        start.longitude + (end.longitude - start.longitude) * localProgress;

    return LatLng(lat, lng);
  }

  /// Calcula la dirección (ángulo) del vehículo basándose en su movimiento
  double _calculateDirection(List<LatLng> waypoints, double progress) {
    if (waypoints.length < 2) return 0.0;

    // Calcular segmento actual
    final totalSegments = waypoints.length - 1;
    final segmentProgress = progress * totalSegments;
    final segmentIndex = segmentProgress.floor().clamp(0, totalSegments - 1);

    // Obtener puntos del segmento
    final start = waypoints[segmentIndex];
    final end = waypoints[(segmentIndex + 1).clamp(0, waypoints.length - 1)];

    // Calcular ángulo entre los dos puntos
    final dx = end.longitude - start.longitude;
    final dy = end.latitude - start.latitude;

    // Convertir de radianes a grados (0° = Norte, sentido horario)
    final angleRad = -math.atan2(dy, dx);
    final angleDeg = angleRad * 180 / math.pi + 90;

    return angleDeg;
  }

  @override
  void dispose() {
    _animationTimer?.cancel();
    super.dispose();
  }
}
