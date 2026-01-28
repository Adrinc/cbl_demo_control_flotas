# 🚀 Plan de Implementación: CBLuna Fleet Management Demo

## 📋 Resumen Ejecutivo

**Objetivo**: Crear una demo interactiva de gestión de flotas con mapa en tiempo real, seguimiento de vehículos y simulación de rutas.

**Duración estimada**: 5-7 fases de desarrollo

**Stack principal**:
- Flutter (multiplataforma)
- Provider (state management)
- flutter_map + OpenStreetMap (mapas)
- latlong2 (cálculos geográficos)
- Datos hardcodeados (sin backend)

---

## 🎯 FASE 1: Fundamentos y Configuración Base
**Objetivo**: Preparar la infraestructura básica del proyecto

### Tareas:
- [x] ✅ Actualizar copilot-instructions.md con contexto Fleet Management
- [ ] 🔧 Actualizar `pubspec.yaml` con dependencias:
  ```yaml
  flutter_map: ^7.0.2
  flutter_map_cancellable_tile_provider: ^3.0.2
  latlong2: ^0.9.1
  ```
- [ ] 🎨 Extender `lib/theme/theme.dart` con colores fleet-specific:
  - `vehicleActive` (verde)
  - `vehicleMaintenance` (ámbar)
  - `vehicleStopped` (gris)
  - `vehicleAlert` (rojo)
  - `routeColor` (azul)
  - `mapOverlay` (azul transparente)
- [ ] 📝 Actualizar `lib/helpers/constants.dart`:
  - Nombre proyecto: "CBLuna Fleet Management"
  - URL salida: https://cbluna.com/
  - Config demo: "MODO DEMO | Gestión de Flotas"

**Resultado esperado**: Proyecto con tema y dependencias actualizadas.

---

## 📊 FASE 2: Modelos y Datos Mock
**Objetivo**: Definir estructura de datos y crear dataset hardcodeado

### Tareas:
- [ ] 🏗️ Crear modelos en `lib/models/`:
  
  **`vehicle.dart`**:
  ```dart
  class Vehicle {
    final String id;              // TRK-021, VAN-005
    final String plate;           // ABC-1234
    final VehicleType type;       // Camión, Van, Auto
    final VehicleStatus status;   // Activo, Mantenimiento, Detenido, Alerta
    final LatLng position;        // Posición actual
    final double speed;           // km/h
    final double fuel;            // %
    final String driver;
    final DateTime lastUpdate;
    final List<Alert> alerts;
  }
  
  enum VehicleType { truck, van, car }
  enum VehicleStatus { active, maintenance, stopped, alert }
  ```
  
  **`route.dart`**:
  ```dart
  class FleetRoute {
    final String id;
    final String name;
    final List<LatLng> waypoints;  // 5-10 puntos
    final String origin;
    final String destination;
    final Duration estimatedTime;
  }
  ```
  
  **`alert.dart`**:
  ```dart
  class Alert {
    final String id;
    final String vehicleId;
    final AlertType type;         // Maintenance, Fuel, Speed
    final String message;
    final DateTime timestamp;
    final AlertSeverity severity; // Low, Medium, High
  }
  ```

- [ ] 📦 Crear dataset en `lib/data/mock_data.dart`:
  - **12-15 vehículos** con datos realistas
  - **5-8 rutas predefinidas** (waypoints en Ciudad de México o zona elegida)
  - **KPIs**: Uptime (96%), Eficiencia (98%), Activos (10/15), Alertas (2)
  - **Alertas activas**: 2-3 mantenimientos pendientes

- [ ] 📍 Crear `lib/data/routes_data.dart`:
  - Coordenadas predefinidas para rutas
  - Ejemplo: Ruta Centro → Aeropuerto (8 waypoints)

**Resultado esperado**: 15+ vehículos con datos completos, 8 rutas simulables, KPIs definidos.

---

## 🎮 FASE 3: Providers y Lógica de Estado
**Objetivo**: Implementar gestión de estado para simulación en tiempo real

### Tareas:
- [ ] 🔄 Crear `lib/providers/fleet_provider.dart`:
  ```dart
  class FleetProvider extends ChangeNotifier {
    List<Vehicle> _vehicles = mockVehicles;
    List<Alert> _alerts = mockAlerts;
    
    // Getters
    List<Vehicle> get vehicles => _vehicles;
    List<Vehicle> get activeVehicles => _vehicles.where((v) => v.status == VehicleStatus.active);
    int get alertCount => _alerts.where((a) => !a.isResolved).length;
    
    // Métodos
    void updateVehicleStatus(String vehicleId, VehicleStatus newStatus);
    void assignRoute(String vehicleId, String routeId);
    void updateVehiclePosition(String vehicleId, LatLng newPosition);
    
    // KPIs calculados
    double get fleetUptime => 96.3; // Hardcoded
    double get fleetEfficiency => 98.1;
  }
  ```

- [ ] 🚗 Crear `lib/providers/vehicle_simulation_provider.dart`:
  ```dart
  class VehicleSimulationProvider extends ChangeNotifier {
    Timer? _simulationTimer;
    bool _isPlaying = false;
    double _speed = 1.0; // 1x, 2x, 4x
    Map<String, int> _vehicleProgress = {}; // vehicle_id -> waypoint_index
    
    void startSimulation();
    void pauseSimulation();
    void setSpeed(double speed);
    void _updatePositions(); // Llamado cada 1-2s
    
    // Interpolación de coordenadas
    LatLng _interpolate(LatLng start, LatLng end, double progress);
  }
  ```

- [ ] 🗺️ Crear `lib/providers/map_controller_provider.dart`:
  ```dart
  class MapControllerProvider extends ChangeNotifier {
    MapController mapController = MapController();
    LatLng _center = LatLng(19.4326, -99.1332); // CDMX
    double _zoom = 12.0;
    
    void centerOnVehicle(String vehicleId);
    void fitBoundsToFleet();
    void zoomIn();
    void zoomOut();
  }
  ```

- [ ] 🔗 Registrar providers en `lib/main.dart`:
  ```dart
  MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => FleetProvider()),
      ChangeNotifierProvider(create: (_) => VehicleSimulationProvider()),
      ChangeNotifierProvider(create: (_) => MapControllerProvider()),
    ],
    child: MyApp(),
  )
  ```

**Resultado esperado**: Estado reactivo con simulación de movimiento funcionando.

---

## 🧩 FASE 4: Widgets Reutilizables Core
**Objetivo**: Crear componentes UI base para el dashboard

### Tareas:
- [ ] 🎨 Crear `lib/widgets/demo_badge.dart`:
  ```dart
  // Badge "🎮 MODO DEMO" con diseño llamativo
  // Posición: top-right corner (desktop) o integrado en appbar (mobile)
  ```

- [ ] 📊 Crear `lib/widgets/kpi_card.dart`:
  ```dart
  // Card para métricas: Activos, Uptime, Eficiencia, Alertas
  // Diseño: Icono + título + valor grande + trend (opcional)
  ```

- [ ] 🚗 Crear `lib/widgets/vehicle_list_item.dart`:
  ```dart
  // Card de vehículo en lista lateral
  // Info: ID, estado (pill color), velocidad, combustible
  // Acciones: Ver detalle, cambiar estado
  ```

- [ ] 🎮 Crear `lib/widgets/simulation_controls.dart`:
  ```dart
  // Controles: ▶ Play | ⏸ Pause | Velocidad (1x/2x/4x)
  // Posición: Flotante sobre el mapa (bottom-center)
  ```

- [ ] 🚨 Crear `lib/widgets/alert_badge.dart`:
  ```dart
  // Badge de alerta con contador (ej: "2 alertas")
  // Click abre lista de alertas activas
  ```

**Resultado esperado**: Biblioteca de widgets reutilizables listos para componer.

---

## 🗺️ FASE 5: Mapa Interactivo y Visualización
**Objetivo**: Implementar el corazón del dashboard - el mapa con vehículos

### Tareas:
- [ ] 🗺️ Crear `lib/widgets/fleet_map.dart`:
  ```dart
  // Mapa con FlutterMap
  // Tiles: OpenStreetMap (light/dark según tema)
  // Layers: TileLayer, MarkerLayer, PolylineLayer
  ```

- [ ] 📍 Crear `lib/widgets/vehicle_marker.dart`:
  ```dart
  // Marcador personalizado con:
  // - Icono de vehículo según tipo
  // - Color de fondo según estado
  // - Badge con ID (TRK-021)
  // - Animación sutil (pulso si activo)
  ```

- [ ] 🛣️ Crear `lib/widgets/route_polyline.dart`:
  ```dart
  // Línea de ruta con:
  // - Color azul semitransparente
  // - Width 3-4px
  // - Puntos de waypoint (opcional)
  ```

- [ ] 📱 Integrar gestos del mapa:
  - Pinch to zoom
  - Pan/drag
  - Click en marcador → abrir detail drawer
  - Double-tap en mapa → zoom in

**Resultado esperado**: Mapa funcional con 15 vehículos, rutas dibujadas, interacciones fluidas.

---

## 🏗️ FASE 6: Layout Principal y Navegación
**Objetivo**: Construir estructura de navegación responsive

### Tareas:
- [ ] 📐 Crear `lib/widgets/fleet_sidebar.dart`:
  ```dart
  // Sidebar fijo (desktop >768px)
  // Estructura:
  // - Logo CBLuna (top)
  // - Badge "MODO DEMO"
  // - Navegación: Dashboard, Vehículos, Rutas, Reportes (futuro)
  // - Spacer
  // - Toggle tema 🌓
  // - Idioma 🌐
  // - Salir ↗ (redirect a cbluna.com)
  ```

- [ ] 📱 Crear `lib/widgets/fleet_app_bar.dart`:
  ```dart
  // Top bar (mobile <768px)
  // Estructura:
  // - Hamburger menu ☰
  // - Logo CBLuna
  // - Badge demo
  // - Salir ↗
  ```

- [ ] 🏠 Crear `lib/pages/fleet_dashboard/fleet_dashboard_page.dart`:
  ```dart
  // Layout principal:
  // - KPIs row (top)
  // - Mapa (centro-izquierda 70%)
  // - Lista vehículos (derecha 30%)
  // - Simulation controls (flotante)
  // 
  // Mobile:
  // - KPIs grid 2x2
  // - Tabs: Mapa | Lista
  ```

- [ ] 🚗 Crear `lib/widgets/vehicle_detail_drawer.dart`:
  ```dart
  // Drawer lateral o bottom sheet (mobile)
  // Info detallada: Estado, chofer, combustible, alertas
  // Acciones: Cambiar estado, Asignar ruta, Ver historial
  ```

- [ ] 🔄 Actualizar `lib/router/router.dart`:
  ```dart
  GoRoute(
    path: '/',
    builder: (context, state) => FleetDashboardPage(),
  ),
  GoRoute(
    path: '/vehicle/:id',
    builder: (context, state) {
      final id = state.pathParameters['id']!;
      return VehicleDetailPage(vehicleId: id);
    },
  ),
  ```

**Resultado esperado**: Navegación completa, layouts responsive, sidebar funcional.

---

## 🎬 FASE 7: Interacciones y Animaciones Finales
**Objetivo**: Pulir experiencia de usuario con animaciones y feedback

### Tareas:
- [ ] ✨ Implementar animaciones:
  - Transición suave entre estados de vehículo
  - Animación de movimiento en mapa (interpolación)
  - Pulso sutil en marcadores activos
  - Fade in/out para drawers

- [ ] 🎯 Implementar interacciones clave:
  - Click vehículo en lista → centrar en mapa + abrir drawer
  - Click marcador en mapa → abrir drawer
  - Cambiar estado vehículo → actualizar inmediato (color + lista)
  - Asignar ruta → dibujar línea + iniciar simulación

- [ ] 🔔 Sistema de notificaciones:
  - SnackBar para confirmaciones ("TRK-021 en mantenimiento")
  - Toast para alertas simuladas ("VAN-005 bajo combustible")

- [ ] 🎨 Splash screen inicial:
  - 1.5s con logo CBLuna
  - Texto: "Iniciando sistema de flotas..."
  - Transición suave a dashboard

**Resultado esperado**: Demo fluida, interactiva, visualmente pulida.

---

## 🧪 FASE 8: Testing y Optimización
**Objetivo**: Asegurar rendimiento y funcionamiento correcto

### Tareas:
- [ ] 🖥️ Pruebas Desktop (Windows):
  - Verificar sidebar fijo
  - Performance de mapa con 15 vehículos
  - Simulación fluida a 60fps

- [ ] 📱 Pruebas Mobile (emulador/real):
  - Responsive breakpoint (768px)
  - Touch gestures en mapa
  - Bottom sheet funcionando
  - Performance en dispositivos medios

- [ ] 🌐 Pruebas Web:
  - Navegación sin `#` (url_strategy)
  - Carga rápida de tiles OSM
  - Redirección a cbluna.com

- [ ] 🎨 Pruebas de tema:
  - Light/Dark mode correcto en todos los componentes
  - Colores de estados visibles en ambos modos
  - Persistencia de preferencia

- [ ] 🐛 Correcciones:
  - Memory leaks (dispose controllers/timers)
  - Overflow en textos largos
  - Edge cases (0 vehículos activos, etc.)

**Resultado esperado**: Demo estable, performante, sin bugs críticos.

---

## 🚀 FASE 9: Deploy y Documentación
**Objetivo**: Preparar para demostración/entrega

### Tareas:
- [ ] 📦 Build de producción:
  ```bash
  flutter build web --release
  flutter build windows --release
  flutter build apk --release
  ```

- [ ] 📝 Documentar en README.md:
  - Características principales
  - Screenshots (desktop + mobile)
  - Instrucciones de ejecución
  - Créditos (OpenStreetMap, Flutter)

- [ ] 🎥 (Opcional) Grabar video demo:
  - 30-60 segundos mostrando interacciones clave
  - Cambio de estado, simulación, responsive

- [ ] 🌐 Deploy web (opcional):
  - Firebase Hosting / Netlify / Vercel
  - Dominio custom o subdomain

**Resultado esperado**: Demo deployada, documentada, lista para presentar.

---

## 🎯 Criterios de Éxito

✅ **Funcionales**:
- [ ] 15 vehículos visibles en mapa con estados diferenciados
- [ ] Simulación de movimiento fluida (60fps)
- [ ] Cambio de estado instantáneo con feedback visual
- [ ] Sidebar y AppBar responsive funcionando correctamente
- [ ] Redirect a cbluna.com funcional

✅ **Visuales**:
- [ ] Diseño profesional consistente
- [ ] Colores de estados intuitivos (verde/ámbar/rojo/gris)
- [ ] Animaciones suaves sin stuttering
- [ ] Badge "MODO DEMO" siempre visible

✅ **Performance**:
- [ ] Carga inicial <3 segundos
- [ ] Simulación sin lag con 15 vehículos
- [ ] Responsive en móviles de gama media
- [ ] Mapa fluido con zoom/pan

---

## 📊 Progreso General

**Fases completadas**: 1/9 (11%)

**Siguiente tarea inmediata**: 
→ Actualizar `pubspec.yaml` con dependencias de mapas (FASE 1)

---

## 🔧 Comandos Útiles

```bash
# Desarrollo
flutter run -d windows
flutter run -d chrome

# Build
flutter build web --release
flutter build windows --release

# Limpiar cache si hay problemas
flutter clean && flutter pub get

# Ver dispositivos disponibles
flutter devices
```

---

## 📞 Contacto y Soporte

**Demo para**: CBLuna - Demos de Portal
**Proyecto**: Fleet Management Demo
**Fecha inicio**: Enero 2026
**Última actualización**: 27/01/2026
