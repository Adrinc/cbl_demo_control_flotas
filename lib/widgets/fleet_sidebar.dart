import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:nethive_neo/helpers/constants.dart';
import 'package:nethive_neo/providers/visual_state_provider.dart';
import 'package:nethive_neo/providers/fleet_view_provider.dart';
import 'package:nethive_neo/theme/theme.dart';
import 'package:nethive_neo/widgets/demo_badge.dart';

/// Sidebar de navegación para escritorio
/// Contiene logo, navegación, toggle de tema y botón de salida
class FleetSidebar extends StatelessWidget {
  const FleetSidebar({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final viewProvider = context.watch<FleetViewProvider>();
    final isCollapsed = viewProvider.isSidebarCollapsed;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      width: isCollapsed ? 72 : 280,
      decoration: BoxDecoration(
        color: theme.cardBackground,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(2, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header con logo y nombre
          Container(
            padding: EdgeInsets.all(isCollapsed ? 12 : 24),
            decoration: BoxDecoration(
              color: theme.primary.withOpacity(0.05),
              border: Border(
                bottom: BorderSide(color: theme.divider, width: 1),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Logo y nombre de la empresa
                if (isCollapsed)
                  // Modo colapsado: solo logo
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: theme.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.local_shipping,
                      color: Colors.white,
                      size: 28,
                    ),
                  )
                else
                  // Modo expandido: logo + texto
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: theme.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.local_shipping,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              companyName,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: theme.textPrimary,
                              ),
                            ),
                            Text(
                              'Fleet Management',
                              style: TextStyle(
                                fontSize: 12,
                                color: theme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                if (!isCollapsed) ...[
                  const SizedBox(height: 16),
                  const DemoBadge(size: BadgeSize.small),
                ],
              ],
            ),
          ),

          // Navegación
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                _SidebarItem(
                  icon: Icons.dashboard,
                  label: 'Dashboard Principal',
                  route: '/',
                  theme: theme,
                  isCollapsed: isCollapsed,
                ),
                const SizedBox(height: 4),
                _SidebarItem(
                  icon: Icons.local_shipping,
                  label: 'Vehículos',
                  route: '/vehicles',
                  theme: theme,
                  isCollapsed: isCollapsed,
                ),
                const SizedBox(height: 4),
                _SidebarItem(
                  icon: Icons.route,
                  label: 'Rutas',
                  route: '/routes',
                  theme: theme,
                  isCollapsed: isCollapsed,
                ),
                const SizedBox(height: 4),
                _SidebarItem(
                  icon: Icons.warning_amber,
                  label: 'Alertas',
                  route: '/alerts',
                  theme: theme,
                  isCollapsed: isCollapsed,
                ),
                const SizedBox(height: 4),
                _SidebarItem(
                  icon: Icons.analytics,
                  label: 'Reportes',
                  route: '/reports',
                  theme: theme,
                  isCollapsed: isCollapsed,
                ),
              ],
            ),
          ),

          // Footer con controles
          Container(
            padding: EdgeInsets.all(isCollapsed ? 8 : 16),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: theme.divider, width: 1),
              ),
            ),
            child: Column(
              children: [
                // Botón toggle de colapso
                _CollapseToggleButton(theme: theme, isCollapsed: isCollapsed),
                if (!isCollapsed) ...[
                  const SizedBox(height: 12),
                  // Toggle de tema
                  _ThemeToggle(theme: theme),
                  const SizedBox(height: 12),
                  // Botón de salida a sitio web
                  _ExitButton(theme: theme),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Item de navegación del sidebar
class _SidebarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String route;
  final AppTheme theme;
  final bool isCollapsed;

  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.route,
    required this.theme,
    this.isCollapsed = false,
  });

  @override
  Widget build(BuildContext context) {
    final currentRoute = GoRouterState.of(context).uri.toString();
    final isActive = currentRoute == route;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.go(route),
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isActive
                  ? theme.primary.withOpacity(0.1)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              border: isActive
                  ? Border.all(color: theme.primary.withOpacity(0.3), width: 1)
                  : null,
            ),
            child: isCollapsed
                ? Center(
                    child: Icon(
                      icon,
                      size: 24,
                      color: isActive ? theme.primary : theme.textSecondary,
                    ),
                  )
                : Row(
                    children: [
                      Icon(
                        icon,
                        size: 20,
                        color: isActive ? theme.primary : theme.textSecondary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          label,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight:
                                isActive ? FontWeight.w600 : FontWeight.normal,
                            color: isActive ? theme.primary : theme.textPrimary,
                          ),
                        ),
                      ),
                      if (isActive)
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: theme.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// Botón para colapsar/expandir el sidebar
class _CollapseToggleButton extends StatelessWidget {
  final AppTheme theme;
  final bool isCollapsed;

  const _CollapseToggleButton({
    required this.theme,
    required this.isCollapsed,
  });

  @override
  Widget build(BuildContext context) {
    final viewProvider = context.read<FleetViewProvider>();

    return Material(
      color: theme.primary.withOpacity(0.1),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: () => viewProvider.toggleSidebar(),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: isCollapsed
              ? Center(
                  child: Icon(
                    Icons.chevron_right,
                    size: 24,
                    color: theme.primary,
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.chevron_left, size: 18, color: theme.primary),
                    const SizedBox(width: 8),
                    Text(
                      'Compactar',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: theme.primary,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Toggle para cambiar entre tema claro y oscuro
class _ThemeToggle extends StatelessWidget {
  final AppTheme theme;

  const _ThemeToggle({required this.theme});

  @override
  Widget build(BuildContext context) {
    final visualStateProvider = context.watch<VisualStateProvider>();
    final isDark = visualStateProvider.themeMode == ThemeMode.dark;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: theme.background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ThemeToggleButton(
              icon: Icons.light_mode,
              label: 'Claro',
              isActive: !isDark,
              onTap: () => visualStateProvider.setThemeMode(ThemeMode.light),
              theme: theme,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _ThemeToggleButton(
              icon: Icons.dark_mode,
              label: 'Oscuro',
              isActive: isDark,
              onTap: () => visualStateProvider.setThemeMode(ThemeMode.dark),
              theme: theme,
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeToggleButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final AppTheme theme;

  const _ThemeToggleButton({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isActive ? theme.primary : Colors.transparent,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: isActive ? Colors.white : theme.textSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                  color: isActive ? Colors.white : theme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Botón para salir a la página web de CBLuna
class _ExitButton extends StatelessWidget {
  final AppTheme theme;

  const _ExitButton({required this.theme});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: theme.error.withOpacity(0.1),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: () {
          // Redirigir a la página web de CBLuna
          // En web usaríamos window.open, en mobile showDialog o url_launcher
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Salir de la demo'),
              content: Text(
                '¿Deseas visitar el sitio web de $companyName?',
                style: TextStyle(color: theme.textPrimary),
              ),
              backgroundColor: theme.cardBackground,
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    // TODO: Implementar navegación a companyWebsite
                    // url_launcher: launch(companyWebsite)
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.primary,
                  ),
                  child: const Text('Visitar sitio'),
                ),
              ],
            ),
          );
        },
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.exit_to_app, size: 18, color: theme.error),
              const SizedBox(width: 8),
              Text(
                'Salir de la demo',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: theme.error,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
