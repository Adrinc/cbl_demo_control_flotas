import 'package:flutter/material.dart';
import 'package:nethive_neo/theme/theme.dart';

/// Header de la página de reportes con selector de período
class ReportsPageHeader extends StatelessWidget {
  final String selectedPeriod;
  final ValueChanged<String> onPeriodChanged;

  const ReportsPageHeader({
    super.key,
    required this.selectedPeriod,
    required this.onPeriodChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardBackground,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.analytics, color: theme.primary, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Reportes y Estadísticas',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: theme.textPrimary,
                  ),
                ),
                Text(
                  'Análisis de rendimiento de la flota',
                  style: TextStyle(
                    fontSize: 13,
                    color: theme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: theme.background,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: theme.divider),
            ),
            child: DropdownButton<String>(
              value: selectedPeriod,
              underline: const SizedBox(),
              dropdownColor: theme.cardBackground,
              icon: Icon(Icons.arrow_drop_down, color: theme.textSecondary),
              style: TextStyle(color: theme.textPrimary, fontSize: 13),
              items: const [
                DropdownMenuItem(value: 'day', child: Text('Hoy')),
                DropdownMenuItem(value: 'week', child: Text('Esta semana')),
                DropdownMenuItem(value: 'month', child: Text('Este mes')),
                DropdownMenuItem(value: 'year', child: Text('Este año')),
              ],
              onChanged: (value) => onPeriodChanged(value!),
            ),
          ),
        ],
      ),
    );
  }
}
