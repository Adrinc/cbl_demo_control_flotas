import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_cancellable_tile_provider/flutter_map_cancellable_tile_provider.dart';
import 'package:provider/provider.dart';
import 'package:nethive_neo/providers/fleet_provider.dart';
import 'package:nethive_neo/providers/map_controller_provider.dart';
import 'package:nethive_neo/providers/vehicle_simulation_provider.dart';
import 'package:nethive_neo/models/models.dart';
import 'package:nethive_neo/widgets/vehicle_marker.dart';
import 'package:nethive_neo/widgets/route_polyline.dart';
import 'package:nethive_neo/theme/theme.dart';

/// Widget principal del mapa interactivo de la flota
/// Muestra vehículos, rutas y controles de zoom
class FleetMapWidget extends StatefulWidget {
  /// Vehículo seleccionado actualmente
  final String? selectedVehicleId;

  /// Callback cuando se selecciona un vehículo
  final void Function(String vehicleId)? onVehicleSelected;

  /// Mostrar todas las rutas o solo la del vehículo seleccionado
  final bool showAllRoutes;

  /// Altura del mapa (null = expand)
  final double? height;

  const FleetMapWidget({
    super.key,
    this.selectedVehicleId,
    this.onVehicleSelected,
    this.showAllRoutes = true,
    this.height,
  });

  @override
  State<FleetMapWidget> createState() => _FleetMapWidgetState();
}

class _FleetMapWidgetState extends State<FleetMapWidget> {
  @override
  void initState() {
    super.initState();
    // Iniciar simulación automáticamente al montar el widget
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final simulationProvider = context.read<VehicleSimulationProvider>();
      if (!simulationProvider.isPlaying) {
        simulationProvider.startSimulation();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final mapProvider = context.watch<MapControllerProvider>();
    final fleetProvider = context.watch<FleetProvider>();

    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        color: theme.cardBackground,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          children: [
            // Mapa principal
            FlutterMap(
              mapController: mapProvider.mapController,
              options: MapOptions(
                initialCenter: mapProvider.center,
                initialZoom: mapProvider.zoom,
                minZoom: MapControllerProvider.minZoom,
                maxZoom: MapControllerProvider.maxZoom,
                onMapEvent: (event) {
                  if (event is MapEventMove || event is MapEventRotate) {
                    mapProvider.onMapMove(event.camera);
                  }
                },
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.all,
                ),
              ),
              children: [
                // Capa de tiles de OpenStreetMap
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.cbluna.gestion_flotas',
                  tileProvider: CancellableNetworkTileProvider(),
                  maxZoom: 19,
                  subdomains: const ['a', 'b', 'c'],
                ),

                // Capa de rutas (polylines)
                if (widget.showAllRoutes)
                  ...fleetProvider.vehicles
                      .where((v) =>
                          v.currentRouteId != null &&
                          v.status == VehicleStatus.active)
                      .map((vehicle) => RoutePolyline(
                            routeId: vehicle.currentRouteId!,
                            isSelected: vehicle.id == widget.selectedVehicleId,
                          ))
                      .toList()
                else if (widget.selectedVehicleId != null)
                  Builder(
                    builder: (context) {
                      final vehicle = fleetProvider
                          .getVehicleById(widget.selectedVehicleId!);
                      if (vehicle?.currentRouteId != null) {
                        return RoutePolyline(
                          routeId: vehicle!.currentRouteId!,
                          isSelected: true,
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),

                // Capa de marcadores de vehículos
                MarkerLayer(
                  markers: fleetProvider.vehicles.map((vehicle) {
                    return Marker(
                      point: vehicle.position,
                      width: 40,
                      height: 40,
                      child: VehicleMarker(
                        vehicle: vehicle,
                        isSelected: vehicle.id == widget.selectedVehicleId,
                        onTap: () {
                          widget.onVehicleSelected?.call(vehicle.id);
                        },
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),

            // Controles de zoom
            Positioned(
              right: 16,
              bottom: 16,
              child: _ZoomControls(mapProvider: mapProvider),
            ),

            // Botón de reset a vista inicial
            Positioned(
              right: 16,
              top: 16,
              child: _ResetViewButton(mapProvider: mapProvider),
            ),

            // Badge de créditos de OpenStreetMap
            Positioned(
              left: 8,
              bottom: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.8),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '© OpenStreetMap',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey[700],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Controles de zoom del mapa
class _ZoomControls extends StatelessWidget {
  final MapControllerProvider mapProvider;

  const _ZoomControls({required this.mapProvider});

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.cardBackground,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ZoomButton(
            icon: Icons.add,
            onPressed: mapProvider.zoomIn,
            tooltip: 'Acercar',
          ),
          Divider(height: 1, color: theme.divider),
          _ZoomButton(
            icon: Icons.remove,
            onPressed: mapProvider.zoomOut,
            tooltip: 'Alejar',
          ),
        ],
      ),
    );
  }
}

class _ZoomButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final String tooltip;

  const _ZoomButton({
    required this.icon,
    required this.onPressed,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);

    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        child: Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          child: Icon(
            icon,
            size: 20,
            color: theme.textPrimary,
          ),
        ),
      ),
    );
  }
}

/// Botón para resetear la vista del mapa
class _ResetViewButton extends StatelessWidget {
  final MapControllerProvider mapProvider;

  const _ResetViewButton({required this.mapProvider});

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);

    return Tooltip(
      message: 'Centrar en CDMX',
      child: Material(
        color: theme.cardBackground,
        borderRadius: BorderRadius.circular(8),
        elevation: 2,
        child: InkWell(
          onTap: mapProvider.resetToDefault,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            child: Icon(
              Icons.my_location,
              size: 20,
              color: theme.primary,
            ),
          ),
        ),
      ),
    );
  }
}
