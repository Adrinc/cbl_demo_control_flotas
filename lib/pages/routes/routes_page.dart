import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:pluto_grid/pluto_grid.dart';
import 'package:provider/provider.dart';
import 'package:nethive_neo/data/routes_data.dart';
import 'package:nethive_neo/helpers/constants.dart';
import 'package:nethive_neo/models/models.dart';
import 'package:nethive_neo/providers/fleet_provider.dart';
import 'package:nethive_neo/theme/theme.dart';
import 'package:nethive_neo/pages/routes/widgets/widgets.dart';

/// Página de gestión de rutas de la flota
/// Vista responsive: PlutoGrid para desktop, cards para móvil
class RoutesPage extends StatefulWidget {
  const RoutesPage({super.key});

  @override
  State<RoutesPage> createState() => _RoutesPageState();
}

class _RoutesPageState extends State<RoutesPage> {
  late PlutoGridStateManager stateManager;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < mobileSize;
    final fleetProvider = context.watch<FleetProvider>();

    // Obtener todas las rutas
    final allRoutes = RoutesData.allRoutes;

    // Contar vehículos por ruta
    Map<String, int> routeVehicleCounts = {};
    for (var vehicle in fleetProvider.vehicles) {
      if (vehicle.currentRouteId != null) {
        routeVehicleCounts[vehicle.currentRouteId!] =
            (routeVehicleCounts[vehicle.currentRouteId!] ?? 0) + 1;
      }
    }

    return Scaffold(
      backgroundColor: theme.background,
      body: Column(
        children: [
          // Header con estadísticas
          RoutesPageHeader(
            totalRoutes: allRoutes.length,
            activeRoutes: routeVehicleCounts.length,
            totalVehiclesOnRoute:
                routeVehicleCounts.values.fold(0, (sum, count) => sum + count),
          ),

          // Contenido principal
          Expanded(
            child: isMobile
                ? _buildMobileView(allRoutes, routeVehicleCounts, theme)
                : Container(
                    padding: const EdgeInsets.all(16),
                    child:
                        _buildDesktopView(allRoutes, routeVehicleCounts, theme),
                  ),
          ),
        ],
      ),
    );
  }

  /// Vista de escritorio con PlutoGrid
  Widget _buildDesktopView(
    List<FleetRoute> routes,
    Map<String, int> vehicleCounts,
    AppTheme theme,
  ) {
    final columns = _buildColumns(theme);
    final rows = _buildRows(routes, vehicleCounts);

    return PlutoGrid(
      columns: columns,
      rows: rows,
      onLoaded: (PlutoGridOnLoadedEvent event) {
        stateManager = event.stateManager;
        stateManager.setShowColumnFilter(true);
      },
      configuration: PlutoGridConfiguration(
        columnSize: const PlutoGridColumnSizeConfig(
          autoSizeMode: PlutoAutoSizeMode.scale,
          resizeMode: PlutoResizeMode.normal,
        ),
        style: PlutoGridStyleConfig(
          gridBackgroundColor: theme.background,
          activatedColor: theme.primary.withOpacity(0.1),
          checkedColor: theme.primary.withOpacity(0.3),
          cellColorInEditState: theme.cardBackground,
          cellColorInReadOnlyState: theme.cardBackground,
          columnTextStyle: TextStyle(
            color: theme.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
          cellTextStyle: TextStyle(
            color: theme.textPrimary,
            fontSize: 13,
          ),
          gridBorderColor: theme.divider.withOpacity(0.3),
          borderColor: theme.divider.withOpacity(0.2),
          activatedBorderColor: theme.primary.withOpacity(0.5),
          rowColor: theme.cardBackground,
          oddRowColor: theme.surfaceContainer.withOpacity(0.3),
          evenRowColor: theme.cardBackground,
          gridBorderRadius: BorderRadius.circular(12),
          columnHeight: 56,
          rowHeight: 80,
          defaultColumnTitlePadding: const EdgeInsets.symmetric(horizontal: 16),
          defaultCellPadding:
              const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          enableRowColorAnimation: true,
        ),
        columnFilter: PlutoGridColumnFilterConfig(
          filters: const [
            ...FilterHelper.defaultFilters,
          ],
          resolveDefaultColumnFilter: (column, resolver) {
            return resolver<PlutoFilterTypeContains>() as PlutoFilterType;
          },
        ),
        enableMoveDownAfterSelecting: false,
        enterKeyAction: PlutoGridEnterKeyAction.none,
        scrollbar: PlutoGridScrollbarConfig(
          scrollbarThickness: 8,
          scrollbarThicknessWhileDragging: 10,
          hoverWidth: 8,
          dragDevices: {PointerDeviceKind.touch, PointerDeviceKind.mouse},
        ),
      ),
      createHeader: (stateManager) {
        return Container(
          padding: const EdgeInsets.all(16),
          color: theme.cardBackground,
          child: Row(
            children: [
              Icon(Icons.filter_list, color: theme.textSecondary, size: 20),
              const SizedBox(width: 8),
              Text(
                'Filtros activos en columnas',
                style: TextStyle(
                  color: theme.textSecondary,
                  fontSize: 13,
                ),
              ),
              const Spacer(),
              Material(
                color: theme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                child: InkWell(
                  onTap: () {
                    stateManager
                        .setShowColumnFilter(!stateManager.showColumnFilter);
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Row(
                      children: [
                        Icon(
                          stateManager.showColumnFilter
                              ? Icons.filter_alt_off
                              : Icons.filter_alt,
                          size: 16,
                          color: theme.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          stateManager.showColumnFilter
                              ? 'Ocultar Filtros'
                              : 'Mostrar Filtros',
                          style: TextStyle(
                            color: theme.primary,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
      createFooter: (stateManager) {
        return PlutoPagination(
          stateManager,
          pageSizeToMove: 8,
        );
      },
    );
  }

  /// Vista móvil con tarjetas
  Widget _buildMobileView(
    List<FleetRoute> routes,
    Map<String, int> vehicleCounts,
    AppTheme theme,
  ) {
    return RoutesMobileCardView(
      routes: routes,
      routeVehicleCounts: vehicleCounts,
    );
  }

  /// Construye las columnas del PlutoGrid
  List<PlutoColumn> _buildColumns(AppTheme theme) {
    return [
      PlutoColumn(
        title: 'ID',
        field: 'id',
        type: PlutoColumnType.text(),
        width: 140,
        enableColumnDrag: false,
        enableSorting: true,
        renderer: (rendererContext) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            alignment: Alignment.center,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    theme.routeColor,
                    theme.routeColor.withOpacity(0.8),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: theme.routeColor.withOpacity(0.3),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                rendererContext.cell.value,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          );
        },
      ),
      PlutoColumn(
        title: 'Nombre de Ruta',
        field: 'name',
        type: PlutoColumnType.text(),
        enableColumnDrag: false,
        enableSorting: true,
        renderer: (rendererContext) {
          return Container(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  rendererContext.cell.value,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: theme.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: theme.background,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.location_on, size: 12, color: theme.primary),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          '${rendererContext.row.cells['origin']!.value} → ${rendererContext.row.cells['destination']!.value}',
                          style: TextStyle(
                            fontSize: 11,
                            color: theme.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
      PlutoColumn(
        title: 'Origen',
        field: 'origin',
        type: PlutoColumnType.text(),
        hide: true,
      ),
      PlutoColumn(
        title: 'Destino',
        field: 'destination',
        type: PlutoColumnType.text(),
        hide: true,
      ),
      PlutoColumn(
        title: 'Distancia',
        field: 'distance',
        type: PlutoColumnType.text(),
        width: 140,
        enableColumnDrag: false,
        enableSorting: true,
        textAlign: PlutoColumnTextAlign.center,
        renderer: (rendererContext) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            alignment: Alignment.center,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: theme.routeColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: theme.routeColor.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.straighten, size: 16, color: theme.routeColor),
                  const SizedBox(width: 6),
                  Text(
                    rendererContext.cell.value,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: theme.routeColor,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      PlutoColumn(
        title: 'Tiempo Est.',
        field: 'time',
        type: PlutoColumnType.text(),
        width: 140,
        enableColumnDrag: false,
        enableSorting: true,
        textAlign: PlutoColumnTextAlign.center,
        renderer: (rendererContext) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            alignment: Alignment.center,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: theme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: theme.primary.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.access_time, size: 16, color: theme.primary),
                  const SizedBox(width: 6),
                  Text(
                    rendererContext.cell.value,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: theme.primary,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      PlutoColumn(
        title: 'Vehículos',
        field: 'vehicles',
        type: PlutoColumnType.number(),
        width: 140,
        enableColumnDrag: false,
        enableSorting: true,
        textAlign: PlutoColumnTextAlign.center,
        renderer: (rendererContext) {
          final count = rendererContext.cell.value as int;
          final isActive = count > 0;
          final color = isActive ? theme.vehicleActive : theme.vehicleStopped;

          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            alignment: Alignment.center,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                gradient: isActive
                    ? LinearGradient(
                        colors: [
                          theme.vehicleActive,
                          theme.vehicleActive.withOpacity(0.8),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                color: isActive ? null : theme.vehicleStopped.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: color.withOpacity(0.3),
                  width: 1,
                ),
                boxShadow: isActive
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
                    size: 16,
                    color: isActive ? Colors.white : theme.vehicleStopped,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    count.toString(),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isActive ? Colors.white : theme.vehicleStopped,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      PlutoColumn(
        title: 'Acciones',
        field: 'actions',
        type: PlutoColumnType.text(),
        width: 200,
        frozen: PlutoColumnFrozen.end,
        enableColumnDrag: false,
        enableSorting: false,
        enableContextMenu: false,
        renderer: (rendererContext) {
          final routeId = rendererContext.row.cells['id']!.value;
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: _buildActionButtons(routeId, theme),
          );
        },
      ),
    ];
  }

  /// Construye las filas del PlutoGrid
  List<PlutoRow> _buildRows(
    List<FleetRoute> routes,
    Map<String, int> vehicleCounts,
  ) {
    return routes.map((route) {
      return PlutoRow(
        cells: {
          'id': PlutoCell(value: route.id),
          'name': PlutoCell(value: route.name),
          'origin': PlutoCell(value: route.origin),
          'destination': PlutoCell(value: route.destination),
          'distance': PlutoCell(value: route.distanceFormatted),
          'time': PlutoCell(value: route.timeFormatted),
          'vehicles': PlutoCell(value: vehicleCounts[route.id] ?? 0),
          'actions': PlutoCell(value: route.id),
        },
      );
    }).toList();
  }

  /// Construye los botones de acción
  Widget _buildActionButtons(String routeId, AppTheme theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        RouteActionButton(
          icon: Icons.visibility,
          color: theme.primary,
          tooltip: 'Ver detalles',
          onTap: () => _showRouteDetails(routeId),
        ),
        const SizedBox(width: 6),
        RouteActionButton(
          icon: Icons.map,
          color: Colors.blue,
          tooltip: 'Ver en mapa',
          onTap: () => _showRouteOnMap(routeId),
        ),
        const SizedBox(width: 6),
        RouteActionButton(
          icon: Icons.info_outline,
          color: Colors.orange,
          tooltip: 'Información',
          onTap: () => _showRouteInfo(routeId),
        ),
      ],
    );
  }

  void _showRouteDetails(String routeId) {
    final route = RoutesData.getRouteById(routeId);
    if (route != null) {
      RouteDetailModal.show(context, route);
    }
  }

  void _showRouteOnMap(String routeId) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text('Ver ruta $routeId en mapa (función en desarrollo)')),
    );
  }

  void _showRouteInfo(String routeId) {
    final route = RoutesData.getRouteById(routeId);
    if (route == null) return;

    showDialog(
      context: context,
      builder: (context) {
        final theme = AppTheme.of(context);
        return AlertDialog(
          backgroundColor: theme.cardBackground,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.info, color: theme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Información de Ruta',
                  style: TextStyle(color: theme.textPrimary),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInfoRow('ID:', route.id, theme),
              _buildInfoRow('Nombre:', route.name, theme),
              _buildInfoRow('Origen:', route.origin, theme),
              _buildInfoRow('Destino:', route.destination, theme),
              _buildInfoRow('Distancia:', route.distanceFormatted, theme),
              _buildInfoRow('Tiempo:', route.timeFormatted, theme),
              _buildInfoRow(
                  'Waypoints:', '${route.waypointCount} puntos', theme),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Cerrar', style: TextStyle(color: theme.primary)),
            ),
          ],
        );
      },
    );
  }

  Widget _buildInfoRow(String label, String value, AppTheme theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: theme.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14,
                color: theme.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
