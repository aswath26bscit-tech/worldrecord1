import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:rainwater_calculator/app.dart';

void main() {
  testWidgets('OfficeExit dashboard renders shell and key sections', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1200, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const RainWaterApp());
    expect(find.text('OfficeExit'), findsOneWidget);
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Checklists'), findsWidgets);
    expect(find.text('Exit Map'), findsWidgets);
    expect(find.text('Guide'), findsOneWidget);
    expect(find.text('Office Safety Management Hub'), findsOneWidget);
    expect(find.text('Smoke Sensor Advisory'), findsOneWidget);
  });

  testWidgets('Emergency Evacuation Guide renders scenarios and contacts', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1200, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const RainWaterApp());
    await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Guide')));
    await tester.pumpAndSettle();

    expect(find.text('Emergency Evacuation'), findsOneWidget);
    expect(find.text('Fire Emergency Alerts'), findsOneWidget);
    expect(find.text('Emergency Announcements'), findsOneWidget);
  });

  testWidgets('Building Safety Checklist tab renders items and summary', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1200, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const RainWaterApp());
    await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Checklists')));
    await tester.pumpAndSettle();

    expect(find.text('Building Safety Checklist'), findsOneWidget);
    expect(find.text('SAFETY READINESS SCORE'), findsOneWidget);
    expect(find.text('Emergency exit doors unobstructed'), findsOneWidget);

    await tester.tap(find.text('Evacuation Checklist'));
    await tester.pumpAndSettle();
    expect(find.text('EVACUATION CHECKLIST'), findsOneWidget);
    expect(find.text('Stop work & stay calm'), findsOneWidget);
  });

  testWidgets('Safe Exit Map tab renders campus and floor views', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1200, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const RainWaterApp());
    await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Exit Map')));
    await tester.pumpAndSettle();

    expect(find.text('Safe Exit Map'), findsOneWidget);
    expect(find.text('Outdoor Assembly & Safe Exit Map'), findsOneWidget);

    await tester.tap(find.text('Floor Plans'));
    await tester.pumpAndSettle();
    expect(find.text('Office Emergency Exit Routes'), findsOneWidget);
  });
}
