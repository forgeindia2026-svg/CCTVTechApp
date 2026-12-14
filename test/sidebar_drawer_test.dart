import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sktechapp/core/routes/app_routes.dart';
import 'package:sktechapp/shared/widgets/sk_hamburger_button.dart';
import 'package:sktechapp/shared/widgets/sk_sidebar_drawer.dart';

void main() {
  group('Sidebar Drawer Unit & Widget Tests', () {
    testWidgets('SkSidebarDrawer renders correct header, workforce portal, account & operations, and user footer', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            drawer: const SkSidebarDrawer(currentRoute: AppRoutes.home),
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => Scaffold.of(context).openDrawer(),
                child: const Text('Open Drawer'),
              ),
            ),
          ),
        ),
      );

      // Open the drawer
      await tester.tap(find.text('Open Drawer'));
      await tester.pumpAndSettle();

      // Check Brand Header
      expect(find.text('SK Technology'), findsOneWidget);
      expect(find.text('CCTV SOLUTIONS'), findsOneWidget);
      expect(find.text('WORKFORCE PORTAL'), findsOneWidget);

      // Check Workforce Portal Items
      expect(find.text('Dashboard'), findsOneWidget);
      expect(find.text('Work / Tasks'), findsNothing);
      expect(find.text('Performance Analytics'), findsOneWidget);
      expect(find.text('Notifications'), findsOneWidget);

      // Check Account & Operations Section & Profile item
      expect(find.text('ACCOUNT & OPERATIONS'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);

      // Check User Profile Footer Card
      expect(find.text('Technician'), findsOneWidget);
      expect(find.text('SK-TECH'), findsOneWidget);
      expect(find.byIcon(Icons.logout_rounded), findsOneWidget);

      // Verify Excluded Items per User Request
      expect(find.text('Settings'), findsNothing);
      expect(find.text('Helpdesk & Queries'), findsNothing);
    });

    testWidgets('SkHamburgerButton opens Scaffold drawer on tap', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            drawer: const SkSidebarDrawer(currentRoute: AppRoutes.home),
            body: const Center(
              child: SkHamburgerButton(),
            ),
          ),
        ),
      );

      expect(find.byType(SkHamburgerButton), findsOneWidget);

      // Tap hamburger button to open drawer
      await tester.tap(find.byType(SkHamburgerButton));
      await tester.pumpAndSettle();

      // Drawer should now be visible
      expect(find.text('SK Technology'), findsOneWidget);
    });
  });
}
