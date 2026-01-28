import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nethive_neo/providers/fleet_provider.dart';
import 'package:nethive_neo/providers/fleet_view_provider.dart';
import 'package:nethive_neo/theme/theme.dart';
import 'package:nethive_neo/widgets/fleet_map.dart';
import 'package:nethive_neo/widgets/fleet_charts.dart';
import 'package:nethive_neo/widgets/compact_kpi_overlay.dart';
import 'package:nethive_neo/widgets/vehicle_detail_drawer.dart';

/// Página principal del dashboard de gestión de flotas
/// Soporta dos vistas: Mapa completo (protagonista) y Dashboard con gráficos
class FleetDashboardPage extends StatefulWidget {
  const FleetDashboardPage({super.key});

  @override
  State<FleetDashboardPage> createState() => _FleetDashboardPageState();
}

class _FleetDashboardPageState extends State<FleetDashboardPage> {
  String? _selectedVehicleId;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final viewProvider = context.watch<FleetViewProvider>();

    return Container(
      color: theme.background,
      child: viewProvider.isMapView
          ? _buildMapView(context)
          : _buildDashboardView(context),
    );
  }

  /// Vista de mapa completo con overlay compacto de KPIs
  Widget _buildMapView(BuildContext context) {
    return Stack(
      children: [
        // Mapa a pantalla completa
        FleetMapWidget(
          height: double.infinity,
          selectedVehicleId: _selectedVehicleId,
          onVehicleSelected: (vehicleId) {
            setState(() {
              _selectedVehicleId = vehicleId;
            });
          },
        ),

        // Overlay compacto de KPIs en la parte superior
        const CompactKpiOverlay(),

        // Drawer de detalles de vehículo
        if (_selectedVehicleId != null)
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            child: VehicleDetailDrawer(
              vehicleId: _selectedVehicleId!,
              onClose: () {
                setState(() {
                  _selectedVehicleId = null;
                });
              },
            ),
          ),
      ],
    );
  }

  /// Vista de dashboard con gráficos profesionales
  Widget _buildDashboardView(BuildContext context) {
    final fleetProvider = context.watch<FleetProvider>();

    // Dashboard sin overlay - ocupa todo el espacio disponible
    return FleetChartsView(
      vehicles: fleetProvider.vehicles,
    );
  }
}
