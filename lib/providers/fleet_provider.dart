import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import 'package:nethive_neo/models/models.dart';
import 'package:nethive_neo/data/mock_data.dart';

/// Provider principal para gestión de la flota
/// Maneja el estado de los vehículos, alertas y KPIs
class FleetProvider extends ChangeNotifier {
  /// Lista de vehículos (copia mutable de mock data)
  List<Vehicle> _vehicles = List.from(mockVehicles);

  /// Lista de alertas activas
  List<Alert> _alerts = List.from(mockAlerts);

  /// KPIs actuales de la flota
  FleetKPIs _kpis = mockFleetKPIs;

  // Getters públicos
  List<Vehicle> get vehicles => _vehicles;
  List<Alert> get alerts => _alerts;
  FleetKPIs get kpis => _kpis;

  /// Obtiene vehículos filtrados por estado
  List<Vehicle> get activeVehicles =>
      _vehicles.where((v) => v.status == VehicleStatus.active).toList();

  List<Vehicle> get maintenanceVehicles =>
      _vehicles.where((v) => v.status == VehicleStatus.maintenance).toList();

  List<Vehicle> get stoppedVehicles =>
      _vehicles.where((v) => v.status == VehicleStatus.stopped).toList();

  List<Vehicle> get alertVehicles =>
      _vehicles.where((v) => v.status == VehicleStatus.alert).toList();

  /// Obtiene alertas no resueltas
  List<Alert> get unresolvedAlerts =>
      _alerts.where((a) => !a.isResolved).toList();

  /// Obtiene alertas críticas
  List<Alert> get criticalAlerts =>
      _alerts.where((a) => a.isCritical && !a.isResolved).toList();

  /// Obtiene un vehículo por ID
  Vehicle? getVehicleById(String id) {
    try {
      return _vehicles.firstWhere((v) => v.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Actualiza el estado de un vehículo
  void updateVehicleStatus(String vehicleId, VehicleStatus newStatus) {
    final index = _vehicles.indexWhere((v) => v.id == vehicleId);
    if (index != -1) {
      _vehicles[index] = _vehicles[index].copyWith(
        status: newStatus,
        lastUpdate: DateTime.now(),
        // Si se pone en mantenimiento o detenido, velocidad = 0
        speed: (newStatus == VehicleStatus.maintenance ||
                newStatus == VehicleStatus.stopped)
            ? 0.0
            : _vehicles[index].speed,
      );
      _updateKPIs();
      notifyListeners();
    }
  }

  /// Actualiza la posición de un vehículo
  void updateVehiclePosition(String vehicleId, LatLng newPosition,
      {double? newSpeed}) {
    final index = _vehicles.indexWhere((v) => v.id == vehicleId);
    if (index != -1) {
      _vehicles[index] = _vehicles[index].copyWith(
        position: newPosition,
        lastUpdate: DateTime.now(),
        speed: newSpeed ?? _vehicles[index].speed,
      );
      notifyListeners();
    }
  }

  /// Asigna una ruta a un vehículo
  void assignRoute(String vehicleId, String routeId) {
    final index = _vehicles.indexWhere((v) => v.id == vehicleId);
    if (index != -1) {
      _vehicles[index] = _vehicles[index].copyWith(
        currentRouteId: routeId,
        status: VehicleStatus.active,
        lastUpdate: DateTime.now(),
      );
      notifyListeners();
    }
  }

  /// Actualiza el nivel de combustible de un vehículo
  void updateVehicleFuel(String vehicleId, double newFuel) {
    final index = _vehicles.indexWhere((v) => v.id == vehicleId);
    if (index != -1) {
      _vehicles[index] = _vehicles[index].copyWith(
        fuel: newFuel,
        lastUpdate: DateTime.now(),
      );

      // Si el combustible es bajo (<20%), cambiar a alerta
      if (newFuel < 20.0 && _vehicles[index].status != VehicleStatus.alert) {
        _vehicles[index] = _vehicles[index].copyWith(
          status: VehicleStatus.alert,
        );
        // Crear alerta de combustible bajo
        _addFuelAlert(vehicleId, newFuel);
      }

      notifyListeners();
    }
  }

  /// Agrega una alerta de combustible bajo
  void _addFuelAlert(String vehicleId, double fuelLevel) {
    final alert = Alert(
      id: 'ALERT-${DateTime.now().millisecondsSinceEpoch}',
      vehicleId: vehicleId,
      type: AlertType.fuel,
      message: 'Nivel de combustible bajo (${fuelLevel.toStringAsFixed(1)}%)',
      timestamp: DateTime.now(),
      severity: fuelLevel < 10 ? AlertSeverity.critical : AlertSeverity.high,
      isResolved: false,
    );
    _alerts.add(alert);
    _updateKPIs();
  }

  /// Resuelve una alerta
  void resolveAlert(String alertId) {
    final index = _alerts.indexWhere((a) => a.id == alertId);
    if (index != -1) {
      _alerts[index] = _alerts[index].resolve();
      _updateKPIs();
      notifyListeners();
    }
  }

  /// Actualiza los KPIs basándose en el estado actual
  void _updateKPIs() {
    final active = activeVehicles.length;
    final total = _vehicles.length;
    final unresolvedCount = unresolvedAlerts.length;

    // Calcular uptime basado en vehículos activos
    final uptimePercentage = (active / total) * 100;

    // Eficiencia basada en vehículos no en mantenimiento
    final notInMaintenance = total - maintenanceVehicles.length;
    final efficiencyPercentage = (notInMaintenance / total) * 100;

    _kpis = FleetKPIs(
      uptime: uptimePercentage,
      efficiency: efficiencyPercentage,
      activeVehicles: active,
      totalVehicles: total,
      alertCount: unresolvedCount,
    );
  }

  /// Resetea la flota al estado inicial (útil para demos)
  void resetFleet() {
    _vehicles = List.from(mockVehicles);
    _alerts = List.from(mockAlerts);
    _kpis = mockFleetKPIs;
    notifyListeners();
  }

  /// Obtiene estadísticas adicionales
  Map<String, dynamic> getStatistics() {
    return {
      'total_vehicles': _vehicles.length,
      'active': activeVehicles.length,
      'maintenance': maintenanceVehicles.length,
      'stopped': stoppedVehicles.length,
      'alert': alertVehicles.length,
      'total_alerts': _alerts.length,
      'unresolved_alerts': unresolvedAlerts.length,
      'critical_alerts': criticalAlerts.length,
      'trucks': _vehicles.where((v) => v.type == VehicleType.truck).length,
      'vans': _vehicles.where((v) => v.type == VehicleType.van).length,
      'cars': _vehicles.where((v) => v.type == VehicleType.car).length,
    };
  }
}
