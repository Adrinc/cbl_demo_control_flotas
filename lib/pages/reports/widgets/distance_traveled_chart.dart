import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:nethive_neo/theme/theme.dart';

/// Gráfica de distancia recorrida con Syncfusion Charts
class DistanceTraveledChart extends StatelessWidget {
  final String period;

  const DistanceTraveledChart({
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
              const Icon(Icons.straighten, color: Colors.blue, size: 20),
              const SizedBox(width: 8),
              Text(
                'Distancia Recorrida',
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
                labelFormat: '{value}km',
                majorGridLines: MajorGridLines(
                  color: theme.divider.withOpacity(0.3),
                  dashArray: const [5, 5],
                ),
              ),
              series: <CartesianSeries>[
                SplineAreaSeries<_ChartData, String>(
                  dataSource: data,
                  xValueMapper: (_ChartData data, _) => data.label,
                  yValueMapper: (_ChartData data, _) => data.value,
                  color: Colors.blue.withOpacity(0.3),
                  borderWidth: 3,
                  borderColor: Colors.blue,
                  borderGradient: LinearGradient(
                    colors: [Colors.blue, Colors.blue.shade700],
                  ),
                  markerSettings: MarkerSettings(
                    isVisible: true,
                    height: 6,
                    width: 6,
                    borderWidth: 2,
                    borderColor: Colors.blue,
                    color: theme.cardBackground,
                  ),
                  dataLabelSettings: DataLabelSettings(
                    isVisible: true,
                    labelAlignment: ChartDataLabelAlignment.top,
                    textStyle: TextStyle(
                      fontSize: 10,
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
          _ChartData('00-06', 180),
          _ChartData('06-12', 420),
          _ChartData('12-18', 520),
          _ChartData('18-24', 280),
        ];
      case 'week':
        return [
          _ChartData('Lun', 1650),
          _ChartData('Mar', 1850),
          _ChartData('Mié', 1720),
          _ChartData('Jue', 1950),
          _ChartData('Vie', 2100),
          _ChartData('Sáb', 1400),
          _ChartData('Dom', 1200),
        ];
      case 'month':
        return [
          _ChartData('Sem 1', 6500),
          _ChartData('Sem 2', 7200),
          _ChartData('Sem 3', 6800),
          _ChartData('Sem 4', 7500),
        ];
      case 'year':
        return [
          _ChartData('Ene', 24500),
          _ChartData('Feb', 23800),
          _ChartData('Mar', 26200),
          _ChartData('Abr', 25400),
          _ChartData('May', 27100),
          _ChartData('Jun', 28300),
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

class _LineChartPainter extends CustomPainter {
  final List<_ChartData> data;
  final double maxValue;
  final Color color;

  _LineChartPainter(this.data, this.maxValue, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final pointPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    final points = <Offset>[];

    final chartHeight = size.height - 30; // Espacio para labels
    final segmentWidth = size.width / (data.length - 1);

    for (int i = 0; i < data.length; i++) {
      final x = i * segmentWidth;
      final y = chartHeight - (data[i].value / maxValue * chartHeight);
      points.add(Offset(x, y));

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    // Dibujar línea
    canvas.drawPath(path, paint);

    // Dibujar puntos
    for (final point in points) {
      canvas.drawCircle(point, 5, pointPaint);
      canvas.drawCircle(
        point,
        7,
        Paint()
          ..color = color.withOpacity(0.3)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
