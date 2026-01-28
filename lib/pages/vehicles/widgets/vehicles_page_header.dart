import 'package:flutter/material.dart';
import 'package:nethive_neo/models/models.dart';
import 'package:nethive_neo/theme/theme.dart';
import 'quick_stat_widget.dart';

const double _mobileBreakpoint = 768.0;

/// Header responsivo para la página de vehículos
/// Muestra título, contador y estadísticas de forma adaptativa
class VehiclesPageHeader extends StatelessWidget {
  final List<Vehicle> vehicles;

  const VehiclesPageHeader({
    super.key,
    required this.vehicles,
  });

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < _mobileBreakpoint;

    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      decoration: BoxDecoration(
        color: theme.cardBackground,
        border: Border(
          bottom: BorderSide(color: theme.divider, width: 1),
        ),
      ),
      child: isMobile ? _buildMobileLayout(theme) : _buildDesktopLayout(theme),
    );
  }

  Widget _buildMobileLayout(AppTheme theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Título e icono
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: theme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.local_shipping,
                color: theme.primary,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Gestión de Vehículos',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: theme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${vehicles.length} vehículos',
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Estadísticas en fila compacta
        Row(
          children: [
            Expanded(
              child: _buildCompactStat(
                theme,
                Icons.check_circle,
                vehicles
                    .where((v) => v.status == VehicleStatus.active)
                    .length
                    .toString(),
                'Activos',
                theme.success,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildCompactStat(
                theme,
                Icons.build_circle,
                vehicles
                    .where((v) => v.status == VehicleStatus.maintenance)
                    .length
                    .toString(),
                'Mant.',
                Colors.amber,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildCompactStat(
                theme,
                Icons.warning,
                vehicles
                    .where((v) => v.status == VehicleStatus.alert)
                    .length
                    .toString(),
                'Alertas',
                theme.error,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDesktopLayout(AppTheme theme) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.local_shipping,
            color: theme.primary,
            size: 28,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Gestión de Vehículos',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: theme.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${vehicles.length} vehículos en la flota',
                style: TextStyle(
                  fontSize: 14,
                  color: theme.textSecondary,
                ),
              ),
            ],
          ),
        ),
        // Estadísticas rápidas
        QuickStatWidget(
          icon: Icons.check_circle,
          value: vehicles
              .where((v) => v.status == VehicleStatus.active)
              .length
              .toString(),
          label: 'Activos',
          color: theme.success,
        ),
        const SizedBox(width: 16),
        QuickStatWidget(
          icon: Icons.build_circle,
          value: vehicles
              .where((v) => v.status == VehicleStatus.maintenance)
              .length
              .toString(),
          label: 'Mantenimiento',
          color: Colors.amber,
        ),
        const SizedBox(width: 16),
        QuickStatWidget(
          icon: Icons.warning,
          value: vehicles
              .where((v) => v.status == VehicleStatus.alert)
              .length
              .toString(),
          label: 'Alertas',
          color: theme.error,
        ),
      ],
    );
  }

  /// Versión compacta de estadística para mobile
  Widget _buildCompactStat(
    AppTheme theme,
    IconData icon,
    String value,
    String label,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: theme.textSecondary,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
