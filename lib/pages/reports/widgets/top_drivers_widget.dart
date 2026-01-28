import 'package:flutter/material.dart';
import 'package:nethive_neo/pages/reports/reports_page.dart';
import 'package:nethive_neo/theme/theme.dart';

/// Widget de top conductores con rankings
class TopDriversWidget extends StatelessWidget {
  final List<DriverStats> drivers;

  const TopDriversWidget({
    super.key,
    required this.drivers,
  });

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);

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
              Icon(Icons.emoji_events, color: Colors.amber.shade700, size: 20),
              const SizedBox(width: 8),
              Text(
                'Mejores Conductores',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: theme.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...drivers.asMap().entries.map((entry) {
            final index = entry.key;
            final driver = entry.value;
            return _DriverRow(
              rank: index + 1,
              driver: driver,
              theme: theme,
            );
          }).toList(),
        ],
      ),
    );
  }
}

class _DriverRow extends StatelessWidget {
  final int rank;
  final DriverStats driver;
  final AppTheme theme;

  const _DriverRow({
    required this.rank,
    required this.driver,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final rankColor = rank == 1
        ? Colors.amber.shade700
        : rank == 2
            ? Colors.grey.shade600
            : rank == 3
                ? Colors.brown.shade600
                : theme.textSecondary;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: rank <= 3 ? rankColor.withOpacity(0.3) : theme.divider,
        ),
      ),
      child: Row(
        children: [
          // Ranking
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: rankColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '#$rank',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: rankColor,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Información del conductor
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  driver.name,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: theme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.local_shipping,
                        size: 12, color: theme.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      driver.vehicleId,
                      style: TextStyle(
                        fontSize: 11,
                        color: theme.textSecondary,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Estadísticas
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.straighten, size: 12, color: theme.textSecondary),
                  const SizedBox(width: 4),
                  Text(
                    '${driver.distanceKm.toInt()} km',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: theme.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: theme.success.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '${driver.efficiency.toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: theme.success,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
