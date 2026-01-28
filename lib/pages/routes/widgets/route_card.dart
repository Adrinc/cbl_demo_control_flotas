import 'package:flutter/material.dart';
import 'package:nethive_neo/data/routes_data.dart';
import 'package:nethive_neo/models/models.dart';
import 'package:nethive_neo/pages/routes/widgets/route_detail_modal.dart';
import 'package:nethive_neo/theme/theme.dart';

/// Tarjeta de ruta para vista móvil
class RouteCard extends StatelessWidget {
  final FleetRoute route;
  final int vehicleCount;

  const RouteCard({
    super.key,
    required this.route,
    required this.vehicleCount,
  });

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmall = screenWidth < 360;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => RouteDetailModal.show(context, route),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            color: theme.cardBackground,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: theme.divider,
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header con ID y badge de vehículos
              Container(
                padding: EdgeInsets.all(isVerySmall ? 12 : 16),
                decoration: BoxDecoration(
                  color: theme.routeColor.withOpacity(0.05),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                ),
                child: Row(
                  children: [
                    // Icono de ruta
                    Container(
                      padding: EdgeInsets.all(isVerySmall ? 8 : 10),
                      decoration: BoxDecoration(
                        color: theme.routeColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: theme.routeColor.withOpacity(0.3),
                          width: 1.5,
                        ),
                      ),
                      child: Icon(
                        Icons.route,
                        color: theme.routeColor,
                        size: isVerySmall ? 20 : 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    // ID de ruta
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            route.id,
                            style: TextStyle(
                              fontSize: isVerySmall ? 14 : 15,
                              fontWeight: FontWeight.bold,
                              color: theme.routeColor,
                              letterSpacing: 0.5,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            route.name,
                            style: TextStyle(
                              fontSize: isVerySmall ? 12 : 13,
                              color: theme.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Badge de vehículos
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isVerySmall ? 8 : 10,
                        vertical: isVerySmall ? 4 : 6,
                      ),
                      decoration: BoxDecoration(
                        gradient: vehicleCount > 0
                            ? LinearGradient(
                                colors: [
                                  theme.vehicleActive,
                                  theme.vehicleActive.withOpacity(0.8),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              )
                            : LinearGradient(
                                colors: [
                                  theme.vehicleStopped,
                                  theme.vehicleStopped.withOpacity(0.8),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: vehicleCount > 0
                            ? [
                                BoxShadow(
                                  color: theme.vehicleActive.withOpacity(0.3),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ]
                            : null,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.local_shipping,
                            color: Colors.white,
                            size: isVerySmall ? 12 : 14,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            vehicleCount.toString(),
                            style: TextStyle(
                              fontSize: isVerySmall ? 12 : 13,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Contenido principal
              Padding(
                padding: EdgeInsets.all(isVerySmall ? 12 : 16),
                child: Column(
                  children: [
                    // Origen y destino
                    _InfoContainer(
                      icon: Icons.location_on,
                      iconColor: theme.primary,
                      title: 'Origen',
                      value: route.origin,
                      theme: theme,
                      isVerySmall: isVerySmall,
                    ),
                    SizedBox(height: isVerySmall ? 8 : 10),
                    Center(
                      child: Icon(
                        Icons.arrow_downward,
                        size: isVerySmall ? 16 : 18,
                        color: theme.textSecondary,
                      ),
                    ),
                    SizedBox(height: isVerySmall ? 8 : 10),
                    _InfoContainer(
                      icon: Icons.flag,
                      iconColor: theme.error,
                      title: 'Destino',
                      value: route.destination,
                      theme: theme,
                      isVerySmall: isVerySmall,
                    ),
                    SizedBox(height: isVerySmall ? 12 : 16),

                    // Distancia y tiempo
                    Row(
                      children: [
                        Expanded(
                          child: _StatItem(
                            icon: Icons.straighten,
                            label: 'Distancia',
                            value: route.distanceFormatted,
                            color: theme.routeColor,
                            theme: theme,
                            isVerySmall: isVerySmall,
                          ),
                        ),
                        SizedBox(width: isVerySmall ? 8 : 12),
                        Expanded(
                          child: _StatItem(
                            icon: Icons.access_time,
                            label: 'Tiempo',
                            value: route.timeFormatted,
                            color: theme.primary,
                            theme: theme,
                            isVerySmall: isVerySmall,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Footer con acciones
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isVerySmall ? 12 : 16,
                  vertical: isVerySmall ? 10 : 12,
                ),
                decoration: BoxDecoration(
                  color: theme.background,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(16),
                    bottomRight: Radius.circular(16),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _ActionButton(
                        icon: Icons.visibility,
                        label: 'Ver Detalles',
                        color: theme.primary,
                        onTap: () => RouteDetailModal.show(context, route),
                        isVerySmall: isVerySmall,
                      ),
                    ),
                    SizedBox(width: isVerySmall ? 8 : 12),
                    Expanded(
                      child: _ActionButton(
                        icon: Icons.map,
                        label: 'Ver Mapa',
                        color: Colors.blue,
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  'Ver ${route.id} en mapa (en desarrollo)'),
                            ),
                          );
                        },
                        isVerySmall: isVerySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoContainer extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String value;
  final AppTheme theme;
  final bool isVerySmall;

  const _InfoContainer({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.value,
    required this.theme,
    required this.isVerySmall,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isVerySmall ? 10 : 12),
      decoration: BoxDecoration(
        color: theme.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: theme.divider,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(isVerySmall ? 6 : 8),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: isVerySmall ? 16 : 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: isVerySmall ? 11 : 12,
                    color: theme.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: isVerySmall ? 13 : 14,
                    color: theme.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final AppTheme theme;
  final bool isVerySmall;

  const _StatItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.theme,
    required this.isVerySmall,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isVerySmall ? 10 : 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: isVerySmall ? 18 : 20,
          ),
          SizedBox(height: isVerySmall ? 6 : 8),
          Text(
            value,
            style: TextStyle(
              fontSize: isVerySmall ? 14 : 15,
              fontWeight: FontWeight.bold,
              color: color,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: isVerySmall ? 10 : 11,
              color: theme.textSecondary,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool isVerySmall;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    required this.isVerySmall,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: EdgeInsets.symmetric(
            vertical: isVerySmall ? 8 : 10,
          ),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: color.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: isVerySmall ? 14 : 16,
                color: color,
              ),
              SizedBox(width: isVerySmall ? 4 : 6),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: isVerySmall ? 11 : 12,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
