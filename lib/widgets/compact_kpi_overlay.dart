import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nethive_neo/providers/fleet_provider.dart';
import 'package:nethive_neo/providers/vehicle_simulation_provider.dart';
import 'package:nethive_neo/providers/fleet_view_provider.dart';
import 'package:nethive_neo/theme/theme.dart';

/// Overlay compacto de KPIs que se superpone al mapa
/// Muestra métricas clave en un header flotante y compacto
class CompactKpiOverlay extends StatelessWidget {
  const CompactKpiOverlay({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 768;

    return Positioned(
      top: 16,
      left: 16,
      right: 16,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 12 : 20,
          vertical: isMobile ? 10 : 14,
        ),
        decoration: BoxDecoration(
          color: theme.cardBackground.withOpacity(0.95),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.divider.withOpacity(0.5)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child:
            isMobile ? _buildMobileLayout(theme) : _buildDesktopLayout(theme),
      ),
    );
  }

  Widget _buildMobileLayout(AppTheme theme) {
    return Consumer<FleetProvider>(
      builder: (context, fleetProvider, _) {
        final activeCount = fleetProvider.activeVehicles.length;
        final totalCount = fleetProvider.vehicles.length;
        final alertCount =
            fleetProvider.vehicles.where((v) => v.hasAlerts).length;

        return Column(
          children: [
            // Fila superior: KPIs básicos
            Row(
              children: [
                _CompactKpiItem(
                  icon: Icons.local_shipping,
                  label: 'Activos',
                  value: '$activeCount/$totalCount',
                  color: theme.success,
                  theme: theme,
                  isCompact: true,
                ),
                const SizedBox(width: 12),
                _CompactKpiItem(
                  icon: Icons.warning_rounded,
                  label: 'Alertas',
                  value: '$alertCount',
                  color: theme.error,
                  theme: theme,
                  isCompact: true,
                ),
                const Spacer(),
                _ViewToggleButton(isMobile: true),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildDesktopLayout(AppTheme theme) {
    return Consumer<FleetProvider>(
      builder: (context, fleetProvider, _) {
        final activeCount = fleetProvider.activeVehicles.length;
        final totalCount = fleetProvider.vehicles.length;
        final uptime = fleetProvider.kpis.uptime;
        final efficiency = fleetProvider.kpis.efficiency;
        final alertCount =
            fleetProvider.vehicles.where((v) => v.hasAlerts).length;

        return Row(
          children: [
            // KPIs compactos
            _CompactKpiItem(
              icon: Icons.local_shipping,
              label: 'Vehículos Activos',
              value: '$activeCount/$totalCount',
              color: theme.success,
              theme: theme,
            ),
            const SizedBox(width: 16),
            _CompactKpiItem(
              icon: Icons.schedule,
              label: 'Uptime Promedio',
              value: '${uptime.toStringAsFixed(0)}%',
              color: theme.primary,
              theme: theme,
            ),
            const SizedBox(width: 16),
            _CompactKpiItem(
              icon: Icons.speed,
              label: 'Eficiencia',
              value: '${efficiency.toStringAsFixed(0)}%',
              color: theme.warning,
              theme: theme,
            ),
            const SizedBox(width: 16),
            _CompactKpiItem(
              icon: Icons.warning_rounded,
              label: 'Alertas',
              value: '$alertCount',
              color: theme.error,
              theme: theme,
            ),
            const Spacer(),

            // Controles de simulación
            _SimulationMiniControls(),

            const SizedBox(width: 16),

            // Botón para cambiar a vista de dashboard
            _ViewToggleButton(isMobile: false),
          ],
        );
      },
    );
  }
}

/// Item individual de KPI compacto
class _CompactKpiItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final AppTheme theme;
  final bool isCompact;

  const _CompactKpiItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.theme,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: EdgeInsets.all(isCompact ? 6 : 8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            size: isCompact ? 16 : 20,
            color: color,
          ),
        ),
        SizedBox(width: isCompact ? 6 : 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: isCompact ? 10 : 11,
                color: theme.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: isCompact ? 14 : 16,
                color: theme.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Controles de simulación mini para el overlay
class _SimulationMiniControls extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final simulationProvider = context.watch<VehicleSimulationProvider>();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: theme.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.primary.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Play/Pause
          InkWell(
            onTap: () {
              if (simulationProvider.isPlaying) {
                simulationProvider.pauseSimulation();
              } else {
                simulationProvider.startSimulation();
              }
            },
            borderRadius: BorderRadius.circular(6),
            child: Container(
              padding: const EdgeInsets.all(6),
              child: Icon(
                simulationProvider.isPlaying ? Icons.pause : Icons.play_arrow,
                size: 18,
                color: theme.primary,
              ),
            ),
          ),
          const SizedBox(width: 8),

          // Velocidad
          Text(
            '${simulationProvider.speed.toStringAsFixed(0)}x',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: theme.primary,
            ),
          ),
          const SizedBox(width: 4),

          // Botón de velocidad
          InkWell(
            onTap: () {
              double newSpeed = simulationProvider.speed == 1.0
                  ? 2.0
                  : (simulationProvider.speed == 2.0 ? 4.0 : 1.0);
              simulationProvider.setSpeed(newSpeed);
            },
            borderRadius: BorderRadius.circular(6),
            child: Container(
              padding: const EdgeInsets.all(6),
              child: Icon(
                Icons.speed,
                size: 18,
                color: theme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Botón para alternar entre vista de mapa y dashboard
class _ViewToggleButton extends StatelessWidget {
  final bool isMobile;

  const _ViewToggleButton({required this.isMobile});

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final viewProvider = context.watch<FleetViewProvider>();
    final isMapView = viewProvider.isMapView;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: viewProvider.toggleView,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 12 : 16,
            vertical: isMobile ? 8 : 10,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [theme.primary, theme.primary.withOpacity(0.8)],
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: theme.primary.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isMapView ? Icons.bar_chart : Icons.map,
                size: isMobile ? 18 : 20,
                color: Colors.white,
              ),
              if (!isMobile) ...[
                const SizedBox(width: 8),
                Text(
                  isMapView ? 'Ver Dashboard' : 'Ver Mapa',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
