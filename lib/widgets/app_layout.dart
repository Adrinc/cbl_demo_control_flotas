import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nethive_neo/helpers/constants.dart';
import 'package:nethive_neo/providers/fleet_view_provider.dart';
import 'package:nethive_neo/theme/theme.dart';
import 'package:nethive_neo/widgets/fleet_sidebar.dart';
import 'package:nethive_neo/widgets/fleet_app_bar.dart';

/// Layout principal de la aplicación con sidebar y contenido
/// Incluye sidebar para desktop y app bar para móvil
class AppLayout extends StatelessWidget {
  final Widget child;

  const AppLayout({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final viewProvider = context.watch<FleetViewProvider>();
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < mobileSize;
    final sidebarWidth = viewProvider.isSidebarCollapsed ? 72.0 : 280.0;

    return Scaffold(
      backgroundColor: theme.background,
      // App bar solo en móvil
      appBar: isMobile ? const FleetAppBar() : null,
      body: Row(
        children: [
          // Sidebar solo en desktop
          if (!isMobile) const FleetSidebar(),
          // Contenido principal
          Expanded(
            child: child,
          ),
        ],
      ),
    );
  }
}
