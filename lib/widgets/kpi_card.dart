import 'package:flutter/material.dart';
import 'package:nethive_neo/theme/theme.dart';

/// Card para mostrar KPIs (Key Performance Indicators) de la flota
/// Diseño: Ícono + Título + Valor grande + Tendencia opcional
class KpiCard extends StatelessWidget {
  /// Título del KPI
  final String title;

  /// Valor principal del KPI
  final String value;

  /// Ícono representativo
  final IconData icon;

  /// Color del ícono (opcional, usa primary color por defecto)
  final Color? iconColor;

  /// Subtítulo o descripción adicional (opcional)
  final String? subtitle;

  /// Tendencia o cambio porcentual (opcional)
  /// Ejemplo: "+5.2%" o "-1.8%"
  final String? trend;

  /// Si la tendencia es positiva (verde) o negativa (roja)
  final bool? isTrendPositive;

  /// Si debe ser compacto (para móviles)
  final bool compact;

  const KpiCard({
    Key? key,
    required this.title,
    required this.value,
    required this.icon,
    this.iconColor,
    this.subtitle,
    this.trend,
    this.isTrendPositive,
    this.compact = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final effectiveIconColor = iconColor ?? theme.primaryColor;

    return Container(
      padding: EdgeInsets.all(compact ? 12 : 20),
      decoration: BoxDecoration(
        color: theme.secondaryBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.tertiaryBackground,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: theme.transparentBackground,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header: Ícono + Título
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(compact ? 8 : 10),
                decoration: BoxDecoration(
                  color: effectiveIconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  size: compact ? 20 : 24,
                  color: effectiveIconColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: compact ? 12 : 14,
                    fontWeight: FontWeight.w500,
                    color: theme.secondaryText,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (trend != null) _buildTrendIndicator(theme),
            ],
          ),

          SizedBox(height: compact ? 8 : 12),

          // Valor principal
          Text(
            value,
            style: TextStyle(
              fontSize: compact ? 24 : 32,
              fontWeight: FontWeight.bold,
              color: theme.primaryText,
            ),
          ),

          // Subtítulo opcional
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              style: TextStyle(
                fontSize: compact ? 11 : 12,
                color: theme.tertiaryText,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTrendIndicator(AppTheme theme) {
    if (trend == null) return const SizedBox.shrink();

    final isPositive = isTrendPositive ?? true;
    final color = isPositive ? theme.success : theme.error;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isPositive ? Icons.arrow_upward : Icons.arrow_downward,
            size: 12,
            color: color,
          ),
          const SizedBox(width: 2),
          Text(
            trend!,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Card de KPI estilo compacto horizontal
class KpiCardHorizontal extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color? color;

  const KpiCardHorizontal({
    Key? key,
    required this.label,
    required this.value,
    required this.icon,
    this.color,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final effectiveColor = color ?? theme.primaryColor;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: theme.secondaryBackground,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: theme.tertiaryBackground,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 24,
            color: effectiveColor,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: theme.secondaryText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: theme.primaryText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
