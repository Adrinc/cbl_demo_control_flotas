import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:nethive_neo/models/models.dart';

void main() {
  group('Vehicle Model Tests', () {
    test('Vehicle debe tener valores correctos al crearse', () {
      final vehicle = Vehicle(
        id: 'TRK-001',
        plate: 'ABC123',
        type: VehicleType.truck,
        status: VehicleStatus.active,
        driver: 'Juan Pérez',
        speed: 60.0,
        fuel: 75.0,
        position: const LatLng(19.4326, -99.1332),
        lastUpdate: DateTime.now(),
      );

      expect(vehicle.id, 'TRK-001');
      expect(vehicle.plate, 'ABC123');
      expect(vehicle.type, VehicleType.truck);
      expect(vehicle.status, VehicleStatus.active);
      expect(vehicle.driver, 'Juan Pérez');
      expect(vehicle.speed, 60.0);
      expect(vehicle.fuel, 75.0);
    });

    test('speedFormatted debe formatear correctamente', () {
      final vehicle = Vehicle(
        id: 'TRK-001',
        plate: 'ABC123',
        type: VehicleType.truck,
        status: VehicleStatus.active,
        driver: 'Juan Pérez',
        speed: 60.5,
        fuel: 75.0,
        position: const LatLng(19.4326, -99.1332),
        lastUpdate: DateTime.now(),
      );

      expect(vehicle.speedFormatted, '61 km/h'); // Redondeado a entero
    });

    test('fuelFormatted debe formatear correctamente', () {
      final vehicle = Vehicle(
        id: 'TRK-001',
        plate: 'ABC123',
        type: VehicleType.truck,
        status: VehicleStatus.active,
        driver: 'Juan Pérez',
        speed: 60.0,
        fuel: 75.0,
        position: const LatLng(19.4326, -99.1332),
        lastUpdate: DateTime.now(),
      );

      expect(vehicle.fuelFormatted, '75.0%');
    });

    test('hasAlerts debe retornar false cuando no hay alertas', () {
      final vehicle = Vehicle(
        id: 'TRK-001',
        plate: 'ABC123',
        type: VehicleType.truck,
        status: VehicleStatus.active,
        driver: 'Juan Pérez',
        speed: 60.0,
        fuel: 75.0,
        position: const LatLng(19.4326, -99.1332),
        lastUpdate: DateTime.now(),
      );

      expect(vehicle.hasAlerts, false);
    });

    test('hasAlerts debe retornar true cuando hay alertas', () {
      final vehicle = Vehicle(
        id: 'TRK-001',
        plate: 'ABC123',
        type: VehicleType.truck,
        status: VehicleStatus.active,
        driver: 'Juan Pérez',
        speed: 60.0,
        fuel: 75.0,
        position: const LatLng(19.4326, -99.1332),
        lastUpdate: DateTime.now(),
        alertIds: ['ALERT-001'],
      );

      expect(vehicle.hasAlerts, true);
      expect(vehicle.alertIds.length, 1);
    });

    test('lastUpdateFormatted debe formatear tiempo relativo correctamente',
        () {
      final now = DateTime.now();

      // Hace 30 segundos
      final vehicle1 = Vehicle(
        id: 'TRK-001',
        plate: 'ABC123',
        type: VehicleType.truck,
        status: VehicleStatus.active,
        driver: 'Juan Pérez',
        speed: 60.0,
        fuel: 75.0,
        position: const LatLng(19.4326, -99.1332),
        lastUpdate: now.subtract(const Duration(seconds: 30)),
      );
      expect(vehicle1.lastUpdateFormatted, 'Hace 30s');

      // Hace 5 minutos
      final vehicle2 = Vehicle(
        id: 'TRK-002',
        plate: 'ABC124',
        type: VehicleType.van,
        status: VehicleStatus.active,
        driver: 'María García',
        speed: 45.0,
        fuel: 60.0,
        position: const LatLng(19.4326, -99.1332),
        lastUpdate: now.subtract(const Duration(minutes: 5)),
      );
      expect(vehicle2.lastUpdateFormatted, 'Hace 5m');

      // Hace 2 horas
      final vehicle3 = Vehicle(
        id: 'TRK-003',
        plate: 'ABC125',
        type: VehicleType.car,
        status: VehicleStatus.active,
        driver: 'Pedro López',
        speed: 70.0,
        fuel: 80.0,
        position: const LatLng(19.4326, -99.1332),
        lastUpdate: now.subtract(const Duration(hours: 2)),
      );
      expect(vehicle3.lastUpdateFormatted, 'Hace 2h');
    });
  });

  group('VehicleType Enum Tests', () {
    test('displayName debe retornar etiquetas correctas', () {
      expect(VehicleType.truck.displayName, 'Camión');
      expect(VehicleType.van.displayName, 'Van');
      expect(VehicleType.car.displayName, 'Auto');
    });
  });

  group('VehicleStatus Enum Tests', () {
    test('displayName debe retornar etiquetas correctas', () {
      expect(VehicleStatus.active.displayName, 'Activo');
      expect(VehicleStatus.maintenance.displayName, 'Mantenimiento');
      expect(VehicleStatus.stopped.displayName, 'Detenido');
      expect(VehicleStatus.alert.displayName, 'Alerta');
    });
  });
}
