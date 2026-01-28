import 'package:latlong2/latlong.dart';
import 'package:nethive_neo/models/models.dart';

/// Coordenadas de rutas predefinidas para simulación
/// Basadas en ubicaciones reales en Ciudad de México

class RoutesData {
  /// Ruta 1: Centro Histórico → Aeropuerto Internacional
  static final route1 = FleetRoute(
    id: 'ROUTE-001',
    name: 'Centro → Aeropuerto',
    origin: 'Centro Histórico',
    destination: 'AICM Terminal 1',
    distanceKm: 12.8,
    estimatedTime: const Duration(minutes: 35),
    waypoints: [
      const LatLng(19.4326, -99.1332), // Centro Histórico
      const LatLng(19.4340, -99.1250), // Hacia Viaducto
      const LatLng(19.4270, -99.1150), // Viaducto Miguel Alemán
      const LatLng(19.4200, -99.1000), // Continuación Viaducto
      const LatLng(19.4150, -99.0900), // Cerca de AICM
      const LatLng(19.4363, -99.0720), // Terminal 1
    ],
  );

  /// Ruta 2: Polanco → Santa Fe
  static final route2 = FleetRoute(
    id: 'ROUTE-002',
    name: 'Polanco → Santa Fe',
    origin: 'Polanco',
    destination: 'Santa Fe',
    distanceKm: 15.2,
    estimatedTime: const Duration(minutes: 45),
    waypoints: [
      const LatLng(19.4360, -99.1900), // Polanco
      const LatLng(19.4200, -99.1950), // Bosque de Chapultepec
      const LatLng(19.4000, -99.2000), // Tacubaya
      const LatLng(19.3800, -99.2100), // Observatorio
      const LatLng(19.3600, -99.2400), // Hacia Santa Fe
      const LatLng(19.3500, -99.2600), // Santa Fe
    ],
  );

  /// Ruta 3: Reforma → Insurgentes Sur
  static final route3 = FleetRoute(
    id: 'ROUTE-003',
    name: 'Reforma → Insurgentes Sur',
    origin: 'Paseo de la Reforma',
    destination: 'Insurgentes Sur',
    distanceKm: 9.5,
    estimatedTime: const Duration(minutes: 28),
    waypoints: [
      const LatLng(19.4270, -99.1677), // Reforma (Ángel)
      const LatLng(19.4150, -99.1650), // Reforma cerca Insurgentes
      const LatLng(19.4000, -99.1620), // Insurgentes Centro
      const LatLng(19.3800, -99.1600), // Insurgentes Sur
      const LatLng(19.3600, -99.1580), // Más al sur
      const LatLng(19.3400, -99.1560), // Insurgentes Sur avanzado
    ],
  );

  /// Ruta 4: Coyoacán → Universidad
  static final route4 = FleetRoute(
    id: 'ROUTE-004',
    name: 'Coyoacán → CU',
    origin: 'Coyoacán Centro',
    destination: 'Ciudad Universitaria',
    distanceKm: 7.3,
    estimatedTime: const Duration(minutes: 22),
    waypoints: [
      const LatLng(19.3497, -99.1622), // Coyoacán
      const LatLng(19.3400, -99.1700), // Av. Universidad
      const LatLng(19.3300, -99.1800), // Continuación
      const LatLng(19.3200, -99.1850), // Cerca de CU
      const LatLng(19.3100, -99.1900), // Ciudad Universitaria
    ],
  );

  /// Ruta 5: Xochimilco → Centro Sur
  static final route5 = FleetRoute(
    id: 'ROUTE-005',
    name: 'Xochimilco → Centro Sur',
    origin: 'Xochimilco',
    destination: 'Centro Sur',
    distanceKm: 18.6,
    estimatedTime: const Duration(hours: 1, minutes: 5),
    waypoints: [
      const LatLng(19.2575, -99.1036), // Xochimilco
      const LatLng(19.2700, -99.1100), // Periférico
      const LatLng(19.2900, -99.1250), // Hacia centro
      const LatLng(19.3100, -99.1400), // Continuación
      const LatLng(19.3350, -99.1500), // Cerca de centro sur
      const LatLng(19.3600, -99.1600), // Centro Sur
    ],
  );

  /// Ruta 6: Satélite → Interlomas
  static final route6 = FleetRoute(
    id: 'ROUTE-006',
    name: 'Satélite → Interlomas',
    origin: 'Ciudad Satélite',
    destination: 'Interlomas',
    distanceKm: 11.4,
    estimatedTime: const Duration(minutes: 32),
    waypoints: [
      const LatLng(19.5050, -99.2300), // Satélite
      const LatLng(19.4900, -99.2450), // Periférico
      const LatLng(19.4750, -99.2600), // Hacia Interlomas
      const LatLng(19.4600, -99.2750), // Cerca de destino
      const LatLng(19.4500, -99.2850), // Interlomas
    ],
  );

  /// Ruta 7: Lindavista → Indios Verdes
  static final route7 = FleetRoute(
    id: 'ROUTE-007',
    name: 'Lindavista → Indios Verdes',
    origin: 'Lindavista',
    destination: 'Indios Verdes',
    distanceKm: 5.8,
    estimatedTime: const Duration(minutes: 18),
    waypoints: [
      const LatLng(19.4870, -99.1270), // Lindavista
      const LatLng(19.4950, -99.1200), // Av. Insurgentes
      const LatLng(19.5050, -99.1150), // Cerca de destino
      const LatLng(19.5150, -99.1100), // Indios Verdes
    ],
  );

  /// Ruta 8: Iztapalapa → Zócalo
  static final route8 = FleetRoute(
    id: 'ROUTE-008',
    name: 'Iztapalapa → Zócalo',
    origin: 'Iztapalapa Centro',
    destination: 'Zócalo',
    distanceKm: 13.2,
    estimatedTime: const Duration(minutes: 40),
    waypoints: [
      const LatLng(19.3573, -99.0550), // Iztapalapa
      const LatLng(19.3700, -99.0750), // Hacia centro
      const LatLng(19.3900, -99.0950), // Continuación
      const LatLng(19.4100, -99.1100), // Cerca del centro
      const LatLng(19.4270, -99.1250), // Acercándose
      const LatLng(19.4326, -99.1332), // Zócalo
    ],
  );

  /// Lista de todas las rutas disponibles
  static final List<FleetRoute> allRoutes = [
    route1,
    route2,
    route3,
    route4,
    route5,
    route6,
    route7,
    route8,
  ];

  /// Obtiene una ruta por su ID
  static FleetRoute? getRouteById(String id) {
    try {
      return allRoutes.firstWhere((route) => route.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Obtiene una ruta aleatoria
  static FleetRoute getRandomRoute() {
    final random = DateTime.now().millisecondsSinceEpoch % allRoutes.length;
    return allRoutes[random];
  }
}
