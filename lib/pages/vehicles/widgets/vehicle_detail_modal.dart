import 'package:flutter/material.dart';
import 'package:nethive_neo/models/models.dart';
import 'package:nethive_neo/theme/theme.dart';

const double _mobileBreakpoint = 600.0;

/// Modal de detalles del vehículo
class VehicleDetailModal {
  static void show(BuildContext context, Vehicle vehicle) {
    final theme = AppTheme.of(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < _mobileBreakpoint;

    // Determinar tipo de vehículo
    String vehicleType = 'Auto';
    if (vehicle.id.startsWith('TRK')) {
      vehicleType = 'Camión';
    } else if (vehicle.id.startsWith('VAN')) {
      vehicleType = 'Furgoneta';
    }

    String imagePath = './images/autos/';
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

    // Tiempo aleatorio
    final random = [2, 5, 8, 12, 15, 20];
    final randomMinutes =
        random[(DateTime.now().millisecond % random.length)].toString();

    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.all(isMobile ? 10 : 20),
          child: Container(
            constraints:
                BoxConstraints(maxWidth: isMobile ? double.infinity : 650),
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
                _ModalHeader(
                  imagePath: imagePath,
                  statusColor: statusColor,
                  statusIcon: statusIcon,
                  statusText: statusText,
                  theme: theme,
                  isMobile: isMobile,
                ),
                // Contenido con scroll
                Flexible(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: EdgeInsets.all(isMobile ? 16 : 28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ID y Tipo
                          _VehicleHeader(
                            theme: theme,
                            vehicleId: vehicle.id,
                            vehicleType: vehicleType,
                            isMobile: isMobile,
                          ),
                          SizedBox(height: isMobile ? 20 : 28),
                          // Grid de información
                          _InfoGrid(
                            theme: theme,
                            vehicle: vehicle,
                            randomMinutes: randomMinutes,
                            isMobile: isMobile,
                          ),
                          SizedBox(height: isMobile ? 12 : 14),
                          // Ubicación
                          _LocationCard(
                            theme: theme,
                            vehicle: vehicle,
                            isMobile: isMobile,
                          ),
                          SizedBox(height: isMobile ? 20 : 28),
                          // Botones de acción
                          _ActionButtons(
                            theme: theme,
                            vehicle: vehicle,
                            isMobile: isMobile,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Header del modal con imagen
class _ModalHeader extends StatelessWidget {
  final String imagePath;
  final Color statusColor;
  final IconData statusIcon;
  final String statusText;
  final AppTheme theme;
  final bool isMobile;

  const _ModalHeader({
    required this.imagePath,
    required this.statusColor,
    required this.statusIcon,
    required this.statusText,
    required this.theme,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: isMobile ? 220 : 320,
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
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
              padding: EdgeInsets.all(isMobile ? 24 : 40),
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
                        child: Icon(Icons.local_shipping, size: 100),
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
                  child: Icon(Icons.close, color: theme.textPrimary, size: 22),
                ),
              ),
            ),
          ),
          // Badge de estado
          Positioned(
            bottom: isMobile ? 12 : 20,
            right: isMobile ? 12 : 20,
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 14 : 20,
                vertical: isMobile ? 8 : 12,
              ),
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
                  Icon(statusIcon,
                      color: Colors.white, size: isMobile ? 16 : 20),
                  SizedBox(width: isMobile ? 6 : 8),
                  Text(
                    statusText,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: isMobile ? 13 : 15,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Header con ID y tipo del vehículo
class _VehicleHeader extends StatelessWidget {
  final AppTheme theme;
  final String vehicleId;
  final String vehicleType;
  final bool isMobile;

  const _VehicleHeader({
    required this.theme,
    required this.vehicleId,
    required this.vehicleType,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(isMobile ? 10 : 14),
          decoration: BoxDecoration(
            color: theme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(isMobile ? 10 : 14),
          ),
          child: Icon(
            Icons.local_shipping,
            color: theme.primary,
            size: isMobile ? 22 : 28,
          ),
        ),
        SizedBox(width: isMobile ? 12 : 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                vehicleId,
                style: TextStyle(
                  fontSize: isMobile ? 20 : 26,
                  fontWeight: FontWeight.bold,
                  color: theme.textPrimary,
                  letterSpacing: 0.5,
                ),
              ),
              SizedBox(height: isMobile ? 2 : 4),
              Row(
                children: [
                  Icon(
                    Icons.category,
                    size: isMobile ? 14 : 16,
                    color: theme.textSecondary,
                  ),
                  SizedBox(width: isMobile ? 4 : 6),
                  Text(
                    vehicleType,
                    style: TextStyle(
                      fontSize: isMobile ? 13 : 15,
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
    );
  }
}

/// Grid de información del vehículo
class _InfoGrid extends StatelessWidget {
  final AppTheme theme;
  final Vehicle vehicle;
  final String randomMinutes;
  final bool isMobile;

  const _InfoGrid({
    required this.theme,
    required this.vehicle,
    required this.randomMinutes,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: isMobile ? 8 : 14,
      mainAxisSpacing: isMobile ? 8 : 14,
      childAspectRatio: isMobile ? 1.8 : 2.2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _ModernInfoCard(
          theme: theme,
          icon: Icons.person_outline,
          label: 'Conductor',
          value: vehicle.driver ?? 'Sin asignar',
          color: Colors.purple,
          isMobile: isMobile,
        ),
        _ModernInfoCard(
          theme: theme,
          icon: Icons.speed_outlined,
          label: 'Velocidad',
          value: '${vehicle.speed?.toStringAsFixed(0) ?? '0'} km/h',
          color: vehicle.speed != null && vehicle.speed! > 60
              ? theme.error
              : theme.success,
          isMobile: isMobile,
        ),
        _ModernInfoCard(
          theme: theme,
          icon: Icons.local_gas_station_outlined,
          label: 'Combustible',
          value: '${vehicle.fuel?.toStringAsFixed(1) ?? '0'}%',
          color: vehicle.fuel != null && vehicle.fuel! < 20
              ? theme.error
              : theme.success,
          isMobile: isMobile,
        ),
        _ModernInfoCard(
          theme: theme,
          icon: Icons.access_time_outlined,
          label: 'Última Act.',
          value: 'Hace $randomMinutes min',
          color: Colors.orange,
          isMobile: isMobile,
        ),
      ],
    );
  }
}

/// Tarjeta moderna de información
class _ModernInfoCard extends StatelessWidget {
  final AppTheme theme;
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final bool isMobile;

  const _ModernInfoCard({
    required this.theme,
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 10 : 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withOpacity(0.08),
            color.withOpacity(0.03),
          ],
        ),
        borderRadius: BorderRadius.circular(isMobile ? 10 : 14),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: isMobile ? 1.2 : 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(isMobile ? 4 : 6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(isMobile ? 6 : 8),
                ),
                child: Icon(icon, color: color, size: isMobile ? 14 : 16),
              ),
              SizedBox(width: isMobile ? 6 : 8),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: isMobile ? 10 : 11,
                    color: theme.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          SizedBox(height: isMobile ? 6 : 10),
          Text(
            value,
            style: TextStyle(
              fontSize: isMobile ? 13 : 16,
              color: theme.textPrimary,
              fontWeight: FontWeight.bold,
              height: 1.2,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ],
      ),
    );
  }
}

/// Tarjeta de ubicación GPS
class _LocationCard extends StatelessWidget {
  final AppTheme theme;
  final Vehicle vehicle;
  final bool isMobile;

  const _LocationCard({
    required this.theme,
    required this.vehicle,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 12 : 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            theme.error.withOpacity(0.08),
            theme.error.withOpacity(0.03),
          ],
        ),
        borderRadius: BorderRadius.circular(isMobile ? 10 : 14),
        border: Border.all(
          color: theme.error.withOpacity(0.2),
          width: isMobile ? 1.2 : 1.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(isMobile ? 8 : 10),
            decoration: BoxDecoration(
              color: theme.error.withOpacity(0.15),
              borderRadius: BorderRadius.circular(isMobile ? 8 : 10),
            ),
            child: Icon(
              Icons.location_on,
              color: theme.error,
              size: isMobile ? 18 : 22,
            ),
          ),
          SizedBox(width: isMobile ? 10 : 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ubicación GPS',
                  style: TextStyle(
                    fontSize: isMobile ? 10 : 12,
                    color: theme.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: isMobile ? 3 : 4),
                Text(
                  '${vehicle.position.latitude.toStringAsFixed(6)}, ${vehicle.position.longitude.toStringAsFixed(6)}',
                  style: TextStyle(
                    fontSize: isMobile ? 11 : 13,
                    color: theme.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'monospace',
                    height: 1.3,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Botones de acción del modal
class _ActionButtons extends StatelessWidget {
  final AppTheme theme;
  final Vehicle vehicle;
  final bool isMobile;

  const _ActionButtons({
    required this.theme,
    required this.vehicle,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    return isMobile
        ? Column(
            children: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Ubicar ${vehicle.id} en mapa')),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.map, size: 18),
                      SizedBox(width: 8),
                      Text(
                        'Ver en Mapa',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Ver ruta de ${vehicle.id}')),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: theme.primary,
                    side: BorderSide(color: theme.primary, width: 2),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.route, size: 18),
                      SizedBox(width: 8),
                      Text(
                        'Ver Ruta',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          )
        : Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Ubicar ${vehicle.id} en mapa')),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 18),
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
                      SnackBar(content: Text('Ver ruta de ${vehicle.id}')),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: theme.primary,
                    side: BorderSide(color: theme.primary, width: 2),
                    padding: const EdgeInsets.symmetric(vertical: 18),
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
          );
  }
}
