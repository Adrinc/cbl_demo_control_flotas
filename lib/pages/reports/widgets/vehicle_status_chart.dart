import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:nethive_neo/theme/theme.dart';

/// Gráfica de distribución de estado de vehículos con Syncfusion Charts
class VehicleStatusChart extends StatelessWidget {
  final int activeVehicles;
  final int maintenanceVehicles;
  final int stoppedVehicles;
  final int alertVehicles;

  const VehicleStatusChart({
    super.key,
    required this.activeVehicles,
    required this.maintenanceVehicles,
    required this.stoppedVehicles,
    required this.alertVehicles,
  });

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);

    final statusData = [
      _StatusData('Activos', activeVehicles, theme.success),
      _StatusData('Mantenimiento', maintenanceVehicles, Colors.amber),
      _StatusData('Detenidos', stoppedVehicles, Colors.grey),
      _StatusData('Alertas', alertVehicles, theme.error),
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardBackground,
        borderRadius: BorderRadius.circular(16),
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
          Row(
            children: [
              Icon(Icons.pie_chart, color: theme.primary, size: 20),
              const SizedBox(width: 8),
              Text(
                'Estado de Vehículos',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: theme.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 240,
            child: SfCartesianChart(
              primaryXAxis: CategoryAxis(
                labelStyle: TextStyle(
                  color: theme.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
                majorGridLines: const MajorGridLines(width: 0),
              ),
              primaryYAxis: NumericAxis(
                labelStyle: TextStyle(color: theme.textSecondary, fontSize: 11),
                majorGridLines: MajorGridLines(
                  color: theme.divider.withOpacity(0.3),
                  dashArray: const [5, 5],
                ),
                minimum: 0,
              ),
              series: <CartesianSeries>[
                BarSeries<_StatusData, String>(
                  dataSource: statusData,
                  xValueMapper: (_StatusData data, _) => data.status,
                  yValueMapper: (_StatusData data, _) => data.count,
                  pointColorMapper: (_StatusData data, _) => data.color,
                  borderRadius: const BorderRadius.horizontal(
                    right: Radius.circular(6),
                  ),
                  dataLabelSettings: DataLabelSettings(
                    isVisible: true,
                    labelAlignment: ChartDataLabelAlignment.outer,
                    textStyle: TextStyle(
                      color: theme.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  spacing: 0.2,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusData {
  final String status;
  final int count;
  final Color color;

  _StatusData(this.status, this.count, this.color);
}
