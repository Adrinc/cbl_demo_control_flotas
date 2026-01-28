import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:nethive_neo/models/models.dart';

void main() {
  group('FleetRoute Model Tests', () {
    test('FleetRoute debe tener valores correctos al crearse', () {
      final route = FleetRoute(
        id: 'ROUTE-001',
        name: 'Centro → Aeropuerto',
        origin: 'Centro Histórico',
        destination: 'AICM Terminal 1',
        distanceKm: 12.8,
        estimatedTime: const Duration(minutes: 35),
        waypoints: const [
          LatLng(19.4326, -99.1332),
          LatLng(19.4340, -99.1250),
          LatLng(19.4363, -99.0720),
        ],
      );

      expect(route.id, 'ROUTE-001');
      expect(route.name, 'Centro → Aeropuerto');
      expect(route.origin, 'Centro Histórico');
      expect(route.destination, 'AICM Terminal 1');
      expect(route.distanceKm, 12.8);
      expect(route.estimatedTime, const Duration(minutes: 35));
      expect(route.waypoints.length, 3);
    });

    test('waypointCount debe retornar el número correcto de waypoints', () {
      final route = FleetRoute(
        id: 'ROUTE-001',
        name: 'Test Route',
        origin: 'A',
        destination: 'B',
        distanceKm: 10.0,
        estimatedTime: const Duration(minutes: 20),
        waypoints: const [
          LatLng(19.4326, -99.1332),
          LatLng(19.4340, -99.1250),
          LatLng(19.4363, -99.0720),
        ],
      );

      expect(route.waypointCount, 3);
    });

    test('distanceFormatted debe formatear correctamente', () {
      final route = FleetRoute(
        id: 'ROUTE-001',
        name: 'Test Route',
        origin: 'A',
        destination: 'B',
        distanceKm: 12.8,
        estimatedTime: const Duration(minutes: 20),
        waypoints: const [LatLng(19.4326, -99.1332)],
      );

      expect(route.distanceFormatted, '12.8 km');
    });

    test('timeFormatted debe formatear minutos correctamente', () {
      final route = FleetRoute(
        id: 'ROUTE-001',
        name: 'Test Route',
        origin: 'A',
        destination: 'B',
        distanceKm: 10.0,
        estimatedTime: const Duration(minutes: 35),
        waypoints: const [LatLng(19.4326, -99.1332)],
      );

      expect(route.timeFormatted, '35min');
    });

    test('timeFormatted debe formatear horas y minutos correctamente', () {
      final route = FleetRoute(
        id: 'ROUTE-001',
        name: 'Test Route',
        origin: 'A',
        destination: 'B',
        distanceKm: 50.0,
        estimatedTime: const Duration(hours: 1, minutes: 25),
        waypoints: const [LatLng(19.4326, -99.1332)],
      );

      expect(route.timeFormatted, '1h 25min');
    });

    test('estimatedTimeFormatted debe ser alias de timeFormatted', () {
      final route = FleetRoute(
        id: 'ROUTE-001',
        name: 'Test Route',
        origin: 'A',
        destination: 'B',
        distanceKm: 10.0,
        estimatedTime: const Duration(minutes: 45),
        waypoints: const [LatLng(19.4326, -99.1332)],
      );

      expect(route.estimatedTimeFormatted, route.timeFormatted);
    });

    test('getWaypoint debe retornar el waypoint correcto', () {
      final route = FleetRoute(
        id: 'ROUTE-001',
        name: 'Test Route',
        origin: 'A',
        destination: 'B',
        distanceKm: 10.0,
        estimatedTime: const Duration(minutes: 20),
        waypoints: const [
          LatLng(19.4326, -99.1332),
          LatLng(19.4340, -99.1250),
          LatLng(19.4363, -99.0720),
        ],
      );

      final waypoint = route.getWaypoint(1);
      expect(waypoint, isNotNull);
      expect(waypoint!.latitude, 19.4340);
      expect(waypoint.longitude, -99.1250);
    });

    test('getWaypoint debe retornar null para índice inválido', () {
      final route = FleetRoute(
        id: 'ROUTE-001',
        name: 'Test Route',
        origin: 'A',
        destination: 'B',
        distanceKm: 10.0,
        estimatedTime: const Duration(minutes: 20),
        waypoints: const [
          LatLng(19.4326, -99.1332),
          LatLng(19.4340, -99.1250),
        ],
      );

      expect(route.getWaypoint(-1), isNull);
      expect(route.getWaypoint(5), isNull);
    });

    test('interpolate debe calcular posición interpolada correctamente', () {
      final route = FleetRoute(
        id: 'ROUTE-001',
        name: 'Test Route',
        origin: 'A',
        destination: 'B',
        distanceKm: 10.0,
        estimatedTime: const Duration(minutes: 20),
        waypoints: const [
          LatLng(19.0, -99.0),
          LatLng(19.1, -99.1),
        ],
      );

      // 50% entre los dos puntos
      final midPoint = route.interpolate(0, 0.5);
      expect(midPoint.latitude, closeTo(19.05, 0.001));
      expect(midPoint.longitude, closeTo(-99.05, 0.001));
    });
  });

  group('Alert Model Tests', () {
    test('Alert debe tener valores correctos al crearse', () {
      final timestamp = DateTime.now();
      final alert = Alert(
        id: 'ALERT-001',
        vehicleId: 'TRK-001',
        type: AlertType.maintenance,
        severity: AlertSeverity.medium,
        message: 'Mantenimiento programado',
        timestamp: timestamp,
      );

      expect(alert.id, 'ALERT-001');
      expect(alert.vehicleId, 'TRK-001');
      expect(alert.type, AlertType.maintenance);
      expect(alert.severity, AlertSeverity.medium);
      expect(alert.message, 'Mantenimiento programado');
      expect(alert.timestamp, timestamp);
    });
  });

  group('AlertType Enum Tests', () {
    test('displayName debe retornar etiquetas correctas', () {
      expect(AlertType.maintenance.displayName, 'Mantenimiento');
      expect(AlertType.fuel.displayName, 'Combustible bajo');
      expect(AlertType.speed.displayName, 'Exceso de velocidad');
      expect(AlertType.temperature.displayName, 'Temperatura');
      expect(AlertType.battery.displayName, 'Batería');
    });
  });

  group('AlertSeverity Enum Tests', () {
    test('displayName debe retornar etiquetas correctas', () {
      expect(AlertSeverity.low.displayName, 'Baja');
      expect(AlertSeverity.medium.displayName, 'Media');
      expect(AlertSeverity.high.displayName, 'Alta');
      expect(AlertSeverity.critical.displayName, 'Crítica');
    });
  });
}
