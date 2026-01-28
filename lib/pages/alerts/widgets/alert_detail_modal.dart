import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nethive_neo/models/models.dart';
import 'package:nethive_neo/providers/fleet_provider.dart';
import 'package:nethive_neo/theme/theme.dart';

/// Modal de detalles de alerta
class AlertDetailModal {
  static void show(BuildContext context, Alert alert) {
    final theme = AppTheme.of(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        decoration: BoxDecoration(
          color: theme.cardBackground,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ModalHeader(alert: alert),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _AlertInfo(alert: alert),
                    const SizedBox(height: 20),
                    _VehicleInfo(alert: alert),
                    const SizedBox(height: 20),
                    _TimelineInfo(alert: alert),
                  ],
                ),
              ),
            ),
            _ActionButtons(alert: alert),
          ],
        ),
      ),
    );
  }
}

class _ModalHeader extends StatelessWidget {
  final Alert alert;

  const _ModalHeader({required this.alert});

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final severityColor = _getSeverityColor(alert.severity, theme);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [severityColor, severityColor.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: severityColor.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child:
                Icon(_getAlertIcon(alert.type), color: Colors.white, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  alert.type.displayName,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  alert.id,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withOpacity(0.9),
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Color _getSeverityColor(AlertSeverity severity, AppTheme theme) {
    switch (severity) {
      case AlertSeverity.critical:
        return theme.error;
      case AlertSeverity.high:
        return Colors.orange;
      case AlertSeverity.medium:
        return Colors.amber.shade700;
      case AlertSeverity.low:
        return theme.primary;
    }
  }

  IconData _getAlertIcon(AlertType type) {
    switch (type) {
      case AlertType.maintenance:
        return Icons.build;
      case AlertType.fuel:
        return Icons.local_gas_station;
      case AlertType.speed:
        return Icons.speed;
      case AlertType.temperature:
        return Icons.thermostat;
      case AlertType.battery:
        return Icons.battery_alert;
      case AlertType.tire:
        return Icons.tire_repair;
      case AlertType.other:
        return Icons.warning;
    }
  }
}

class _AlertInfo extends StatelessWidget {
  final Alert alert;

  const _AlertInfo({required this.alert});

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final severityColor = _getSeverityColor(alert.severity, theme);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: severityColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: severityColor.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info, color: severityColor, size: 20),
              const SizedBox(width: 8),
              Text(
                'Información de la Alerta',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: theme.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _InfoRow('Severidad:', alert.severity.displayName, severityColor),
          const SizedBox(height: 8),
          _InfoRow('Tipo:', alert.type.displayName, theme.textPrimary),
          const SizedBox(height: 8),
          _InfoRow('Estado:', alert.isResolved ? 'Resuelta' : 'Activa',
              alert.isResolved ? theme.success : theme.error),
          const SizedBox(height: 12),
          Divider(color: theme.divider),
          const SizedBox(height: 12),
          Text(
            'Descripción:',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: theme.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            alert.message,
            style: TextStyle(
              fontSize: 14,
              color: theme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Color _getSeverityColor(AlertSeverity severity, AppTheme theme) {
    switch (severity) {
      case AlertSeverity.critical:
        return theme.error;
      case AlertSeverity.high:
        return Colors.orange;
      case AlertSeverity.medium:
        return Colors.amber.shade700;
      case AlertSeverity.low:
        return theme.primary;
    }
  }
}

class _VehicleInfo extends StatelessWidget {
  final Alert alert;

  const _VehicleInfo({required this.alert});

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final fleetProvider = context.read<FleetProvider>();
    final vehicle = fleetProvider.vehicles.firstWhere(
      (v) => v.id == alert.vehicleId,
      orElse: () => fleetProvider.vehicles.first,
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.primary.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.local_shipping, color: theme.primary, size: 20),
              const SizedBox(width: 8),
              Text(
                'Vehículo Afectado',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: theme.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _InfoRow('ID:', vehicle.id, theme.textPrimary),
          const SizedBox(height: 8),
          _InfoRow(
              'Conductor:', vehicle.driver ?? 'Sin asignar', theme.textPrimary),
          const SizedBox(height: 8),
          _InfoRow('Placa:', vehicle.plate, theme.textPrimary),
          const SizedBox(height: 8),
          _InfoRow('Combustible:', '${vehicle.fuel?.toStringAsFixed(1)}%',
              theme.textPrimary),
        ],
      ),
    );
  }
}

class _TimelineInfo extends StatelessWidget {
  final Alert alert;

  const _TimelineInfo({required this.alert});

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.timeline, color: theme.textSecondary, size: 20),
              const SizedBox(width: 8),
              Text(
                'Línea de Tiempo',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: theme.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _TimelineItem(
            icon: Icons.notifications_active,
            title: 'Alerta Generada',
            time: alert.timestamp,
            isFirst: true,
          ),
          if (alert.isResolved && alert.resolvedAt != null)
            _TimelineItem(
              icon: Icons.check_circle,
              title: 'Alerta Resuelta',
              time: alert.resolvedAt!,
              isLast: true,
            ),
        ],
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final DateTime time;
  final bool isFirst;
  final bool isLast;

  const _TimelineItem({
    required this.icon,
    required this.title,
    required this.time,
    this.isFirst = false,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: theme.primary.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 16, color: theme.primary),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 40,
                color: theme.divider,
                margin: const EdgeInsets.symmetric(vertical: 4),
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: theme.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _formatDateTime(time),
                style: TextStyle(
                  fontSize: 12,
                  color: theme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatDateTime(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}

class _ActionButtons extends StatelessWidget {
  final Alert alert;

  const _ActionButtons({required this.alert});

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.background,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(20)),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: OutlinedButton.styleFrom(
                foregroundColor: theme.textSecondary,
                side: BorderSide(color: theme.divider),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text('Cerrar'),
            ),
          ),
          if (!alert.isResolved) ...[
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Alerta ${alert.id} marcada como resuelta'),
                      backgroundColor: theme.success,
                    ),
                  );
                },
                icon: const Icon(Icons.check, size: 18),
                label: const Text('Resolver'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.success,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _InfoRow(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 90,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: theme.textSecondary,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}
