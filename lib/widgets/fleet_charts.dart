import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:nethive_neo/models/models.dart';
import 'package:nethive_neo/providers/fleet_view_provider.dart';
import 'package:nethive_neo/theme/theme.dart';

/// Widget que muestra gráficos profesionales de la flota
/// Utiliza Syncfusion Charts para visualizaciones avanzadas
class FleetChartsView extends StatelessWidget {
  final List<Vehicle> vehicles;

  const FleetChartsView({
    Key? key,
    required this.vehicles,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 768;

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header con título y botón toggle
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Análisis de Flota',
                      style: TextStyle(
                        fontSize: isMobile ? 22 : 28,
                        fontWeight: FontWeight.bold,
                        color: theme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Visualización de datos y estadísticas en tiempo real',
                      style: TextStyle(
                        fontSize: 14,
                        color: theme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              _DashboardToggleButton(isMobile: isMobile),
            ],
          ),
          const SizedBox(height: 24),

          // Gráficos en grid responsive
          if (isMobile)
            _buildMobileLayout(theme)
          else
            _buildDesktopLayout(theme),
        ],
      ),
    );
  }

  Widget _buildMobileLayout(AppTheme theme) {
    return Column(
      children: [
        _buildVehicleStatusChart(theme),
        const SizedBox(height: 20),
        _buildVehicleTypeChart(theme),
        const SizedBox(height: 20),
        _buildSpeedDistributionChart(theme),
        const SizedBox(height: 20),
        _buildFuelConsumptionChart(theme),
      ],
    );
  }

  Widget _buildDesktopLayout(AppTheme theme) {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildVehicleStatusChart(theme)),
            const SizedBox(width: 20),
            Expanded(child: _buildVehicleTypeChart(theme)),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildSpeedDistributionChart(theme)),
            const SizedBox(width: 20),
            Expanded(child: _buildFuelConsumptionChart(theme)),
          ],
        ),
      ],
    );
  }

  /// Gráfico de dona: Estado de vehículos
  Widget _buildVehicleStatusChart(AppTheme theme) {
    final statusData = _getStatusData();

    return _ChartCard(
      title: 'Estado de Vehículos',
      theme: theme,
      child: SfCircularChart(
        legend: Legend(
          isVisible: true,
          position: LegendPosition.bottom,
          textStyle: TextStyle(color: theme.textPrimary, fontSize: 12),
        ),
        series: <CircularSeries>[
          DoughnutSeries<_StatusData, String>(
            dataSource: statusData,
            xValueMapper: (_StatusData data, _) => data.status,
            yValueMapper: (_StatusData data, _) => data.count,
            pointColorMapper: (_StatusData data, _) => data.color,
            dataLabelMapper: (_StatusData data, _) => '${data.count}',
            dataLabelSettings: const DataLabelSettings(
              isVisible: true,
              labelPosition: ChartDataLabelPosition.inside,
              textStyle: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            innerRadius: '60%',
          ),
        ],
      ),
    );
  }

  /// Gráfico de barras: Tipos de vehículos
  Widget _buildVehicleTypeChart(AppTheme theme) {
    final typeData = _getVehicleTypeData();

    return _ChartCard(
      title: 'Distribución por Tipo',
      theme: theme,
      child: SfCartesianChart(
        primaryXAxis: CategoryAxis(
          labelStyle: TextStyle(color: theme.textSecondary, fontSize: 12),
          majorGridLines: const MajorGridLines(width: 0),
        ),
        primaryYAxis: NumericAxis(
          labelStyle: TextStyle(color: theme.textSecondary, fontSize: 12),
          majorGridLines: MajorGridLines(
            color: theme.divider,
            dashArray: const [5, 5],
          ),
        ),
        series: <CartesianSeries>[
          ColumnSeries<_VehicleTypeData, String>(
            dataSource: typeData,
            xValueMapper: (_VehicleTypeData data, _) => data.type,
            yValueMapper: (_VehicleTypeData data, _) => data.count,
            pointColorMapper: (_VehicleTypeData data, _) => data.color,
            dataLabelSettings: const DataLabelSettings(
              isVisible: true,
              textStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
          ),
        ],
      ),
    );
  }

  /// Gráfico de área: Distribución de velocidades
  Widget _buildSpeedDistributionChart(AppTheme theme) {
    final speedData = _getSpeedDistributionData();

    return _ChartCard(
      title: 'Velocidad de Vehículos',
      theme: theme,
      child: SfCartesianChart(
        primaryXAxis: CategoryAxis(
          labelStyle: TextStyle(color: theme.textSecondary, fontSize: 11),
          majorGridLines: const MajorGridLines(width: 0),
        ),
        primaryYAxis: NumericAxis(
          labelStyle: TextStyle(color: theme.textSecondary, fontSize: 12),
          title: AxisTitle(
            text: 'Número de vehículos',
            textStyle: TextStyle(color: theme.textSecondary, fontSize: 12),
          ),
          majorGridLines: MajorGridLines(
            color: theme.divider,
            dashArray: const [5, 5],
          ),
        ),
        series: <CartesianSeries>[
          SplineAreaSeries<_SpeedData, String>(
            dataSource: speedData,
            xValueMapper: (_SpeedData data, _) => data.range,
            yValueMapper: (_SpeedData data, _) => data.count,
            color: theme.primary.withOpacity(0.3),
            borderColor: theme.primary,
            borderWidth: 2,
            markerSettings: MarkerSettings(
              isVisible: true,
              color: theme.primary,
              borderColor: Colors.white,
              borderWidth: 2,
            ),
          ),
        ],
      ),
    );
  }

  /// Gráfico de columnas apiladas: Consumo de combustible
  Widget _buildFuelConsumptionChart(AppTheme theme) {
    final fuelData = _getFuelData();

    return _ChartCard(
      title: 'Nivel de Combustible',
      theme: theme,
      child: SfCartesianChart(
        primaryXAxis: CategoryAxis(
          labelStyle: TextStyle(color: theme.textSecondary, fontSize: 12),
          majorGridLines: const MajorGridLines(width: 0),
        ),
        primaryYAxis: NumericAxis(
          labelStyle: TextStyle(color: theme.textSecondary, fontSize: 12),
          title: AxisTitle(
            text: 'Vehículos',
            textStyle: TextStyle(color: theme.textSecondary, fontSize: 12),
          ),
          majorGridLines: MajorGridLines(
            color: theme.divider,
            dashArray: const [5, 5],
          ),
        ),
        series: <CartesianSeries>[
          ColumnSeries<_FuelData, String>(
            dataSource: fuelData,
            xValueMapper: (_FuelData data, _) => data.level,
            yValueMapper: (_FuelData data, _) => data.count,
            pointColorMapper: (_FuelData data, _) => data.color,
            dataLabelSettings: const DataLabelSettings(
              isVisible: true,
              textStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
          ),
        ],
      ),
    );
  }

  // Métodos de procesamiento de datos

  List<_StatusData> _getStatusData() {
    final activeCount =
        vehicles.where((v) => v.status == VehicleStatus.active).length;
    final maintenanceCount =
        vehicles.where((v) => v.status == VehicleStatus.maintenance).length;
    final stoppedCount =
        vehicles.where((v) => v.status == VehicleStatus.stopped).length;
    final alertCount =
        vehicles.where((v) => v.status == VehicleStatus.alert).length;

    return [
      _StatusData('Activo', activeCount, const Color(0xFF10B981)),
      _StatusData('Mantenimiento', maintenanceCount, const Color(0xFFF59E0B)),
      _StatusData('Detenido', stoppedCount, const Color(0xFF6B7280)),
      _StatusData('Alerta', alertCount, const Color(0xFFEF4444)),
    ];
  }

  List<_VehicleTypeData> _getVehicleTypeData() {
    final truckCount =
        vehicles.where((v) => v.type == VehicleType.truck).length;
    final vanCount = vehicles.where((v) => v.type == VehicleType.van).length;
    final carCount = vehicles.where((v) => v.type == VehicleType.car).length;

    return [
      _VehicleTypeData('Camión', truckCount, const Color(0xFF2563EB)),
      _VehicleTypeData('Furgoneta', vanCount, const Color(0xFF10B981)),
      _VehicleTypeData('Auto', carCount, const Color(0xFF8B5CF6)),
    ];
  }

  List<_SpeedData> _getSpeedDistributionData() {
    final range1 = vehicles.where((v) => v.speed < 30).length;
    final range2 = vehicles.where((v) => v.speed >= 30 && v.speed < 50).length;
    final range3 = vehicles.where((v) => v.speed >= 50 && v.speed < 70).length;
    final range4 = vehicles.where((v) => v.speed >= 70 && v.speed < 90).length;
    final range5 = vehicles.where((v) => v.speed >= 90).length;

    return [
      _SpeedData('0-30', range1),
      _SpeedData('30-50', range2),
      _SpeedData('50-70', range3),
      _SpeedData('70-90', range4),
      _SpeedData('90+', range5),
    ];
  }

  List<_FuelData> _getFuelData() {
    final critical = vehicles.where((v) => v.fuel < 20).length;
    final low = vehicles.where((v) => v.fuel >= 20 && v.fuel < 50).length;
    final medium = vehicles.where((v) => v.fuel >= 50 && v.fuel < 80).length;
    final high = vehicles.where((v) => v.fuel >= 80).length;

    return [
      _FuelData('Crítico\n(<20%)', critical, const Color(0xFFEF4444)),
      _FuelData('Bajo\n(20-50%)', low, const Color(0xFFF59E0B)),
      _FuelData('Medio\n(50-80%)', medium, const Color(0xFF3B82F6)),
      _FuelData('Alto\n(>80%)', high, const Color(0xFF10B981)),
    ];
  }
}

// Widgets de soporte

class _ChartCard extends StatelessWidget {
  final String title;
  final AppTheme theme;
  final Widget child;

  const _ChartCard({
    required this.title,
    required this.theme,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.divider),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: theme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 300,
            child: child,
          ),
        ],
      ),
    );
  }
}

// Modelos de datos para gráficos

class _StatusData {
  final String status;
  final int count;
  final Color color;

  _StatusData(this.status, this.count, this.color);
}

class _VehicleTypeData {
  final String type;
  final int count;
  final Color color;

  _VehicleTypeData(this.type, this.count, this.color);
}

class _SpeedData {
  final String range;
  final int count;

  _SpeedData(this.range, this.count);
}

class _FuelData {
  final String level;
  final int count;
  final Color color;

  _FuelData(this.level, this.count, this.color);
}

/// Botón para volver a la vista de mapa desde el dashboard
class _DashboardToggleButton extends StatelessWidget {
  final bool isMobile;

  const _DashboardToggleButton({required this.isMobile});

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final viewProvider = context.read<FleetViewProvider>();

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: viewProvider.showMapView,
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
                Icons.map,
                size: isMobile ? 18 : 20,
                color: Colors.white,
              ),
              if (!isMobile) ...[
                const SizedBox(width: 8),
                const Text(
                  'Ver Mapa',
                  style: TextStyle(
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
