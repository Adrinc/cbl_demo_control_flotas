import 'package:flutter/material.dart';
import 'package:pluto_grid/pluto_grid.dart';
import 'package:provider/provider.dart';
import 'package:nethive_neo/models/models.dart';
import 'package:nethive_neo/providers/fleet_provider.dart';
import 'package:nethive_neo/theme/theme.dart';

const double _mobileBreakpoint = 768.0;

/// Página de gestión de vehículos con PlutoGrid
/// Muestra todos los vehículos de la flota en formato tabla
class VehiclesPage extends StatefulWidget {
  const VehiclesPage({super.key});

  @override
  State<VehiclesPage> createState() => _VehiclesPageState();
}

class _VehiclesPageState extends State<VehiclesPage> {
  late PlutoGridStateManager stateManager;
  List<PlutoColumn> columns = [];
  List<PlutoRow> rows = [];

  @override
  void initState() {
    super.initState();
    _initializeGrid();
  }

  void _initializeGrid() {
    // Definir columnas
    columns = [
      PlutoColumn(
        title: 'Vehículo',
        field: 'image',
        type: PlutoColumnType.text(),
        width: 140,
        enableSorting: false,
        enableColumnDrag: false,
        enableContextMenu: false,
        renderer: (rendererContext) {
          final vehicleType = rendererContext.row.cells['type']?.value ?? '';
          final vehicleId = rendererContext.row.cells['id']?.value ?? '';
          String imagePath = '/images/autos/';

          switch (vehicleType.toLowerCase()) {
            case 'camión':
            case 'truck':
              imagePath += 'trk.png';
              break;
            case 'furgoneta':
            case 'van':
              imagePath += 'van.png';
              break;
            case 'auto':
            case 'car':
            default:
              imagePath += 'car.png';
              break;
          }

          return Container(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Image.asset(
                      imagePath,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(Icons.local_shipping, size: 32);
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    vehicleId,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      PlutoColumn(
        title: 'Tipo',
        field: 'type',
        type: PlutoColumnType.text(),
        width: 130,
        renderer: (rendererContext) {
          final vehicleType = rendererContext.cell.value as String;
          final theme = AppTheme.of(context);

          IconData icon;
          Color iconColor;

          switch (vehicleType.toLowerCase()) {
            case 'camión':
            case 'truck':
              icon = Icons.local_shipping;
              iconColor = Colors.orange;
              break;
            case 'furgoneta':
            case 'van':
              icon = Icons.airport_shuttle;
              iconColor = Colors.purple;
              break;
            default:
              icon = Icons.directions_car;
              iconColor = Colors.blue;
          }

          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(icon, color: iconColor, size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    vehicleType,
                    style: TextStyle(
                      fontSize: 13,
                      color: theme.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      PlutoColumn(
        title: 'Estado',
        field: 'status',
        type: PlutoColumnType.text(),
        width: 160,
        renderer: (rendererContext) {
          final status = rendererContext.cell.value as String;
          final theme = AppTheme.of(context);

          Color statusColor;
          IconData statusIcon;
          Color bgColor;

          switch (status.toLowerCase()) {
            case 'activo':
            case 'active':
              statusColor = theme.success;
              statusIcon = Icons.check_circle;
              bgColor = theme.success.withOpacity(0.15);
              break;
            case 'mantenimiento':
            case 'maintenance':
              statusColor = Colors.amber.shade700;
              statusIcon = Icons.build_circle;
              bgColor = Colors.amber.withOpacity(0.15);
              break;
            case 'detenido':
            case 'stopped':
              statusColor = theme.textSecondary;
              statusIcon = Icons.pause_circle;
              bgColor = theme.textSecondary.withOpacity(0.15);
              break;
            case 'alerta':
            case 'alert':
              statusColor = theme.error;
              statusIcon = Icons.warning;
              bgColor = theme.error.withOpacity(0.15);
              break;
            default:
              statusColor = theme.textSecondary;
              statusIcon = Icons.help;
              bgColor = theme.textSecondary.withOpacity(0.15);
          }

          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(8),
                border:
                    Border.all(color: statusColor.withOpacity(0.3), width: 1),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(statusIcon, color: statusColor, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    status,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      PlutoColumn(
        title: 'Conductor',
        field: 'driver',
        type: PlutoColumnType.text(),
        width: 200,
        renderer: (rendererContext) {
          final driver = rendererContext.cell.value as String;
          final theme = AppTheme.of(context);

          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: theme.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.person,
                    size: 16,
                    color: theme.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    driver,
                    style: TextStyle(
                      fontSize: 13,
                      color: theme.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      PlutoColumn(
        title: 'Velocidad',
        field: 'speed',
        type: PlutoColumnType.number(format: '#,### km/h'),
        width: 130,
        textAlign: PlutoColumnTextAlign.center,
        renderer: (rendererContext) {
          final speed = rendererContext.cell.value as num;
          final theme = AppTheme.of(context);

          Color speedColor;
          if (speed > 60) {
            speedColor = theme.error;
          } else if (speed > 40) {
            speedColor = Colors.amber.shade700;
          } else {
            speedColor = theme.success;
          }

          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            alignment: Alignment.center,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: speedColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: speedColor.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.speed, size: 14, color: speedColor),
                  const SizedBox(width: 6),
                  Text(
                    '${speed.toStringAsFixed(0)} km/h',
                    style: TextStyle(
                      color: speedColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      PlutoColumn(
        title: 'Combustible',
        field: 'fuel',
        type: PlutoColumnType.number(format: '#,###%'),
        width: 160,
        textAlign: PlutoColumnTextAlign.center,
        renderer: (rendererContext) {
          final fuel = rendererContext.cell.value as num;
          final theme = AppTheme.of(context);

          Color fuelColor;
          IconData fuelIcon;
          if (fuel >= 50) {
            fuelColor = theme.success;
            fuelIcon = Icons.battery_full;
          } else if (fuel >= 20) {
            fuelColor = Colors.amber.shade700;
            fuelIcon = Icons.battery_3_bar;
          } else {
            fuelColor = theme.error;
            fuelIcon = Icons.battery_alert;
          }

          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            alignment: Alignment.center,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(fuelIcon, size: 16, color: fuelColor),
                    const SizedBox(width: 6),
                    Text(
                      '${fuel.toStringAsFixed(1)}%',
                      style: TextStyle(
                        color: fuelColor,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                SizedBox(
                  width: 100,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: fuel / 100,
                      backgroundColor: fuelColor.withOpacity(0.2),
                      valueColor: AlwaysStoppedAnimation(fuelColor),
                      minHeight: 8,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      PlutoColumn(
        title: 'Ubicación',
        field: 'location',
        type: PlutoColumnType.text(),
        width: 220,
        renderer: (rendererContext) {
          final location = rendererContext.cell.value as String;
          final theme = AppTheme.of(context);

          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                Icon(Icons.location_on,
                    size: 16, color: theme.error.withOpacity(0.7)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    location,
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.textSecondary,
                      fontFamily: 'monospace',
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          );
        },
      ),
      PlutoColumn(
        title: 'Última Act.',
        field: 'lastUpdate',
        type: PlutoColumnType.text(),
        width: 130,
        renderer: (rendererContext) {
          final lastUpdate = rendererContext.cell.value as String;
          final theme = AppTheme.of(context);

          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            alignment: Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.access_time, size: 14, color: theme.textSecondary),
                const SizedBox(width: 6),
                Text(
                  lastUpdate,
                  style: TextStyle(
                    fontSize: 12,
                    color: theme.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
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
        enableSorting: false,
        enableColumnDrag: false,
        enableContextMenu: false,
        renderer: (rendererContext) {
          final theme = AppTheme.of(context);
          final vehicleId = rendererContext.row.cells['id']?.value ?? '';

          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildActionButton(
                  icon: Icons.visibility,
                  color: theme.primary,
                  tooltip: 'Ver detalles',
                  onTap: () {
                    final fleetProvider = context.read<FleetProvider>();
                    final vehicle = fleetProvider.vehicles.firstWhere(
                      (v) => v.id == vehicleId,
                    );
                    _showVehicleDetailModal(context, vehicle);
                  },
                ),
                const SizedBox(width: 6),
                _buildActionButton(
                  icon: Icons.location_searching,
                  color: Colors.blue,
                  tooltip: 'Ubicar en mapa',
                  onTap: () {
                    // TODO: Navegar al mapa con el vehículo seleccionado
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Ubicar $vehicleId en mapa')),
                    );
                  },
                ),
                const SizedBox(width: 6),
                _buildActionButton(
                  icon: Icons.route,
                  color: Colors.purple,
                  tooltip: 'Ver ruta',
                  onTap: () {
                    // TODO: Ver ruta del vehículo
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Ver ruta de $vehicleId')),
                    );
                  },
                ),
                const SizedBox(width: 6),
                _buildActionButton(
                  icon: Icons.more_vert,
                  color: theme.textSecondary,
                  tooltip: 'Más opciones',
                  onTap: () {
                    // TODO: Mostrar más opciones
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Más opciones para $vehicleId')),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    ];
  }

  List<PlutoRow> _buildRows(List<Vehicle> vehicles) {
    return vehicles.map((vehicle) {
      // Determinar tipo de vehículo basado en el ID
      String vehicleType = 'Auto';
      if (vehicle.id.startsWith('TRK')) {
        vehicleType = 'Camión';
      } else if (vehicle.id.startsWith('VAN')) {
        vehicleType = 'Furgoneta';
      } else if (vehicle.id.startsWith('BUS')) {
        vehicleType = 'Autobús';
      }

      // Convertir estado a español
      String statusText = '';
      switch (vehicle.status) {
        case VehicleStatus.active:
          statusText = 'Activo';
          break;
        case VehicleStatus.maintenance:
          statusText = 'Mantenimiento';
          break;
        case VehicleStatus.stopped:
          statusText = 'Detenido';
          break;
        case VehicleStatus.alert:
          statusText = 'Alerta';
          break;
      }

      return PlutoRow(
        cells: {
          'image': PlutoCell(value: vehicleType),
          'id': PlutoCell(value: vehicle.id),
          'type': PlutoCell(value: vehicleType),
          'status': PlutoCell(value: statusText),
          'driver': PlutoCell(value: vehicle.driver ?? 'Sin asignar'),
          'speed': PlutoCell(value: vehicle.speed ?? 0),
          'fuel': PlutoCell(value: vehicle.fuel ?? 0),
          'location': PlutoCell(
            value:
                '${vehicle.position.latitude.toStringAsFixed(4)}, ${vehicle.position.longitude.toStringAsFixed(4)}',
          ),
          'lastUpdate': PlutoCell(value: 'Hace ${_getRandomMinutes()} min'),
          'actions':
              PlutoCell(value: ''), // Placeholder para columna de acciones
        },
      );
    }).toList();
  }

  String _getRandomMinutes() {
    final random = [2, 5, 8, 12, 15, 20];
    return random[(DateTime.now().millisecond % random.length)].toString();
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final fleetProvider = context.watch<FleetProvider>();
    final vehicles = fleetProvider.vehicles;

    // Reconstruir filas cuando cambian los vehículos
    rows = _buildRows(vehicles);

    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < _mobileBreakpoint;

    return Scaffold(
      backgroundColor: theme.background,
      body: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: theme.cardBackground,
              border: Border(
                bottom: BorderSide(color: theme.divider, width: 1),
              ),
            ),
            child: Row(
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
                _buildQuickStat(
                  theme,
                  Icons.check_circle,
                  vehicles
                      .where((v) => v.status == VehicleStatus.active)
                      .length
                      .toString(),
                  'Activos',
                  theme.success,
                ),
                const SizedBox(width: 16),
                _buildQuickStat(
                  theme,
                  Icons.build_circle,
                  vehicles
                      .where((v) => v.status == VehicleStatus.maintenance)
                      .length
                      .toString(),
                  'Mantenimiento',
                  Colors.amber,
                ),
                const SizedBox(width: 16),
                _buildQuickStat(
                  theme,
                  Icons.warning,
                  vehicles
                      .where((v) => v.status == VehicleStatus.alert)
                      .length
                      .toString(),
                  'Alertas',
                  theme.error,
                ),
              ],
            ),
          ),
          // Grid o Tarjetas según dispositivo
          Expanded(
            child: isMobile
                ? _buildMobileCardView(vehicles, theme)
                : Container(
                    padding: const EdgeInsets.all(16),
                    child: PlutoGrid(
                      columns: columns,
                      rows: rows,
                      onLoaded: (PlutoGridOnLoadedEvent event) {
                        stateManager = event.stateManager;
                        stateManager.setShowColumnFilter(true);
                      },
                      onChanged: (PlutoGridOnChangedEvent event) {
                        // Aquí podrías manejar cambios si fuera necesario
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
                          defaultColumnTitlePadding:
                              const EdgeInsets.symmetric(horizontal: 16),
                          defaultCellPadding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 8),
                          enableRowColorAnimation: true,
                        ),
                        columnFilter: PlutoGridColumnFilterConfig(
                          filters: const [
                            ...FilterHelper.defaultFilters,
                          ],
                          resolveDefaultColumnFilter: (column, resolver) {
                            return resolver<PlutoFilterTypeContains>()
                                as PlutoFilterType;
                          },
                        ),
                        enableMoveDownAfterSelecting: false,
                        enterKeyAction: PlutoGridEnterKeyAction.none,
                      ),
                      createHeader: (stateManager) {
                        return Container(
                          padding: const EdgeInsets.all(16),
                          color: theme.cardBackground,
                          child: Row(
                            children: [
                              Icon(Icons.filter_list,
                                  color: theme.textSecondary, size: 20),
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
                                    stateManager.setShowColumnFilter(
                                        !stateManager.showColumnFilter);
                                  },
                                  borderRadius: BorderRadius.circular(8),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 8),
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
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileCardView(List<Vehicle> vehicles, AppTheme theme) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: vehicles.length,
      itemBuilder: (context, index) {
        final vehicle = vehicles[index];
        return _buildVehicleCard(vehicle, theme);
      },
    );
  }

  Widget _buildVehicleCard(Vehicle vehicle, AppTheme theme) {
    // Determinar tipo de vehículo
    String vehicleType = 'Auto';
    if (vehicle.id.startsWith('TRK')) {
      vehicleType = 'Camión';
    } else if (vehicle.id.startsWith('VAN')) {
      vehicleType = 'Furgoneta';
    }

    String imagePath = '/images/autos/';
    switch (vehicleType.toLowerCase()) {
      case 'camión':
        imagePath += 'trk.png';
        break;
      case 'furgoneta':
        imagePath += 'van.png';
        break;
      default:
        imagePath += 'car.png';
        break;
    }

    // Colores según estado
    Color statusColor;
    IconData statusIcon;
    String statusText;
    switch (vehicle.status) {
      case VehicleStatus.active:
        statusColor = theme.success;
        statusIcon = Icons.check_circle;
        statusText = 'Activo';
        break;
      case VehicleStatus.maintenance:
        statusColor = Colors.amber.shade700;
        statusIcon = Icons.build_circle;
        statusText = 'Mantenimiento';
        break;
      case VehicleStatus.stopped:
        statusColor = theme.textSecondary;
        statusIcon = Icons.pause_circle;
        statusText = 'Detenido';
        break;
      case VehicleStatus.alert:
        statusColor = theme.error;
        statusIcon = Icons.warning;
        statusText = 'Alerta';
        break;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: theme.cardBackground,
      child: InkWell(
        onTap: () => _showVehicleDetailModal(context, vehicle),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Imagen del vehículo
                  Container(
                    width: 80,
                    height: 80,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(
                        imagePath,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(Icons.local_shipping, size: 40);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          vehicle.id,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: theme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          vehicleType,
                          style: TextStyle(
                            fontSize: 14,
                            color: theme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                            border:
                                Border.all(color: statusColor.withOpacity(0.3)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(statusIcon, color: statusColor, size: 14),
                              const SizedBox(width: 6),
                              Text(
                                statusText,
                                style: TextStyle(
                                  color: statusColor,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Divider(color: theme.divider, height: 1),
              const SizedBox(height: 16),
              // Información adicional
              Row(
                children: [
                  Expanded(
                    child: _buildInfoItem(
                      theme,
                      Icons.person,
                      'Conductor',
                      vehicle.driver ?? 'Sin asignar',
                    ),
                  ),
                  Expanded(
                    child: _buildInfoItem(
                      theme,
                      Icons.speed,
                      'Velocidad',
                      '${vehicle.speed?.toStringAsFixed(0) ?? '0'} km/h',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildInfoItem(
                      theme,
                      Icons.local_gas_station,
                      'Combustible',
                      '${vehicle.fuel?.toStringAsFixed(0) ?? '0'}%',
                    ),
                  ),
                  Expanded(
                    child: _buildInfoItem(
                      theme,
                      Icons.location_on,
                      'Ubicación',
                      '${vehicle.position.latitude.toStringAsFixed(2)}, ${vehicle.position.longitude.toStringAsFixed(2)}',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoItem(
      AppTheme theme, IconData icon, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: theme.textSecondary),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: theme.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            color: theme.textPrimary,
            fontWeight: FontWeight.w600,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  void _showVehicleDetailModal(BuildContext context, Vehicle vehicle) {
    final theme = AppTheme.of(context);

    // Determinar tipo de vehículo
    String vehicleType = 'Auto';
    if (vehicle.id.startsWith('TRK')) {
      vehicleType = 'Camión';
    } else if (vehicle.id.startsWith('VAN')) {
      vehicleType = 'Furgoneta';
    }

    String imagePath = '/images/autos/';
    switch (vehicleType.toLowerCase()) {
      case 'camión':
        imagePath += 'trk.png';
        break;
      case 'furgoneta':
        imagePath += 'van.png';
        break;
      default:
        imagePath += 'car.png';
        break;
    }

    // Colores según estado
    Color statusColor;
    IconData statusIcon;
    String statusText;
    switch (vehicle.status) {
      case VehicleStatus.active:
        statusColor = theme.success;
        statusIcon = Icons.check_circle;
        statusText = 'Activo';
        break;
      case VehicleStatus.maintenance:
        statusColor = Colors.amber.shade700;
        statusIcon = Icons.build_circle;
        statusText = 'Mantenimiento';
        break;
      case VehicleStatus.stopped:
        statusColor = theme.textSecondary;
        statusIcon = Icons.pause_circle;
        statusText = 'Detenido';
        break;
      case VehicleStatus.alert:
        statusColor = theme.error;
        statusIcon = Icons.warning;
        statusText = 'Alerta';
        break;
    }

    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(20),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 650),
            decoration: BoxDecoration(
              color: theme.cardBackground,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 30,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header con imagen de fondo y gradiente
                Container(
                  height: 320,
                  decoration: BoxDecoration(
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(24)),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        statusColor.withOpacity(0.2),
                        theme.cardBackground,
                      ],
                    ),
                  ),
                  child: Stack(
                    children: [
                      // Imagen del vehículo
                      Positioned.fill(
                        child: Padding(
                          padding: const EdgeInsets.all(40),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: statusColor.withOpacity(0.3),
                                    blurRadius: 20,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: Image.asset(
                                imagePath,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Center(
                                    child:
                                        Icon(Icons.local_shipping, size: 100),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Botón cerrar
                      Positioned(
                        top: 12,
                        right: 12,
                        child: Material(
                          color: theme.cardBackground.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(12),
                          child: InkWell(
                            onTap: () => Navigator.of(context).pop(),
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              child: Icon(Icons.close,
                                  color: theme.textPrimary, size: 22),
                            ),
                          ),
                        ),
                      ),
                      // Badge de estado
                      Positioned(
                        bottom: 20,
                        right: 20,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 12),
                          decoration: BoxDecoration(
                            color: statusColor,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: statusColor.withOpacity(0.5),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(statusIcon, color: Colors.white, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                statusText,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Contenido
                Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ID y Tipo
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: theme.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(Icons.local_shipping,
                                color: theme.primary, size: 28),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  vehicle.id,
                                  style: TextStyle(
                                    fontSize: 26,
                                    fontWeight: FontWeight.bold,
                                    color: theme.textPrimary,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Icon(Icons.category,
                                        size: 16, color: theme.textSecondary),
                                    const SizedBox(width: 6),
                                    Text(
                                      vehicleType,
                                      style: TextStyle(
                                        fontSize: 15,
                                        color: theme.textSecondary,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),
                      // Grid de información
                      GridView.count(
                        crossAxisCount: 2,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                        childAspectRatio: 2.2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                          _buildModernInfoCard(
                            theme,
                            Icons.person_outline,
                            'Conductor',
                            vehicle.driver ?? 'Sin asignar',
                            Colors.purple,
                          ),
                          _buildModernInfoCard(
                            theme,
                            Icons.speed_outlined,
                            'Velocidad',
                            '${vehicle.speed?.toStringAsFixed(0) ?? '0'} km/h',
                            vehicle.speed != null && vehicle.speed! > 60
                                ? theme.error
                                : theme.success,
                          ),
                          _buildModernInfoCard(
                            theme,
                            Icons.local_gas_station_outlined,
                            'Combustible',
                            '${vehicle.fuel?.toStringAsFixed(1) ?? '0'}%',
                            vehicle.fuel != null && vehicle.fuel! < 20
                                ? theme.error
                                : theme.success,
                          ),
                          _buildModernInfoCard(
                            theme,
                            Icons.access_time_outlined,
                            'Última Act.',
                            'Hace ${_getRandomMinutes()} min',
                            Colors.orange,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      // Ubicación (ancho completo)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              theme.error.withOpacity(0.08),
                              theme.error.withOpacity(0.03),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: theme.error.withOpacity(0.2), width: 1.5),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: theme.error.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(Icons.location_on,
                                  color: theme.error, size: 22),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Ubicación GPS',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: theme.textSecondary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${vehicle.position.latitude.toStringAsFixed(6)}, ${vehicle.position.longitude.toStringAsFixed(6)}',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: theme.textPrimary,
                                      fontWeight: FontWeight.w600,
                                      fontFamily: 'monospace',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),
                      // Botones de acción
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.of(context).pop();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                      content:
                                          Text('Ubicar ${vehicle.id} en mapa')),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: theme.primary,
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 18),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                elevation: 0,
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.map, size: 20),
                                  SizedBox(width: 10),
                                  Text(
                                    'Ver en Mapa',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                Navigator.of(context).pop();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                      content:
                                          Text('Ver ruta de ${vehicle.id}')),
                                );
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: theme.primary,
                                side:
                                    BorderSide(color: theme.primary, width: 2),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 18),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.route, size: 20),
                                  SizedBox(width: 10),
                                  Text(
                                    'Ver Ruta',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailCard(
    AppTheme theme,
    IconData icon,
    String label,
    String value,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  color: theme.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              color: theme.textPrimary,
              fontWeight: FontWeight.bold,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ],
      ),
    );
  }

  Widget _buildModernInfoCard(
    AppTheme theme,
    IconData icon,
    String label,
    String value,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withOpacity(0.08),
            color.withOpacity(0.03),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.2), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 16),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: theme.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              color: theme.textPrimary,
              fontWeight: FontWeight.bold,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStat(
    AppTheme theme,
    IconData icon,
    String value,
    String label,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: theme.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required Color color,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Icon(icon, size: 18, color: color),
        ),
      ),
    );
  }
}
