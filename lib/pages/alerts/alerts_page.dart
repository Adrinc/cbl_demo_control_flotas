import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nethive_neo/data/mock_data.dart';
import 'package:nethive_neo/helpers/constants.dart';
import 'package:nethive_neo/models/models.dart';
import 'package:nethive_neo/providers/fleet_provider.dart';
import 'package:nethive_neo/theme/theme.dart';
import 'package:nethive_neo/pages/alerts/widgets/widgets.dart';

/// Página de gestión de alertas de la flota
/// Vista responsive: Lista/Grid según dispositivo
class AlertsPage extends StatefulWidget {
  const AlertsPage({super.key});

  @override
  State<AlertsPage> createState() => _AlertsPageState();
}

class _AlertsPageState extends State<AlertsPage> {
  String _filterSeverity = 'all';
  String _filterType = 'all';
  bool _showResolvedAlerts = false;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < mobileSize;
    final fleetProvider = context.watch<FleetProvider>();

    // Obtener todas las alertas
    var alerts = List<Alert>.from(mockAlerts);

    // Agregar alertas de vehículos
    for (var vehicle in fleetProvider.vehicles) {
      if (vehicle.alertIds != null) {
        for (var alertId in vehicle.alertIds!) {
          final existingAlert = alerts.any((a) => a.id == alertId);
          if (!existingAlert) {
            alerts.add(mockAlerts.firstWhere((a) => a.id == alertId));
          }
        }
      }
    }

    // Aplicar filtros
    var filteredAlerts = alerts.where((alert) {
      if (!_showResolvedAlerts && alert.isResolved) return false;
      if (_filterSeverity != 'all' && alert.severity.name != _filterSeverity)
        return false;
      if (_filterType != 'all' && alert.type.name != _filterType) return false;
      return true;
    }).toList();

    // Ordenar por timestamp (más recientes primero)
    filteredAlerts.sort((a, b) => b.timestamp.compareTo(a.timestamp));

    return Scaffold(
      backgroundColor: theme.background,
      body: Column(
        children: [
          // Header con estadísticas
          AlertsPageHeader(
            totalAlerts: alerts.where((a) => !a.isResolved).length,
            criticalAlerts: alerts
                .where((a) =>
                    !a.isResolved && a.severity == AlertSeverity.critical)
                .length,
            highAlerts: alerts
                .where((a) => !a.isResolved && a.severity == AlertSeverity.high)
                .length,
          ),

          // Filtros
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.cardBackground,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: isMobile
                ? _buildMobileFilters(theme)
                : _buildDesktopFilters(theme),
          ),

          // Lista de alertas
          Expanded(
            child: filteredAlerts.isEmpty
                ? _buildEmptyState(theme)
                : Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    child: isMobile
                        ? _buildMobileList(filteredAlerts, theme)
                        : _buildDesktopGrid(filteredAlerts, theme),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopFilters(AppTheme theme) {
    return Row(
      children: [
        Icon(Icons.filter_list, color: theme.textSecondary, size: 20),
        const SizedBox(width: 12),
        Text(
          'Filtros:',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: theme.textPrimary,
          ),
        ),
        const SizedBox(width: 20),
        _buildSeverityFilter(theme),
        const SizedBox(width: 16),
        _buildTypeFilter(theme),
        const SizedBox(width: 16),
        _buildResolvedSwitch(theme),
      ],
    );
  }

  Widget _buildMobileFilters(AppTheme theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.filter_list, color: theme.textSecondary, size: 20),
            const SizedBox(width: 12),
            Text(
              'Filtros',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: theme.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildSeverityFilter(theme)),
            const SizedBox(width: 8),
            Expanded(child: _buildTypeFilter(theme)),
          ],
        ),
        const SizedBox(height: 8),
        _buildResolvedSwitch(theme),
      ],
    );
  }

  Widget _buildSeverityFilter(AppTheme theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: theme.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.divider),
      ),
      child: DropdownButton<String>(
        value: _filterSeverity,
        underline: const SizedBox(),
        dropdownColor: theme.cardBackground,
        icon: Icon(Icons.arrow_drop_down, color: theme.textSecondary),
        style: TextStyle(color: theme.textPrimary, fontSize: 13),
        items: [
          DropdownMenuItem(value: 'all', child: Text('Todas las severidades')),
          DropdownMenuItem(value: 'critical', child: Text('Críticas')),
          DropdownMenuItem(value: 'high', child: Text('Altas')),
          DropdownMenuItem(value: 'medium', child: Text('Medias')),
          DropdownMenuItem(value: 'low', child: Text('Bajas')),
        ],
        onChanged: (value) => setState(() => _filterSeverity = value!),
      ),
    );
  }

  Widget _buildTypeFilter(AppTheme theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: theme.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.divider),
      ),
      child: DropdownButton<String>(
        value: _filterType,
        underline: const SizedBox(),
        dropdownColor: theme.cardBackground,
        icon: Icon(Icons.arrow_drop_down, color: theme.textSecondary),
        style: TextStyle(color: theme.textPrimary, fontSize: 13),
        items: [
          DropdownMenuItem(value: 'all', child: Text('Todos los tipos')),
          DropdownMenuItem(value: 'maintenance', child: Text('Mantenimiento')),
          DropdownMenuItem(value: 'fuel', child: Text('Combustible')),
          DropdownMenuItem(value: 'speed', child: Text('Velocidad')),
          DropdownMenuItem(value: 'tire', child: Text('Neumáticos')),
          DropdownMenuItem(value: 'battery', child: Text('Batería')),
          DropdownMenuItem(value: 'temperature', child: Text('Temperatura')),
          DropdownMenuItem(value: 'other', child: Text('Otros')),
        ],
        onChanged: (value) => setState(() => _filterType = value!),
      ),
    );
  }

  Widget _buildResolvedSwitch(AppTheme theme) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Switch(
          value: _showResolvedAlerts,
          onChanged: (value) => setState(() => _showResolvedAlerts = value),
          activeColor: theme.primary,
        ),
        const SizedBox(width: 8),
        Text(
          'Mostrar resueltas',
          style: TextStyle(
            fontSize: 13,
            color: theme.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildMobileList(List<Alert> alerts, AppTheme theme) {
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 16),
      itemCount: alerts.length,
      itemBuilder: (context, index) {
        return AlertCard(
          alert: alerts[index],
          onResolve: () => _resolveAlert(alerts[index]),
          onViewDetails: () => _showAlertDetails(alerts[index]),
        );
      },
    );
  }

  Widget _buildDesktopGrid(List<Alert> alerts, AppTheme theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 16),
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        children: alerts.map((alert) {
          return SizedBox(
            width: 520,
            height: 300,
            child: AlertCard(
              alert: alert,
              onResolve: () => _resolveAlert(alert),
              onViewDetails: () => _showAlertDetails(alert),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEmptyState(AppTheme theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.check_circle_outline,
            size: 80,
            color: theme.success.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'No hay alertas',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: theme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Todas las alertas están resueltas o filtradas',
            style: TextStyle(
              fontSize: 14,
              color: theme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  void _resolveAlert(Alert alert) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Alerta ${alert.id} marcada como resuelta'),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
    );
  }

  void _showAlertDetails(Alert alert) {
    AlertDetailModal.show(context, alert);
  }
}
