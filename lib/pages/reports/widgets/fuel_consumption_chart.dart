import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:nethive_neo/theme/theme.dart';

/// Gráfica de consumo de combustible con Syncfusion Charts
class FuelConsumptionChart extends StatelessWidget {
  final String period;

  const FuelConsumptionChart({
    super.key,
    required this.period,
  });

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);

    // Mock data para la gráfica
    final data = _getMockData(period);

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
              Icon(Icons.local_gas_station, color: Colors.orange, size: 20),
              const SizedBox(width: 8),
              Text(
                'Consumo de Combustible',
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
            height: 200,
            child: SfCartesianChart(
              primaryXAxis: CategoryAxis(
                labelStyle: TextStyle(color: theme.textSecondary, fontSize: 11),
                majorGridLines: const MajorGridLines(width: 0),
              ),
              primaryYAxis: NumericAxis(
                labelStyle: TextStyle(color: theme.textSecondary, fontSize: 11),
                labelFormat: '{value}L',
                majorGridLines: MajorGridLines(
                  color: theme.divider.withOpacity(0.3),
                  dashArray: const [5, 5],
                ),
              ),
              series: <CartesianSeries>[
                ColumnSeries<_ChartData, String>(
                  dataSource: data,
                  xValueMapper: (_ChartData data, _) => data.label,
                  yValueMapper: (_ChartData data, _) => data.value,
                  gradient: LinearGradient(
                    colors: [
                      Colors.orange,
                      Colors.orange.withOpacity(0.7),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(6),
                  ),
                  dataLabelSettings: DataLabelSettings(
                    isVisible: true,
                    labelAlignment: ChartDataLabelAlignment.top,
                    textStyle: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: theme.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<_ChartData> _getMockData(String period) {
    switch (period) {
      case 'day':
        return [
          _ChartData('00-06', 120),
          _ChartData('06-12', 280),
          _ChartData('12-18', 350),
          _ChartData('18-24', 180),
        ];
      case 'week':
        return [
          _ChartData('Lun', 450),
          _ChartData('Mar', 520),
          _ChartData('Mié', 480),
          _ChartData('Jue', 550),
          _ChartData('Vie', 590),
          _ChartData('Sáb', 380),
          _ChartData('Dom', 320),
        ];
      case 'month':
        return [
          _ChartData('Sem 1', 1850),
          _ChartData('Sem 2', 2100),
          _ChartData('Sem 3', 1950),
          _ChartData('Sem 4', 2200),
        ];
      case 'year':
        return [
          _ChartData('Ene', 3200),
          _ChartData('Feb', 3100),
          _ChartData('Mar', 3400),
          _ChartData('Abr', 3300),
          _ChartData('May', 3500),
          _ChartData('Jun', 3600),
        ];
      default:
        return [];
    }
  }
}

class _ChartData {
  final String label;
  final double value;

  _ChartData(this.label, this.value);
}
