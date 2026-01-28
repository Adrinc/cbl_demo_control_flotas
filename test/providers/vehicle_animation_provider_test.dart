import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:nethive_neo/models/models.dart';
import 'package:nethive_neo/providers/vehicle_animation_provider.dart';

void main() {
  group('VehicleAnimationProvider Tests', () {
    late VehicleAnimationProvider provider;
    late List<Vehicle> testVehicles;

    setUp(() {
      provider = VehicleAnimationProvider();

      testVehicles = [
        Vehicle(
          id: 'TRK-001',
          plate: 'ABC123',
          type: VehicleType.truck,
          status: VehicleStatus.active,
          driver: 'Juan Pérez',
          speed: 60.0,
          fuel: 75.0,
          position: const LatLng(19.4326, -99.1332),
          lastUpdate: DateTime.now(),
          currentRouteId: 'ROUTE-001',
        ),
        Vehicle(
          id: 'VAN-001',
          plate: 'XYZ789',
          type: VehicleType.van,
          status: VehicleStatus.active,
          driver: 'María García',
          speed: 45.0,
          fuel: 60.0,
          position: const LatLng(19.4360, -99.1900),
          lastUpdate: DateTime.now(),
          currentRouteId: 'ROUTE-002',
        ),
      ];
    });

    tearDown(() {
      provider.dispose();
    });

    test('Estado inicial debe ser correcto', () {
      expect(provider.isAnimating, false);
      expect(provider.animationSpeed, 1.0);
    });

    test('initializeVehicles debe inicializar progreso de vehículos', () {
      provider.initializeVehicles(testVehicles);

      expect(provider.getVehicleProgress('TRK-001'), 0.0);
      expect(provider.getVehicleProgress('VAN-001'), 0.0);
      expect(provider.getVehicleDirection('TRK-001'), 0.0);
      expect(provider.getVehicleDirection('VAN-001'), 0.0);
    });

    test('setAnimationSpeed debe cambiar la velocidad', () {
      provider.setAnimationSpeed(2.0);
      expect(provider.animationSpeed, 2.0);

      provider.setAnimationSpeed(4.0);
      expect(provider.animationSpeed, 4.0);
    });

    test('startAnimation debe activar la animación', () {
      provider.startAnimation(testVehicles);
      expect(provider.isAnimating, true);
    });

    test('pauseAnimation debe pausar la animación', () {
      provider.startAnimation(testVehicles);
      expect(provider.isAnimating, true);

      provider.pauseAnimation();
      expect(provider.isAnimating, false);
    });

    test('toggleAnimation debe alternar entre pausar y reanudar', () {
      expect(provider.isAnimating, false);

      provider.toggleAnimation(testVehicles);
      expect(provider.isAnimating, true);

      provider.toggleAnimation(testVehicles);
      expect(provider.isAnimating, false);
    });

    test('resetAnimation debe reiniciar progreso y pausar', () {
      provider.initializeVehicles(testVehicles);
      provider.startAnimation(testVehicles);

      provider.resetAnimation(testVehicles);

      expect(provider.isAnimating, false);
      expect(provider.getVehicleProgress('TRK-001'), 0.0);
      expect(provider.getVehicleProgress('VAN-001'), 0.0);
    });

    test('getAnimatedPosition debe retornar null para vehículo no inicializado',
        () {
      expect(provider.getAnimatedPosition('TRK-999'), isNull);
    });

    test('getAnimatedPosition debe retornar posición después de inicializar',
        () {
      provider.initializeVehicles(testVehicles);

      final position = provider.getAnimatedPosition('TRK-001');
      expect(position, isNotNull);
      expect(position!.latitude, 19.4326);
      expect(position.longitude, -99.1332);
    });
  });
}
