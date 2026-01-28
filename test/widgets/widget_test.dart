import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:nethive_neo/models/models.dart';
import 'package:nethive_neo/widgets/kpi_card.dart';
import 'package:nethive_neo/theme/theme.dart';
import 'package:nethive_neo/providers/visual_state_provider.dart';
import 'package:provider/provider.dart';

void main() {
  group('KpiCard Widget Tests', () {
    testWidgets('KpiCard debe mostrar título y valor correctamente',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (context) => VisualStateProvider(context),
          child: MaterialApp(
            home: Scaffold(
              body: KpiCard(
                title: 'Vehículos Activos',
                value: '12',
                icon: Icons.local_shipping,
                trend: '+2.5%',
                isTrendPositive: true,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Vehículos Activos'), findsOneWidget);
      expect(find.text('12'), findsOneWidget);
      expect(find.byIcon(Icons.local_shipping), findsOneWidget);
    });

    testWidgets('KpiCard debe mostrar trend positivo',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (context) => VisualStateProvider(context),
          child: MaterialApp(
            home: Scaffold(
              body: KpiCard(
                title: 'Test',
                value: '100',
                icon: Icons.trending_up,
                trend: '+5.0%',
                isTrendPositive: true,
              ),
            ),
          ),
        ),
      );

      expect(find.text('+5.0%'), findsOneWidget);
    });

    testWidgets('KpiCard debe mostrar trend negativo',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (context) => VisualStateProvider(context),
          child: MaterialApp(
            home: Scaffold(
              body: KpiCard(
                title: 'Test',
                value: '100',
                icon: Icons.trending_down,
                trend: '-3.0%',
                isTrendPositive: false,
              ),
            ),
          ),
        ),
      );

      expect(find.text('-3.0%'), findsOneWidget);
    });
  });

  group('Vehicle Model Tests', () {
    late Vehicle testVehicle;

    setUp(() {
      testVehicle = Vehicle(
        id: 'TRK-001',
        plate: 'ABC123',
        type: VehicleType.truck,
        status: VehicleStatus.active,
        driver: 'Juan Pérez',
        speed: 60.0,
        fuel: 75.0,
        position: const LatLng(19.4326, -99.1332),
        lastUpdate: DateTime.now(),
      );
    });

    testWidgets('Vehicle debe tener valores correctos',
        (WidgetTester tester) async {
      expect(testVehicle.id, 'TRK-001');
      expect(testVehicle.driver, 'Juan Pérez');
      expect(testVehicle.speedFormatted, '60 km/h'); // Redondeado
    });
  });
}
