import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nethive_neo/providers/vehicle_simulation_provider.dart';
import 'package:nethive_neo/theme/theme.dart';

/// Controles flotantes de simulación
/// Permite Play/Pause y cambiar velocidad (1x, 2x, 4x)
class SimulationControls extends StatelessWidget {
  /// Si debe mostrarse de forma compacta (solo íconos)
  final bool compact;

  const SimulationControls({
    Key? key,
    this.compact = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final simulationProvider = context.watch<VehicleSimulationProvider>();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.secondaryBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.tertiaryBackground,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: theme.transparentBackground,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Botón Play/Pause
          _buildPlayPauseButton(
            context,
            theme,
            simulationProvider,
          ),

          if (!compact) ...[
            const SizedBox(width: 8),
            Container(
              width: 1,
              height: 24,
              color: theme.tertiaryBackground,
            ),
            const SizedBox(width: 8),
          ],

          // Controles de velocidad
          _buildSpeedControls(
            context,
            theme,
            simulationProvider,
          ),
        ],
      ),
    );
  }

  Widget _buildPlayPauseButton(
    BuildContext context,
    AppTheme theme,
    VehicleSimulationProvider provider,
  ) {
    final isPlaying = provider.isPlaying;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          if (isPlaying) {
            provider.pauseSimulation();
          } else {
            provider.startSimulation();
          }
        },
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: theme.primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                size: 24,
                color: theme.primaryColor,
              ),
              if (!compact) ...[
                const SizedBox(width: 6),
                Text(
                  isPlaying ? 'Pausar' : 'Iniciar',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: theme.primaryColor,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSpeedControls(
    BuildContext context,
    AppTheme theme,
    VehicleSimulationProvider provider,
  ) {
    final currentSpeed = provider.speed;
    final speeds = [1.0, 2.0, 4.0];

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: speeds.map((speed) {
        final isSelected = currentSpeed == speed;

        return Padding(
          padding: const EdgeInsets.only(right: 4),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => provider.setSpeed(speed),
              borderRadius: BorderRadius.circular(6),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? theme.primaryColor
                      : theme.tertiaryBackground,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${speed.toInt()}x',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? Colors.white : theme.secondaryText,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

/// Versión expandida con más información
class SimulationControlsExpanded extends StatelessWidget {
  const SimulationControlsExpanded({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final simulationProvider = context.watch<VehicleSimulationProvider>();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.secondaryBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.tertiaryBackground,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: theme.transparentBackground,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Título
          Row(
            children: [
              Icon(
                Icons.settings_rounded,
                size: 18,
                color: theme.secondaryText,
              ),
              const SizedBox(width: 8),
              Text(
                'Simulación de Rutas',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: theme.primaryText,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Controles principales
          SimulationControls(compact: false),

          const SizedBox(height: 12),

          // Estado actual
          _buildStatusInfo(theme, simulationProvider),
        ],
      ),
    );
  }

  Widget _buildStatusInfo(
    AppTheme theme,
    VehicleSimulationProvider provider,
  ) {
    final isPlaying = provider.isPlaying;
    final speed = provider.speed;

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: theme.tertiaryBackground,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          Icon(
            isPlaying ? Icons.play_circle_filled : Icons.pause_circle_filled,
            size: 16,
            color: isPlaying ? theme.success : theme.warning,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              isPlaying
                  ? 'Simulación activa a ${speed.toInt()}x'
                  : 'Simulación en pausa',
              style: TextStyle(
                fontSize: 12,
                color: theme.secondaryText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget compacto solo con botón play/pause
class SimulationPlayButton extends StatelessWidget {
  const SimulationPlayButton({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final simulationProvider = context.watch<VehicleSimulationProvider>();
    final isPlaying = simulationProvider.isPlaying;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          if (isPlaying) {
            simulationProvider.pauseSimulation();
          } else {
            simulationProvider.startSimulation();
          }
        },
        borderRadius: BorderRadius.circular(28),
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: theme.primaryColor,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: theme.primaryColor.withOpacity(0.3),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(
            isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
            size: 32,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
