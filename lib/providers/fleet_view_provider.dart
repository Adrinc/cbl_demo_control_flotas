import 'package:flutter/foundation.dart';

/// Enumeración de las vistas disponibles del dashboard
enum FleetView {
  /// Vista de mapa completo con overlay de KPIs
  map,

  /// Vista de dashboard con gráficos y estadísticas
  dashboard,
}

/// Provider para manejar el estado de las vistas del dashboard
/// Controla el toggle entre vista de mapa y dashboard con gráficos
class FleetViewProvider extends ChangeNotifier {
  FleetView _currentView = FleetView.map;
  bool _isSidebarCollapsed = false;

  /// Vista actual del dashboard
  FleetView get currentView => _currentView;

  /// Indica si el sidebar está colapsado (solo desktop)
  bool get isSidebarCollapsed => _isSidebarCollapsed;

  /// Indica si está en vista de mapa
  bool get isMapView => _currentView == FleetView.map;

  /// Indica si está en vista de dashboard
  bool get isDashboardView => _currentView == FleetView.dashboard;

  /// Cambia a la vista de mapa
  void showMapView() {
    if (_currentView != FleetView.map) {
      _currentView = FleetView.map;
      notifyListeners();
    }
  }

  /// Cambia a la vista de dashboard con gráficos
  void showDashboardView() {
    if (_currentView != FleetView.dashboard) {
      _currentView = FleetView.dashboard;
      notifyListeners();
    }
  }

  /// Alterna entre vista de mapa y dashboard
  void toggleView() {
    _currentView =
        _currentView == FleetView.map ? FleetView.dashboard : FleetView.map;
    notifyListeners();
  }

  /// Colapsa/expande el sidebar (solo desktop)
  void toggleSidebar() {
    _isSidebarCollapsed = !_isSidebarCollapsed;
    notifyListeners();
  }

  /// Colapsa el sidebar
  void collapseSidebar() {
    if (!_isSidebarCollapsed) {
      _isSidebarCollapsed = true;
      notifyListeners();
    }
  }

  /// Expande el sidebar
  void expandSidebar() {
    if (_isSidebarCollapsed) {
      _isSidebarCollapsed = false;
      notifyListeners();
    }
  }
}
