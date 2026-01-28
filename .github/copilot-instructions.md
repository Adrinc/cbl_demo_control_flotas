# Copilot Instructions for CBLuna Fleet Management Demo

## Project Overview
**CBLuna Fleet Management Demo** is a cross-platform Flutter demo application (Web, Windows, iOS, Android, macOS, Linux) showcasing an interactive fleet management dashboard with real-time vehicle tracking, status management, and route simulation. Built with Provider state management, responsive design, and OpenStreetMap integration. **This is a pure demo application with hardcoded data - NO backend connections, NO authentication, NO data persistence.**

**Purpose**: Demonstrate CBLuna's capabilities in creating enterprise-grade fleet management solutions for potential clients evaluating logistics and transportation technology services.

**Key Demo Features**:
- 🗺️ **Interactive Map**: Real-time vehicle tracking with OpenStreetMap (flutter_map)
- 🚗 **Vehicle Management**: 12-15 vehicles with live status updates (Active/Maintenance/Stopped/Alert)
- 📍 **Route Simulation**: Animated vehicle movement along predefined routes with speed controls (1x/2x/4x)
- 📊 **Live KPIs**: Fleet metrics (active vehicles, uptime, efficiency, alerts)
- 🎮 **Interactive Demo**: Full state management without backend - all changes visual only
- 📱 **Responsive Design**: Desktop (sidebar) + Mobile (top bar) optimized layouts

## Architecture Patterns

### State Management
- **Provider Pattern**: Uses `provider: ^6.1.1` for dependency injection and state management
- **Key Providers** (in `lib/providers/`):
  - `FleetProvider()`: Manages fleet data, vehicle states, and simulation controls
  - `VehicleSimulationProvider()`: Handles real-time vehicle movement animation
  - `MapControllerProvider()`: Controls map interactions, zoom, and camera position
- **Setup**: Providers are registered in `main()` via `MultiProvider` before app initialization
- **Simulation Loop**: Uses `Timer.periodic` (1-2s intervals) for vehicle position updates
- Reference: [lib/main.dart](lib/main.dart)

### Routing
- **Router**: `go_router: ^14.8.1` for declarative navigation
- **Key Config**: Single router file at [lib/router/router.dart](lib/router/router.dart)
- **URL Strategy**: Uses `url_strategy: ^0.2.0` to remove `#` from web URLs (configured in `main()`)
- **No Authentication**: Direct access to dashboard view - no login required
- Routes: `/` (fleet dashboard), `/vehicle/:id` (vehicle detail), external redirect to `https://cbluna.com/`

### Theme System
- **Fleet Management Theme**: Single cohesive color palette for logistics/tracking interface
- **Color Scheme**:
  - Primary: Professional blue (#2563EB) for corporate identity
  - Vehicle States: Semantic colors (Green: Active, Amber: Maintenance, Grey: Stopped, Red: Alert)
  - Map Elements: Blue routes, semi-transparent overlays
- **Light/Dark Modes**: Full support with adjusted contrast for both modes
- **Storage**: Theme preference saved via `SharedPreferences` under key `__theme_mode__`
- **Toggle**: Theme switcher in sidebar (desktop) or menu (mobile)
- Font: Uses `google_fonts: ^6.2.1` with Poppins as primary font

### Data Layer (Mock/Hardcoded)
- **Mock Data**: All data in [lib/data/mock_data.dart](lib/data/mock_data.dart)
  - Fleet: 12-15 vehicles with IDs (TRK-021, VAN-005, etc.)
  - Vehicle data: Status, position (LatLng), speed, fuel, driver, alerts
  - Routes: Predefined waypoint arrays for simulation (5-8 routes)
  - KPIs: Uptime, efficiency, active count, alert count
- **No Persistence**: Changes exist only in memory during session
- **No Backend**: Zero API calls, zero GPS tracking, zero database queries
- **Simulation**: `Timer.periodic` updates vehicle positions along predefined routes
- **Models**: Simplified models in [lib/models/](lib/models/) for demo data structure

## Project Structure

```
lib/
├── main.dart              # App entry, MultiProvider setup
├── data/                  # Mock/hardcoded data
│   ├── mock_data.dart     # All demo data (fleet, vehicles, routes, KPIs)
│   └── routes_data.dart   # Predefined route waypoints for simulation
├── functions/             # Pure utility functions (formatting, validation)
├── helpers/               # Shared utilities and constants
│   ├── constants.dart     # Demo constants (breakpoints, fleet config)
│   ├── globals.dart       # Global state (prefs, navigation keys)
│   └── color_extension.dart, scroll_behavior.dart
├── internationalization/  # i18n with intl package (multi-language support)
├── models/                # Simplified Dart models
│   ├── vehicle.dart       # Vehicle model (id, status, position, etc.)
│   ├── route.dart         # Route model (waypoints, origin, destination)
│   ├── alert.dart         # Alert model
│   └── models.dart        # Barrel file
├── pages/                 # Full-page widgets
│   ├── fleet_dashboard/   # Main dashboard with map + KPIs
│   ├── vehicle_detail/    # Vehicle detail view
│   └── page_not_found/    # 404 fallback
├── providers/             # ChangeNotifier providers for UI state
│   ├── fleet_provider.dart           # Fleet data & vehicle state management
│   ├── vehicle_simulation_provider.dart  # Real-time movement simulation
│   └── map_controller_provider.dart  # Map camera & interaction controls
├── router/                # GoRouter configuration
├── theme/                 # Theme definitions
│   └── theme.dart         # Fleet management color palette
└── widgets/               # Reusable UI components
    ├── fleet_sidebar.dart          # Desktop navigation sidebar
    ├── fleet_app_bar.dart          # Mobile top bar
    ├── demo_badge.dart             # "MODO DEMO" badge
    ├── fleet_map.dart              # Interactive map widget
    ├── vehicle_marker.dart         # Map markers with status colors
    ├── vehicle_list_item.dart      # Vehicle card in list
    ├── vehicle_detail_drawer.dart  # Detail panel/drawer
    ├── route_drawer.dart           # Route lines on map
    ├── simulation_controls.dart    # Play/Pause + speed controls
    ├── kpi_card.dart               # KPI display cards
    └── ...
```

## Critical Dependencies & Integration Points

### UI Libraries
- **flutter_map**: OpenStreetMap integration for interactive maps
- **flutter_map_cancellable_tile_provider**: Performance optimization for tile loading
- **latlong2**: Geographic coordinate calculations (LatLng)
- **google_fonts**: Typography via Poppins font
- **provider**: State management
- **go_router**: Navigation and routing
- **shared_preferences**: Theme mode persistence only

### Demo-Specific
- **No external services**: All third-party services removed
- **No authentication**: Direct access to dashboards
- **No persistence**: All changes in memory only
- **Responsive**: Mobile breakpoint at 768px
- **External redirect**: Exit button redirects to https://cbluna.com/

## Important Conventions

### Naming & Organization
- **Files**: `snake_case.dart` for files, camelCase for classes/variables
- **Imports**: Group as (1) dart:, (2) package:flutter, (3) package:third_party, (4) relative imports
- **Constants**: All caps with underscores (e.g., `kThemeModeKey`, `organizationId`)

### State Updates
- **Never mutate**: Always create new instances or use `notifyListeners()` in ChangeNotifiers
- **Build context usage**: Pass context when needed for theme/localization, avoid storing globally
- **Disposal**: Remember to dispose listeners/controllers in `dispose()` methods

### Error Handling
- **No network errors**: No API calls to fail
- **UI feedback**: Use `snackbarKey` (GlobalKey in globals.dart) for user messages
- **Validation**: Client-side only (email format, required fields)

## Build & Deployment

### Commands
```bash
# Clean & prepare
flutter clean && flutter pub get

# Windows debug/release
flutter run -d windows
flutter build windows --release

# Web deployment
flutter build web --release
# Output: build/web/ (serve with static hosting)

# Mobile builds
flutter build apk --release      # Android
flutter build ios --release      # iOS
```

### Important Notes
- **Windows symlink issue**: If you get `ephemeral\.plugin_symlinks` errors, run `flutter clean`
- **Web**: Check `build/web/index.html` for configuration after build
- **Intl override**: Project requires `intl: ^0.19.0` due to pluto_grid compatibility

## Common Workflows

### Adding a New Page
1. Create widget in `lib/pages/my_page.dart` extending `StatelessWidget` or `StatefulWidget`
2. Add route to [lib/router/router.dart](lib/router/router.dart) with GoRoute configuration
3. If needs state: Create provider in `lib/providers/` extending `ChangeNotifier`
4. Register provider in `main()` `MultiProvider` list if global, or wrap page with `ChangeNotifierProvider` if local

### Adding Mock Data
1. Define model in `lib/models/` with simple Dart classes
2. Add data to [lib/data/mock_data.dart](lib/data/mock_data.dart) as static lists
3. Import and use directly in widgets or providers
4. Remember: Changes are in-memory only, no persistence

### Styling Pages
- Use `AppTheme.of(context)` to get current theme colors/styles
- Reference [lib/theme/theme.dart](lib/theme/theme.dart) for available color properties
- Responsive breakpoint: `mobileSize = 768` pixels (check in [lib/helpers/constants.dart](lib/helpers/constants.dart))

## What You MUST Know Before Coding

1. **No backend**: This is a pure demo - no APIs, no database, no real persistence
2. **Mock data only**: All data in [lib/data/mock_data.dart](lib/data/mock_data.dart) - changes live in memory
3. **No authentication**: Direct access to dashboards - no login page
4. **Single theme**: Fleet management theme (blue/green/amber/red) with light/dark mode support
5. **Sidebar navigation**: Fixed sidebar with dashboard list + exit button to https://cbluna.com/
6. **OpenStreetMap**: Using flutter_map for interactive vehicle tracking

## Quick Links
- **Demo Purpose**: Showcase CBLuna's fleet management capabilities
- **Design System**: Professional logistics theme (Corporate blue, Vehicle states: Green/Amber/Red/Grey)
- **Target Audience**: Potential clients evaluating fleet/logistics management solutions
- **Main Site**: https://cbluna.com/ (exit button destination)
