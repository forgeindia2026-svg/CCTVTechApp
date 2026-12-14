import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sktechapp/features/analytics/presentation/screens/performance_analytics_screen.dart';

import 'package:sktechapp/l10n/app_localizations.dart';

void main() {
  group('Performance & Analytics Screen Unit & Widget Tests', () {
    testWidgets('PerformanceAnalyticsScreen renders header, KPIs, chart, metrics, and achievements', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: PerformanceAnalyticsScreen(),
        ),
      );

      // Check Header
      expect(find.text('Performance & Analytics'), findsOneWidget);
      expect(find.text('Technician'), findsOneWidget);
      expect(find.text('CCTV & Network Specialist • ID: SK-TECH'), findsOneWidget);

      // Check Section Headers
      expect(find.text('Key Performance Indicators'), findsOneWidget);
      expect(find.text('Weekly Work Activity'), findsOneWidget);
      expect(find.text('Service Quality Metrics'), findsOneWidget);
      expect(find.text('Badges & Achievements'), findsOneWidget);

      // Check KPI Cards
      expect(find.text('Jobs Completed'), findsOneWidget);
      expect(find.text('48'), findsOneWidget);
      expect(find.text('Customer Rating'), findsOneWidget);
      expect(find.text('4.9 ★'), findsOneWidget);
      expect(find.text('On-Time Arrival'), findsOneWidget);
      expect(find.text('98.2%'), findsOneWidget);
      expect(find.text('First-Time Fix Rate'), findsOneWidget);
      expect(find.text('96.5%'), findsOneWidget);

      // Check Achievements
      expect(find.text('Top Technician of the Month'), findsOneWidget);
      expect(find.text('CCTV Master Specialist'), findsOneWidget);
      expect(find.text('100+ Jobs Milestone'), findsOneWidget);
    });
  });
}
