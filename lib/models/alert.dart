/// Tipos de alertas en el sistema
enum AlertType {
  maintenance('Mantenimiento', 'build'),
  fuel('Combustible bajo', 'local_gas_station'),
  speed('Exceso de velocidad', 'speed'),
  temperature('Temperatura', 'thermostat'),
  battery('Batería', 'battery_alert'),
  tire('Neumáticos', 'tire_repair'),
  other('Otra', 'warning');

  final String label;
  final String iconName;
  const AlertType(this.label, this.iconName);

  String get displayName => label;
}

/// Niveles de severidad de alertas
enum AlertSeverity {
  low('Baja', 1),
  medium('Media', 2),
  high('Alta', 3),
  critical('Crítica', 4);

  final String label;
  final int level;
  const AlertSeverity(this.label, this.level);

  String get displayName => label;
}

/// Modelo de alerta del sistema
class Alert {
  final String id;
  final String vehicleId;
  final AlertType type;
  final String message;
  final DateTime timestamp;
  final AlertSeverity severity;
  final bool isResolved;
  final DateTime? resolvedAt;

  const Alert({
    required this.id,
    required this.vehicleId,
    required this.type,
    required this.message,
    required this.timestamp,
    required this.severity,
    this.isResolved = false,
    this.resolvedAt,
  });

  /// Crea una copia de la alerta con campos actualizados
  Alert copyWith({
    String? id,
    String? vehicleId,
    AlertType? type,
    String? message,
    DateTime? timestamp,
    AlertSeverity? severity,
    bool? isResolved,
    DateTime? resolvedAt,
  }) {
    return Alert(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      type: type ?? this.type,
      message: message ?? this.message,
      timestamp: timestamp ?? this.timestamp,
      severity: severity ?? this.severity,
      isResolved: isResolved ?? this.isResolved,
      resolvedAt: resolvedAt ?? this.resolvedAt,
    );
  }

  /// Marca la alerta como resuelta
  Alert resolve() {
    return copyWith(
      isResolved: true,
      resolvedAt: DateTime.now(),
    );
  }

  /// Obtiene el tiempo transcurrido desde la alerta
  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return 'Hace un momento';
    } else if (difference.inMinutes < 60) {
      return 'Hace ${difference.inMinutes} min';
    } else if (difference.inHours < 24) {
      return 'Hace ${difference.inHours} h';
    } else {
      return 'Hace ${difference.inDays} días';
    }
  }

  /// Verifica si la alerta es reciente (menos de 1 hora)
  bool get isRecent => DateTime.now().difference(timestamp).inHours < 1;

  /// Verifica si la alerta es crítica
  bool get isCritical =>
      severity == AlertSeverity.critical || severity == AlertSeverity.high;
}
