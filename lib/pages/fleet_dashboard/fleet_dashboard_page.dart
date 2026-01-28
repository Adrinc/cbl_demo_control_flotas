import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nethive_neo/helpers/constants.dart';
import 'package:nethive_neo/providers/fleet_provider.dart';
import 'package:nethive_neo/theme/theme.dart';
import 'package:nethive_neo/widgets/fleet_sidebar.dart';
import 'package:nethive_neo/widgets/fleet_app_bar.dart';
import 'package:nethive_neo/widgets/fleet_map.dart';
import 'package:nethive_neo/widgets/kpi_card.dart';
import 'package:nethive_neo/widgets/vehicle_list_item.dart';
import 'package:nethive_neo/widgets/simulation_controls.dart';
import 'package:nethive_neo/widgets/vehicle_detail_drawer.dart';
import 'package:nethive_neo/models/models.dart';

/// Página principal del dashboard de gestión de flotas
/// Muestra KPIs, mapa interactivo, lista de vehículos y controles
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
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < mobileSize;

    return Scaffold(
      backgroundColor: theme.background,
      appBar: isMobile ? const FleetAppBar(title: 'Dashboard') : null,
      body: Row(
        children: [
          // Sidebar para desktop
          if (!isMobile) const FleetSidebar(),

          // Contenido principal
          Expanded(
            child: _buildMainContent(context, isMobile),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent(BuildContext context, bool isMobile) {
    final theme = AppTheme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        // Layout adaptativo según ancho disponible
        final useVerticalLayout = constraints.maxWidth < 1200;

        return SingleChildScrollView(
          padding: EdgeInsets.all(isMobile ? 16 : 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Título y controles de simulación
              _buildHeader(theme, isMobile),
              const SizedBox(height: 24),

              // KPIs
              _buildKPIs(theme, isMobile),
              const SizedBox(height: 24),

              // Contenido principal: Mapa + Lista de vehículos
              if (useVerticalLayout)
                _buildVerticalLayout(theme, isMobile)
              else
                _buildHorizontalLayout(theme),
            ],
          ),
        );
      },
    );
  }

  /// Header con título y controles de simulación
  Widget _buildHeader(AppTheme theme, bool isMobile) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Dashboard de Flota',
                style: TextStyle(
                  fontSize: isMobile ? 22 : 28,
                  fontWeight: FontWeight.bold,
                  color: theme.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Monitoreo en tiempo real de $defaultFleetSize vehículos',
                style: TextStyle(
                  fontSize: 14,
                  color: theme.textSecondary,
                ),
              ),
            ],
          ),
        ),
        if (!isMobile) ...[
          const SizedBox(width: 16),
          const SimulationControls(),
        ],
      ],
    );
  }

  /// Grid de KPIs
  Widget _buildKPIs(AppTheme theme, bool isMobile) {
    final fleetProvider = context.watch<FleetProvider>();
    final kpis = fleetProvider.kpis;

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: isMobile ? 2 : 4,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: isMobile ? 1.3 : 1.5,
      children: [
        KpiCard(
          icon: Icons.directions_car,
          title: 'Vehículos Activos',
          value: '${kpis.activeVehicles}/${kpis.totalVehicles}',
          iconColor: theme.vehicleActive,
          compact: isMobile,
        ),
        KpiCard(
          icon: Icons.speed,
          title: 'Uptime',
          value: '${kpis.uptime.toStringAsFixed(1)}%',
          trend: kpis.uptime >= 95 ? '+2.3%' : '-1.2%',
          isTrendPositive: kpis.uptime >= 95,
          iconColor: theme.primary,
          compact: isMobile,
        ),
        KpiCard(
          icon: Icons.timeline,
          title: 'Eficiencia',
          value: '${kpis.efficiency.toStringAsFixed(1)}%',
          trend: '+1.5%',
          isTrendPositive: true,
          iconColor: theme.success,
          compact: isMobile,
        ),
        KpiCard(
          icon: Icons.warning_amber,
          title: 'Alertas',
          value: kpis.alertCount.toString(),
          iconColor: kpis.alertCount > 0 ? theme.vehicleAlert : theme.success,
          compact: isMobile,
        ),
      ],
    );
  }

  /// Layout vertical (mobile y tablets)
  Widget _buildVerticalLayout(AppTheme theme, bool isMobile) {
    return Column(
      children: [
        // Mapa
        FleetMapWidget(
          height: isMobile ? 350 : 500,
          selectedVehicleId: _selectedVehicleId,
          onVehicleSelected: (vehicleId) {
            setState(() {
              _selectedVehicleId = vehicleId;
            });
            _showVehicleDetails(vehicleId);
          },
        ),

        const SizedBox(height: 16),

        // Controles de simulación (mobile)
        if (isMobile) ...[
          const SimulationControls(),
          const SizedBox(height: 16),
        ],

        // Lista de vehículos
        _buildVehicleList(theme, isMobile),
      ],
    );
  }

  /// Layout horizontal (desktop grande)
  Widget _buildHorizontalLayout(AppTheme theme) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Mapa (60%)
        Expanded(
          flex: 6,
          child: FleetMapWidget(
            height: 600,
            selectedVehicleId: _selectedVehicleId,
            onVehicleSelected: (vehicleId) {
              setState(() {
                _selectedVehicleId = vehicleId;
              });
              _showVehicleDetails(vehicleId);
            },
          ),
        ),

        const SizedBox(width: 24),

        // Lista de vehículos (40%)
        Expanded(
          flex: 4,
          child: _buildVehicleList(theme, false),
        ),
      ],
    );
  }

  /// Lista de vehículos
  Widget _buildVehicleList(AppTheme theme, bool isMobile) {
    final fleetProvider = context.watch<FleetProvider>();

    return Container(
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header de la lista
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.local_shipping, color: theme.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Vehículos (${fleetProvider.vehicles.length})',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: theme.textPrimary,
                  ),
                ),
                const Spacer(),
                // Filtro rápido por estado
                _buildQuickFilter(theme),
              ],
            ),
          ),
          Divider(height: 1, color: theme.divider),

          // Lista de vehículos
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: fleetProvider.vehicles.length,
            separatorBuilder: (context, index) =>
                Divider(height: 1, color: theme.divider),
            itemBuilder: (context, index) {
              final vehicle = fleetProvider.vehicles[index];
              return VehicleListItem(
                vehicle: vehicle,
                isSelected: vehicle.id == _selectedVehicleId,
                onTap: () {
                  setState(() {
                    _selectedVehicleId = vehicle.id;
                  });
                  _showVehicleDetails(vehicle.id);
                },
                compact: isMobile,
              );
            },
          ),
        ],
      ),
    );
  }

  /// Filtro rápido de estados
  Widget _buildQuickFilter(AppTheme theme) {
    return PopupMenuButton<VehicleStatus?>(
      icon: Icon(Icons.filter_list, color: theme.textSecondary, size: 20),
      tooltip: 'Filtrar por estado',
      itemBuilder: (context) => [
        PopupMenuItem(
          value: null,
          child: const Text('Todos'),
        ),
        PopupMenuItem(
          value: VehicleStatus.active,
          child: Row(
            children: [
              Icon(Icons.circle, color: theme.vehicleActive, size: 12),
              const SizedBox(width: 8),
              const Text('Activos'),
            ],
          ),
        ),
        PopupMenuItem(
          value: VehicleStatus.maintenance,
          child: Row(
            children: [
              Icon(Icons.circle, color: theme.vehicleMaintenance, size: 12),
              const SizedBox(width: 8),
              const Text('Mantenimiento'),
            ],
          ),
        ),
        PopupMenuItem(
          value: VehicleStatus.stopped,
          child: Row(
            children: [
              Icon(Icons.circle, color: theme.vehicleStopped, size: 12),
              const SizedBox(width: 8),
              const Text('Detenidos'),
            ],
          ),
        ),
        PopupMenuItem(
          value: VehicleStatus.alert,
          child: Row(
            children: [
              Icon(Icons.circle, color: theme.vehicleAlert, size: 12),
              const SizedBox(width: 8),
              const Text('Con alertas'),
            ],
          ),
        ),
      ],
      onSelected: (status) {
        // TODO: Implementar filtro
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              status == null
                  ? 'Mostrando todos los vehículos'
                  : 'Filtro aplicado: ${status.name}',
            ),
          ),
        );
      },
    );
  }

  /// Muestra el drawer de detalles del vehículo
  void _showVehicleDetails(String vehicleId) {
    final isMobile = MediaQuery.of(context).size.width < mobileSize;

    if (isMobile) {
      // En mobile: bottom sheet
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => VehicleDetailDrawer(vehicleId: vehicleId),
      );
    } else {
      // En desktop: side drawer
      showDialog(
        context: context,
        barrierDismissible: true,
        builder: (context) => Align(
          alignment: Alignment.centerRight,
          child: Material(
            child: VehicleDetailDrawer(vehicleId: vehicleId),
          ),
        ),
      );
    }
  }
}
