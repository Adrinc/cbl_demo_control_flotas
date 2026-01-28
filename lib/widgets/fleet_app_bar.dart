import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:nethive_neo/helpers/constants.dart';
import 'package:nethive_neo/providers/visual_state_provider.dart';
import 'package:nethive_neo/theme/theme.dart';
import 'package:nethive_neo/widgets/demo_badge.dart';

/// AppBar de navegación para móviles
/// Incluye hamburger menu, título y controles
class FleetAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final List<Widget>? actions;

  const FleetAppBar({
    super.key,
    this.title,
    this.actions,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);

    return AppBar(
      backgroundColor: theme.cardBackground,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      leading: IconButton(
        icon: Icon(Icons.menu, color: theme.textPrimary),
        onPressed: () => _showNavigationDrawer(context),
      ),
      title: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: theme.primary,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.local_shipping,
              color: Colors.white,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title ?? companyName,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: theme.textPrimary,
                  ),
                ),
                Text(
                  'Fleet Management',
                  style: TextStyle(
                    fontSize: 10,
                    color: theme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: actions ??
          [
            // Botón de tema
            IconButton(
              icon: Icon(
                context.watch<VisualStateProvider>().themeMode == ThemeMode.dark
                    ? Icons.light_mode
                    : Icons.dark_mode,
                color: theme.textSecondary,
              ),
              onPressed: () {
                final provider = context.read<VisualStateProvider>();
                provider.setThemeMode(
                  provider.themeMode == ThemeMode.dark
                      ? ThemeMode.light
                      : ThemeMode.dark,
                );
              },
            ),
            const SizedBox(width: 8),
          ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Divider(height: 1, color: theme.divider),
      ),
    );
  }

  void _showNavigationDrawer(BuildContext context) {
    final theme = AppTheme.of(context);
    final currentRoute = GoRouterState.of(context).uri.toString();

    showModalBottomSheet(
      context: context,
      backgroundColor: theme.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (modalContext) => _NavigationDrawer(
        currentRoute: currentRoute,
        onNavigate: (String route) {
          Navigator.of(modalContext).pop();
          context.go(route);
        },
      ),
    );
  }
}

/// Drawer de navegación para móviles
class _NavigationDrawer extends StatelessWidget {
  final String currentRoute;
  final void Function(String route) onNavigate;

  const _NavigationDrawer({
    required this.currentRoute,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle para arrastrar
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: theme.divider,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: theme.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.local_shipping,
                    color: Colors.white,
                    size: 24,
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
                          fontSize: 16,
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
                const DemoBadge(size: BadgeSize.small),
              ],
            ),
          ),

          Divider(color: theme.divider, height: 24),

          // Navegación
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              children: [
                _DrawerItem(
                  icon: Icons.dashboard,
                  label: 'Dashboard Principal',
                  route: '/',
                  theme: theme,
                  isActive: currentRoute == '/',
                  onTap: () => onNavigate('/'),
                ),
                _DrawerItem(
                  icon: Icons.map,
                  label: 'Vista de Mapa',
                  route: '/map',
                  theme: theme,
                  isActive: currentRoute == '/map',
                  onTap: () => onNavigate('/map'),
                ),
                _DrawerItem(
                  icon: Icons.local_shipping,
                  label: 'Vehículos',
                  route: '/vehicles',
                  theme: theme,
                  isActive: currentRoute == '/vehicles',
                  onTap: () => onNavigate('/vehicles'),
                ),
                _DrawerItem(
                  icon: Icons.route,
                  label: 'Rutas',
                  route: '/routes',
                  theme: theme,
                  isActive: currentRoute == '/routes',
                  onTap: () => onNavigate('/routes'),
                ),
                _DrawerItem(
                  icon: Icons.warning_amber,
                  label: 'Alertas',
                  route: '/alerts',
                  theme: theme,
                  isActive: currentRoute == '/alerts',
                  onTap: () => onNavigate('/alerts'),
                ),
                _DrawerItem(
                  icon: Icons.analytics,
                  label: 'Reportes',
                  route: '/reports',
                  theme: theme,
                  isActive: currentRoute == '/reports',
                  onTap: () => onNavigate('/reports'),
                ),
              ],
            ),
          ),

          Divider(color: theme.divider, height: 24),

          // Botón de salida
          Padding(
            padding: const EdgeInsets.all(16),
            child: Material(
              color: theme.error.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                onTap: () {
                  Navigator.of(context).pop();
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
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.exit_to_app, color: theme.error, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Salir de la demo',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: theme.error,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String route;
  final AppTheme theme;
  final bool isActive;
  final VoidCallback onTap;

  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.route,
    required this.theme,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Material(
        color: isActive ? theme.primary.withOpacity(0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 22,
                  color: isActive ? theme.primary : theme.textSecondary,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight:
                          isActive ? FontWeight.w600 : FontWeight.normal,
                      color: isActive ? theme.primary : theme.textPrimary,
                    ),
                  ),
                ),
                if (isActive)
                  Container(
                    width: 8,
                    height: 8,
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
