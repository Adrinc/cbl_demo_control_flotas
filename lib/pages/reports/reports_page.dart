import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nethive_neo/helpers/constants.dart';
import 'package:nethive_neo/providers/fleet_provider.dart';
import 'package:nethive_neo/theme/theme.dart';
import 'package:nethive_neo/pages/reports/widgets/widgets.dart';
import 'package:nethive_neo/data/mock_data.dart';

/// Página de reportes y estadísticas de la flota
/// Vista responsive con gráficas y métricas
class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  String _selectedPeriod = 'week';

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < mobileSize;
    final fleetProvider = context.watch<FleetProvider>();

    return Scaffold(
      backgroundColor: theme.background,
      body: Column(
        children: [
          // Header
          ReportsPageHeader(
            selectedPeriod: _selectedPeriod,
            onPeriodChanged: (period) =>
                setState(() => _selectedPeriod = period),
          ),

          // Contenido
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Métricas principales
                  Text(
                    'Métricas Principales',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: theme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  isMobile
                      ? _buildMobileMetrics(fleetProvider, theme)
                      : _buildDesktopMetrics(fleetProvider, theme),

                  const SizedBox(height: 24),

                  // Gráficas y reportes
                  Text(
                    'Reportes Visuales',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: theme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),

                  VehicleStatusChart(
                    activeVehicles: fleetProvider.vehicles
                        .where((v) => v.status.name == 'active')
                        .length,
                    maintenanceVehicles: fleetProvider.vehicles
                        .where((v) => v.status.name == 'maintenance')
                        .length,
                    stoppedVehicles: fleetProvider.vehicles
                        .where((v) => v.status.name == 'stopped')
                        .length,
                    alertVehicles:
                        mockAlerts.where((a) => !a.isResolved).length,
                  ),

                  const SizedBox(height: 16),

                  FuelConsumptionChart(period: _selectedPeriod),

                  const SizedBox(height: 16),

                  DistanceTraveledChart(period: _selectedPeriod),

                  const SizedBox(height: 24),

                  // Top conductores
                  Text(
                    'Top Conductores',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: theme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),

                  TopDriversWidget(
                    drivers: _getTopDrivers(fleetProvider),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileMetrics(FleetProvider provider, AppTheme theme) {
    return Column(
      children: [
        MetricCard(
          icon: Icons.local_shipping,
          title: 'Total Vehículos',
          value: provider.vehicles.length.toString(),
          subtitle:
              '${provider.vehicles.where((v) => v.status.name == 'active').length} activos',
          color: theme.primary,
        ),
        const SizedBox(height: 12),
        MetricCard(
          icon: Icons.straighten,
          title: 'Distancia Total',
          value: '12,450 km',
          subtitle: 'Esta semana',
          color: Colors.blue,
        ),
        const SizedBox(height: 12),
        MetricCard(
          icon: Icons.local_gas_station,
          title: 'Combustible',
          value: '3,890 L',
          subtitle: 'Consumo semanal',
          color: Colors.orange,
        ),
        const SizedBox(height: 12),
        MetricCard(
          icon: Icons.trending_up,
          title: 'Eficiencia',
          value: '94.2%',
          subtitle: '+2.3% vs anterior',
          color: theme.success,
        ),
      ],
    );
  }

  Widget _buildDesktopMetrics(FleetProvider provider, AppTheme theme) {
    return Row(
      children: [
        Expanded(
          child: MetricCard(
            icon: Icons.local_shipping,
            title: 'Total Vehículos',
            value: provider.vehicles.length.toString(),
            subtitle:
                '${provider.vehicles.where((v) => v.status.name == 'active').length} activos',
            color: theme.primary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: MetricCard(
            icon: Icons.straighten,
            title: 'Distancia Total',
            value: '12,450 km',
            subtitle: 'Esta semana',
            color: Colors.blue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: MetricCard(
            icon: Icons.local_gas_station,
            title: 'Combustible',
            value: '3,890 L',
            subtitle: 'Consumo semanal',
            color: Colors.orange,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: MetricCard(
            icon: Icons.trending_up,
            title: 'Eficiencia',
            value: '94.2%',
            subtitle: '+2.3% vs anterior',
            color: theme.success,
          ),
        ),
      ],
    );
  }

  List<DriverStats> _getTopDrivers(FleetProvider provider) {
    // Mock data para top conductores
    return [
      DriverStats(
        name: 'Juan Pérez',
        vehicleId: 'TRK-021',
        distanceKm: 1850,
        efficiency: 98.5,
        trips: 45,
      ),
      DriverStats(
        name: 'María González',
        vehicleId: 'TRK-022',
        distanceKm: 1720,
        efficiency: 96.8,
        trips: 42,
      ),
      DriverStats(
        name: 'Carlos Ramírez',
        vehicleId: 'VAN-006',
        distanceKm: 1650,
        efficiency: 95.2,
        trips: 38,
      ),
      DriverStats(
        name: 'Ana Martínez',
        vehicleId: 'VAN-005',
        distanceKm: 1580,
        efficiency: 94.7,
        trips: 35,
      ),
      DriverStats(
        name: 'Roberto Silva',
        vehicleId: 'TRK-024',
        distanceKm: 1520,
        efficiency: 93.5,
        trips: 33,
      ),
    ];
  }
}

/// Modelo para estadísticas de conductor
class DriverStats {
  final String name;
  final String vehicleId;
  final double distanceKm;
  final double efficiency;
  final int trips;

  const DriverStats({
    required this.name,
    required this.vehicleId,
    required this.distanceKm,
    required this.efficiency,
    required this.trips,
  });
}
