import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nethive_neo/helpers/scroll_behavior.dart';
import 'package:nethive_neo/internationalization/internationalization.dart';
import 'package:nethive_neo/router/router.dart';
import 'package:nethive_neo/theme/theme.dart';
import 'package:provider/provider.dart';

import 'package:nethive_neo/providers/visual_state_provider.dart';
import 'package:nethive_neo/providers/fleet_provider.dart';
import 'package:nethive_neo/providers/fleet_view_provider.dart';
import 'package:nethive_neo/providers/vehicle_simulation_provider.dart';
import 'package:nethive_neo/providers/vehicle_animation_provider.dart';
import 'package:nethive_neo/providers/map_controller_provider.dart';
import 'package:nethive_neo/helpers/globals.dart';
import 'package:url_strategy/url_strategy.dart';
import 'package:flutter_portal/flutter_portal.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  setPathUrlStrategy();

  // Initialize globals (SharedPreferences for theme)
  await initGlobals();

  GoRouter.optionURLReflectsImperativeAPIs = true;

  runApp(
    MultiProvider(
      providers: [
        // Estado visual general
        ChangeNotifierProvider(
            create: (context) => VisualStateProvider(context)),

        // Fleet Management providers
        ChangeNotifierProvider(create: (context) => FleetProvider()),
        ChangeNotifierProvider(create: (context) => FleetViewProvider()),
        ChangeNotifierProvider(create: (context) => MapControllerProvider()),
        ChangeNotifierProvider(create: (context) => VehicleAnimationProvider()),
        ChangeNotifierProxyProvider<FleetProvider, VehicleSimulationProvider>(
          create: (context) => VehicleSimulationProvider(
            context.read<FleetProvider>(),
          ),
          update: (context, fleetProvider, previous) =>
              previous ?? VehicleSimulationProvider(fleetProvider),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  // This widget is the root of your application.
  @override
  State<MyApp> createState() => _MyAppState();

  static _MyAppState of(BuildContext context) =>
      context.findAncestorStateOfType<_MyAppState>()!;
}

class _MyAppState extends State<MyApp> {
  Locale _locale = const Locale('es');
  ThemeMode _themeMode = AppTheme.themeMode;

  void setLocale(Locale value) => setState(() => _locale = value);
  void setThemeMode(ThemeMode mode) => setState(() {
        _themeMode = mode;
        AppTheme.saveThemeMode(mode);
      });

  @override
  Widget build(BuildContext context) {
    // Escuchar cambios en el provider de tema
    final visualStateProvider = context.watch<VisualStateProvider>();
    if (_themeMode != visualStateProvider.themeMode) {
      _themeMode = visualStateProvider.themeMode;
    }

    return Portal(
      child: MaterialApp.router(
        title: 'CBLuna Dashboard Demos',
        debugShowCheckedModeBanner: false,
        locale: _locale,
        localizationsDelegates: const [
          AppLocalizationsDelegate(),
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('en', 'US')],
        theme: ThemeData(
          brightness: Brightness.light,
          dividerColor: Colors.grey,
        ),
        darkTheme: ThemeData(
          brightness: Brightness.dark,
          dividerColor: Colors.grey,
        ),
        themeMode: _themeMode,
        routerConfig: router,
        scrollBehavior: MyCustomScrollBehavior(),
      ),
    );
  }
}
