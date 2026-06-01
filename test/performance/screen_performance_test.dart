import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:gouni_app/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Screen Performance Tests', () {
    testWidgets('Login Screen - Initial Render Performance', (WidgetTester tester) async {
      final stopwatch = Stopwatch()..start();
      
      app.main();
      await tester.pumpAndSettle();
      
      stopwatch.stop();
      
      print('Login Screen Render Time: ${stopwatch.elapsedMilliseconds}ms');
      expect(stopwatch.elapsedMilliseconds, lessThan(2000)); // Should render in < 2 seconds
    });

    testWidgets('Login Screen - Widget Build Performance', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      final stopwatch = Stopwatch()..start();
      
      // Rebuild the screen
      await tester.pump();
      
      stopwatch.stop();
      
      print('Login Screen Rebuild Time: ${stopwatch.elapsedMilliseconds}ms');
      expect(stopwatch.elapsedMilliseconds, lessThan(100)); // Should rebuild in < 100ms
    });

    testWidgets('Student Dashboard - Load Performance', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Navigate to student dashboard
      final homeTab = find.text('الرئيسية');
      await tester.tap(homeTab);
      await tester.pumpAndSettle();

      final stopwatch = Stopwatch()..start();
      
      // Measure load time
      await tester.pumpAndSettle();
      
      stopwatch.stop();
      
      print('Student Dashboard Load Time: ${stopwatch.elapsedMilliseconds}ms');
      expect(stopwatch.elapsedMilliseconds, lessThan(1500)); // Should load in < 1.5 seconds
    });

    testWidgets('Universities Screen - Scroll Performance', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Navigate to universities
      final universitiesTab = find.text('الجامعات');
      await tester.tap(universitiesTab);
      await tester.pumpAndSettle();

      final stopwatch = Stopwatch()..start();
      
      // Scroll through universities
      await tester.drag(find.byType(ListView), const Offset(0, -500));
      await tester.pump();
      
      stopwatch.stop();
      
      print('Universities Scroll Time: ${stopwatch.elapsedMilliseconds}ms');
      expect(stopwatch.elapsedMilliseconds, lessThan(200)); // Should scroll in < 200ms
    });

    testWidgets('Admin Dashboard - Real-time Update Performance', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Navigate to admin dashboard
      final studentsTab = find.text('الطلاب');
      await tester.tap(studentsTab);
      await tester.pumpAndSettle();

      final stopwatch = Stopwatch()..start();
      
      // Wait for real-time update
      await tester.pumpAndSettle(const Duration(seconds: 2));
      
      stopwatch.stop();
      
      print('Admin Dashboard Real-time Update Time: ${stopwatch.elapsedMilliseconds}ms');
      expect(stopwatch.elapsedMilliseconds, lessThan(2500)); // Should update in < 2.5 seconds
    });

    testWidgets('Search Screen - Query Performance', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Navigate to universities
      final universitiesTab = find.text('الجامعات');
      await tester.tap(universitiesTab);
      await tester.pumpAndSettle();

      // Tap search field
      final searchField = find.byValueKey('search_field');
      await tester.tap(searchField);
      await tester.pumpAndSettle();

      final stopwatch = Stopwatch()..start();
      
      // Enter search query
      await tester.enterText(searchField, 'القاهرة');
      await tester.pumpAndSettle();
      
      stopwatch.stop();
      
      print('Search Query Time: ${stopwatch.elapsedMilliseconds}ms');
      expect(stopwatch.elapsedMilliseconds, lessThan(500)); // Should query in < 500ms
    });

    testWidgets('Profile Screen - Image Load Performance', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Navigate to settings
      final drawerButton = find.byIcon(Icons.menu);
      await tester.tap(drawerButton);
      await tester.pumpAndSettle();

      final settingsOption = find.text('الإعدادات');
      await tester.tap(settingsOption);
      await tester.pumpAndSettle();

      final stopwatch = Stopwatch()..start();
      
      // Wait for profile image to load
      await tester.pumpAndSettle(const Duration(seconds: 2));
      
      stopwatch.stop();
      
      print('Profile Image Load Time: ${stopwatch.elapsedMilliseconds}ms');
      expect(stopwatch.elapsedMilliseconds, lessThan(3000)); // Should load in < 3 seconds
    });

    testWidgets('Chat Screen - Message Load Performance', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Navigate to chat
      final chatTab = find.text('المحادثات');
      await tester.tap(chatTab);
      await tester.pumpAndSettle();

      final stopwatch = Stopwatch()..start();
      
      // Wait for messages to load
      await tester.pumpAndSettle(const Duration(seconds: 2));
      
      stopwatch.stop();
      
      print('Chat Messages Load Time: ${stopwatch.elapsedMilliseconds}ms');
      expect(stopwatch.elapsedMilliseconds, lessThan(2000)); // Should load in < 2 seconds
    });

    testWidgets('Documents Screen - List Load Performance', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Navigate to documents
      final documentsTab = find.text('المستندات');
      await tester.tap(documentsTab);
      await tester.pumpAndSettle();

      final stopwatch = Stopwatch()..start();
      
      // Wait for documents to load
      await tester.pumpAndSettle();
      
      stopwatch.stop();
      
      print('Documents List Load Time: ${stopwatch.elapsedMilliseconds}ms');
      expect(stopwatch.elapsedMilliseconds, lessThan(1000)); // Should load in < 1 second
    });

    testWidgets('Payments Screen - List Load Performance', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Navigate to payments
      final paymentsTab = find.text('المدفوعات');
      await tester.tap(paymentsTab);
      await tester.pumpAndSettle();

      final stopwatch = Stopwatch()..start();
      
      // Wait for payments to load
      await tester.pumpAndSettle();
      
      stopwatch.stop();
      
      print('Payments List Load Time: ${stopwatch.elapsedMilliseconds}ms');
      expect(stopwatch.elapsedMilliseconds, lessThan(1000)); // Should load in < 1 second
    });

    testWidgets('Animation Performance - Fade In', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      final stopwatch = Stopwatch()..start();
      
      // Trigger animation
      await tester.pump(const Duration(milliseconds: 500));
      
      stopwatch.stop();
      
      print('Fade In Animation Time: ${stopwatch.elapsedMilliseconds}ms');
      expect(stopwatch.elapsedMilliseconds, lessThan(600)); // Should complete in < 600ms
    });

    testWidgets('Animation Performance - Slide In', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      final stopwatch = Stopwatch()..start();
      
      // Trigger slide animation
      await tester.pump(const Duration(milliseconds: 500));
      
      stopwatch.stop();
      
      print('Slide In Animation Time: ${stopwatch.elapsedMilliseconds}ms');
      expect(stopwatch.elapsedMilliseconds, lessThan(600)); // Should complete in < 600ms
    });

    testWidgets('Complex Screen - University Detail', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Navigate to universities
      final universitiesTab = find.text('الجامعات');
      await tester.tap(universitiesTab);
      await tester.pumpAndSettle();

      // Tap on university
      final universityCard = find.text('جامعة القاهرة');
      if (universityCard.evaluate().isNotEmpty) {
        await tester.tap(universityCard);
        
        final stopwatch = Stopwatch()..start();
        await tester.pumpAndSettle();
        stopwatch.stop();
        
        print('University Detail Load Time: ${stopwatch.elapsedMilliseconds}ms');
        expect(stopwatch.elapsedMilliseconds, lessThan(2000)); // Should load in < 2 seconds
      }
    });

    testWidgets('Form Performance - Profile Completion', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Navigate to complete profile
      expect(find.text('أكمل بروفايلك'), findsOneWidget);

      final stopwatch = Stopwatch()..start();
      
      // Fill form
      final firstNameField = find.byKey(const Key('first_name'));
      await tester.enterText(firstNameField, 'Ahmed');
      await tester.pump();
      
      final fatherNameField = find.byKey(const Key('father_name'));
      await tester.enterText(fatherNameField, 'Mohamed');
      await tester.pump();
      
      final grandfatherNameField = find.byKey(const Key('grandfather_name'));
      await tester.enterText(grandfatherNameField, 'Ali');
      await tester.pump();
      
      final familyNameField = find.byKey(const Key('family_name'));
      await tester.enterText(familyNameField, 'Hassan');
      await tester.pump();
      
      stopwatch.stop();
      
      print('Form Fill Time: ${stopwatch.elapsedMilliseconds}ms');
      expect(stopwatch.elapsedMilliseconds, lessThan(500)); // Should fill in < 500ms
    });

    testWidgets('Navigation Performance - Tab Switch', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      final stopwatch = Stopwatch()..start();
      
      // Switch tabs
      final universitiesTab = find.text('الجامعات');
      await tester.tap(universitiesTab);
      await tester.pumpAndSettle();
      
      stopwatch.stop();
      
      print('Tab Switch Time: ${stopwatch.elapsedMilliseconds}ms');
      expect(stopwatch.elapsedMilliseconds, lessThan(300)); // Should switch in < 300ms
    });

    testWidgets('Navigation Performance - Screen Push', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      final stopwatch = Stopwatch()..start();
      
      // Navigate to settings
      final drawerButton = find.byIcon(Icons.menu);
      await tester.tap(drawerButton);
      await tester.pumpAndSettle();
      
      final settingsOption = find.text('الإعدادات');
      await tester.tap(settingsOption);
      await tester.pumpAndSettle();
      
      stopwatch.stop();
      
      print('Screen Push Time: ${stopwatch.elapsedMilliseconds}ms');
      expect(stopwatch.elapsedMilliseconds, lessThan(500)); // Should push in < 500ms
    });
  });
}
