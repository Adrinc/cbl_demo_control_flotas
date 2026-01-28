import 'package:flutter/material.dart';
import 'package:nethive_neo/helpers/constants.dart';
import 'package:nethive_neo/theme/theme.dart';

/// Header de la página de rutas con estadísticas
class RoutesPageHeader extends StatelessWidget {
  final int totalRoutes;
  final int activeRoutes;
  final int totalVehiclesOnRoute;

  const RoutesPageHeader({
    super.key,
    required this.totalRoutes,
    required this.activeRoutes,
    required this.totalVehiclesOnRoute,
  });

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < mobileSize;

    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      decoration: BoxDecoration(
        color: theme.cardBackground,
        border: Border(
          bottom: BorderSide(color: theme.divider, width: 1),
        ),
      ),
      child: isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTitle(theme),
                const SizedBox(height: 16),
                _buildStatsGrid(theme),
              ],
            )
          : Row(
              children: [
                _buildTitle(theme),
                const Spacer(),
                _buildStatsRow(theme),
              ],
            ),
    );
  }

  Widget _buildTitle(AppTheme theme) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.routeColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.route,
            color: theme.routeColor,
            size: 28,
          ),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Rutas de la Flota',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: theme.textPrimary,
              ),
            ),
            Text(
              'Gestión y monitoreo de rutas',
              style: TextStyle(
                fontSize: 14,
                color: theme.textSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatsRow(AppTheme theme) {
    return Row(
      children: [
        _QuickStatWidget(
          label: 'Total Rutas',
          value: totalRoutes.toString(),
          icon: Icons.route,
          color: theme.routeColor,
        ),
        const SizedBox(width: 24),
        _QuickStatWidget(
          label: 'Rutas Activas',
          value: activeRoutes.toString(),
          icon: Icons.check_circle,
          color: theme.vehicleActive,
        ),
        const SizedBox(width: 24),
        _QuickStatWidget(
          label: 'Vehículos en Ruta',
          value: totalVehiclesOnRoute.toString(),
          icon: Icons.local_shipping,
          color: theme.primary,
        ),
      ],
    );
  }

  Widget _buildStatsGrid(AppTheme theme) {
    return Column(
      children: [
        _QuickStatWidget(
          label: 'Total Rutas',
          value: totalRoutes.toString(),
          icon: Icons.route,
          color: theme.routeColor,
          isCompact: true,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _QuickStatWidget(
                label: 'Activas',
                value: activeRoutes.toString(),
                icon: Icons.check_circle,
                color: theme.vehicleActive,
                isCompact: true,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _QuickStatWidget(
                label: 'Vehículos',
                value: totalVehiclesOnRoute.toString(),
                icon: Icons.local_shipping,
                color: theme.primary,
                isCompact: true,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _QuickStatWidget extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final bool isCompact;

  const _QuickStatWidget({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);

    return Container(
      padding: EdgeInsets.all(isCompact ? 12 : 16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: isCompact ? MainAxisSize.max : MainAxisSize.min,
        children: [
          Container(
            padding: EdgeInsets.all(isCompact ? 8 : 10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: color,
              size: isCompact ? 18 : 20,
            ),
          ),
          SizedBox(width: isCompact ? 12 : 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: isCompact ? 20 : 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                  height: 1,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: isCompact ? 12 : 13,
                  color: theme.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
