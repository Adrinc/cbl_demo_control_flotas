import 'package:flutter/material.dart';
import 'package:nethive_neo/helpers/constants.dart';
import 'package:nethive_neo/theme/theme.dart';

/// Badge "MODO DEMO" para mostrar que la aplicación es una demostración
/// Siempre visible para que los usuarios sepan que están en un entorno de prueba
class DemoBadge extends StatelessWidget {
  /// Tamaño del badge (small, medium, large)
  final BadgeSize size;

  /// Si debe mostrarse con fondo completo o solo borde
  final bool filled;

  /// Si debe incluir el ícono
  final bool showIcon;

  const DemoBadge({
    Key? key,
    this.size = BadgeSize.medium,
    this.filled = true,
    this.showIcon = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final dimensions = _getDimensions();

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dimensions.paddingH,
        vertical: dimensions.paddingV,
      ),
      decoration: BoxDecoration(
        color:
            filled ? theme.primaryColor.withOpacity(0.1) : Colors.transparent,
        border: Border.all(
          color: theme.primaryColor,
          width: dimensions.borderWidth,
        ),
        borderRadius: BorderRadius.circular(dimensions.borderRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showIcon) ...[
            Icon(
              Icons.videogame_asset_rounded,
              size: dimensions.iconSize,
              color: theme.primaryColor,
            ),
            SizedBox(width: dimensions.spacing),
          ],
          Text(
            demoTag,
            style: TextStyle(
              fontSize: dimensions.fontSize,
              fontWeight: FontWeight.bold,
              color: theme.primaryColor,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  _BadgeDimensions _getDimensions() {
    switch (size) {
      case BadgeSize.small:
        return const _BadgeDimensions(
          paddingH: 8,
          paddingV: 4,
          fontSize: 10,
          iconSize: 14,
          borderWidth: 1,
          borderRadius: 4,
          spacing: 4,
        );
      case BadgeSize.medium:
        return const _BadgeDimensions(
          paddingH: 12,
          paddingV: 6,
          fontSize: 12,
          iconSize: 16,
          borderWidth: 1.5,
          borderRadius: 6,
          spacing: 6,
        );
      case BadgeSize.large:
        return const _BadgeDimensions(
          paddingH: 16,
          paddingV: 8,
          fontSize: 14,
          iconSize: 18,
          borderWidth: 2,
          borderRadius: 8,
          spacing: 8,
        );
    }
  }
}

/// Badge expandido con más información sobre la demo
class DemoBadgeExpanded extends StatelessWidget {
  const DemoBadgeExpanded({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: theme.primaryColor.withOpacity(0.1),
        border: Border.all(
          color: theme.primaryColor,
          width: 1.5,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.videogame_asset_rounded,
                size: 18,
                color: theme.primaryColor,
              ),
              const SizedBox(width: 8),
              Text(
                demoTag,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: theme.primaryColor,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            demoDisclaimer,
            style: TextStyle(
              fontSize: 11,
              color: theme.secondaryText,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}

/// Tamaños disponibles para el badge
enum BadgeSize {
  small,
  medium,
  large,
}

/// Dimensiones internas del badge
class _BadgeDimensions {
  final double paddingH;
  final double paddingV;
  final double fontSize;
  final double iconSize;
  final double borderWidth;
  final double borderRadius;
  final double spacing;

  const _BadgeDimensions({
    required this.paddingH,
    required this.paddingV,
    required this.fontSize,
    required this.iconSize,
    required this.borderWidth,
    required this.borderRadius,
    required this.spacing,
  });
}
