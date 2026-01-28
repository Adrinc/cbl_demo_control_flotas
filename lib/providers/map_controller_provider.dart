import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:nethive_neo/helpers/constants.dart';

/// Provider para controlar el mapa interactivo
/// Maneja zoom, centrado, y movimiento de cámara
class MapControllerProvider extends ChangeNotifier {
  /// Controlador del mapa de flutter_map
  final MapController mapController = MapController();

  /// Centro actual del mapa
  LatLng _center = const LatLng(defaultMapLatitude, defaultMapLongitude);

  /// Nivel de zoom actual
  double _zoom = defaultMapZoom;

  /// Zoom mínimo permitido
  static const double minZoom = 10.0;

  /// Zoom máximo permitido
  static const double maxZoom = 18.0;

  /// Zoom increment para botones
  static const double zoomStep = 1.0;

  // Getters
  LatLng get center => _center;
  double get zoom => _zoom;

  /// Mueve el mapa a una ubicación específica con animación
  void moveToLocation(LatLng location, {double? zoom}) {
    _center = location;
    _zoom = zoom ?? _zoom;

    mapController.move(location, _zoom);
    notifyListeners();
  }

  /// Centra el mapa en un vehículo específico
  void centerOnVehicle(LatLng vehiclePosition, {double? zoom}) {
    moveToLocation(vehiclePosition, zoom: zoom ?? 15.0);
  }

  /// Ajusta el mapa para mostrar todos los puntos dados
  void fitBounds(List<LatLng> points,
      {EdgeInsets padding = const EdgeInsets.all(50)}) {
    if (points.isEmpty) return;

    // Calcular bounds
    double minLat = points.first.latitude;
    double maxLat = points.first.latitude;
    double minLng = points.first.longitude;
    double maxLng = points.first.longitude;

    for (final point in points) {
      if (point.latitude < minLat) minLat = point.latitude;
      if (point.latitude > maxLat) maxLat = point.latitude;
      if (point.longitude < minLng) minLng = point.longitude;
      if (point.longitude > maxLng) maxLng = point.longitude;
    }

    final bounds = LatLngBounds(
      LatLng(minLat, minLng),
      LatLng(maxLat, maxLng),
    );

    // Ajustar mapa con padding
    mapController.fitCamera(
      CameraFit.bounds(
        bounds: bounds,
        padding: padding,
      ),
    );

    // Actualizar estado interno
    _center = bounds.center;
    _zoom = mapController.camera.zoom;

    notifyListeners();
  }

  /// Ajusta el mapa para mostrar todos los vehículos de la flota
  void fitBoundsToFleet(List<LatLng> vehiclePositions) {
    if (vehiclePositions.isEmpty) return;
    fitBounds(vehiclePositions, padding: const EdgeInsets.all(80));
  }

  /// Aumenta el zoom
  void zoomIn() {
    if (_zoom >= maxZoom) return;

    _zoom = (_zoom + zoomStep).clamp(minZoom, maxZoom);
    mapController.move(_center, _zoom);
    notifyListeners();
  }

  /// Disminuye el zoom
  void zoomOut() {
    if (_zoom <= minZoom) return;

    _zoom = (_zoom - zoomStep).clamp(minZoom, maxZoom);
    mapController.move(_center, _zoom);
    notifyListeners();
  }

  /// Establece un nivel de zoom específico
  void setZoom(double newZoom) {
    _zoom = newZoom.clamp(minZoom, maxZoom);
    mapController.move(_center, _zoom);
    notifyListeners();
  }

  /// Mueve el mapa a la posición inicial (CDMX)
  void resetToDefault() {
    _center = const LatLng(defaultMapLatitude, defaultMapLongitude);
    _zoom = defaultMapZoom;
    mapController.move(_center, _zoom);
    notifyListeners();
  }

  /// Actualiza el centro y zoom cuando el usuario mueve el mapa manualmente
  void onMapMove(MapCamera camera) {
    _center = camera.center;
    _zoom = camera.zoom;
    // No llamar notifyListeners() aquí para evitar loops
  }

  /// Rota el mapa a un ángulo específico (en grados)
  void rotateMap(double rotation) {
    mapController.rotate(rotation);
    notifyListeners();
  }

  /// Resetea la rotación del mapa
  void resetRotation() {
    mapController.rotate(0.0);
    notifyListeners();
  }

  /// Verifica si un punto está visible en el mapa actual
  bool isPointVisible(LatLng point) {
    final bounds = mapController.camera.visibleBounds;
    return bounds.contains(point);
  }

  /// Obtiene los límites actuales visibles del mapa
  LatLngBounds get visibleBounds => mapController.camera.visibleBounds;

  /// Obtiene información de la cámara actual
  MapCamera get camera => mapController.camera;
}
