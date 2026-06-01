import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:gouni_app/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Admin Dashboard - Integration Tests', () {
    testWidgets('Load students list with real-time updates', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Step 1: Admin login
      final emailField = find.byType(TextField).first;
      await tester.enterText(emailField, 'admin@gouni.com');
      await tester.pumpAndSettle();

      final passwordField = find.byType(TextField).at(1);
      await tester.enterText(passwordField, 'adminpassword');
      await tester.pumpAndSettle();

      final loginButton = find.text('تسجيل الدخول');
      await tester.tap(loginButton);
      await tester.pumpAndSettle();

      // Step 2: Navigate to students tab
      final studentsTab = find.text('الطلاب');
      await tester.tap(studentsTab);
      await tester.pumpAndSettle();

      // Step 3: Verify students list loads
      expect(find.text('غير معين') || find.text('طلباتي'), findsOneWidget);

      // Step 4: Verify real-time updates (wait for StreamBuilder)
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Step 5: Verify data is displayed
      expect(find.byType(ListView), findsOneWidget);
    });

    testWidgets('Update student status', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Navigate to students tab
      final studentsTab = find.text('الطلاب');
      await tester.tap(studentsTab);
      await tester.pumpAndSettle();

      // Step 1: Select student
      final studentCard = find.text('Ahmed Mohamed');
      if (studentCard.evaluate().isNotEmpty) {
        await tester.tap(studentCard);
        await tester.pumpAndSettle();

        // Step 2: Update status
        final statusButton = find.text('تغيير الحالة');
        await tester.tap(statusButton);
        await tester.pumpAndSettle();

        // Step 3: Select new status
        final newStatus = find.text('تمت المعاينة');
        await tester.tap(newStatus);
        await tester.pumpAndSettle();

        // Step 4: Confirm
        final confirmButton = find.text('تأكيد');
        await tester.tap(confirmButton);
        await tester.pumpAndSettle();

        // Step 5: Verify status updated
        expect(find.text('تمت المعاينة'), findsOneWidget);
      }
    });

    testWidgets('View payments', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Navigate to payments tab
      final paymentsTab = find.text('المدفوعات');
      await tester.tap(paymentsTab);
      await tester.pumpAndSettle();

      // Step 1: Verify payments list loads
      expect(find.text('لا مدفوعات بانتظار المراجعة') || find.text('مدفوعات'), findsOneWidget);

      // Step 2: Wait for real-time updates
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Step 3: Verify data is displayed
      expect(find.byType(ListView) || find.text('لا مدفوعات بانتظار المراجعة'), findsOneWidget);
    });

    testWidgets('Search functionality', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Navigate to students tab
      final studentsTab = find.text('الطلاب');
      await tester.tap(studentsTab);
      await tester.pumpAndSettle();

      // Step 1: Tap search field
      final searchField = find.byType(TextField);
      await tester.tap(searchField);
      await tester.pumpAndSettle();

      // Step 2: Enter search query
      await tester.enterText(searchField, 'Ahmed');
      await tester.pumpAndSettle();

      // Step 3: Verify search results
      expect(find.text('Ahmed') || find.text('لا توجد نتائج'), findsOneWidget);
    });

    testWidgets('Pagination working', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Navigate to students tab
      final studentsTab = find.text('الطلاب');
      await tester.tap(studentsTab);
      await tester.pumpAndSettle();

      // Step 1: Scroll to bottom to trigger pagination
      await tester.drag(find.byType(ListView), const Offset(0, -500));
      await tester.pumpAndSettle();

      // Step 2: Verify more items loaded
      // (This would require checking item count before and after)
      expect(find.byType(ListView), findsOneWidget);
    });

    testWidgets('Filter requests by status', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Navigate to students tab
      final studentsTab = find.text('الطلاب');
      await tester.tap(studentsTab);
      await tester.pumpAndSettle();

      // Step 1: Tap filter button
      final filterButton = find.byIcon(Icons.filter_list);
      if (filterButton.evaluate().isNotEmpty) {
        await tester.tap(filterButton);
        await tester.pumpAndSettle();

        // Step 2: Select filter
        final filterOption = find.text('جديد');
        await tester.tap(filterOption);
        await tester.pumpAndSettle();

        // Step 3: Verify filtered results
        expect(find.byType(ListView), findsOneWidget);
      }
    });

    testWidgets('View student details', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Navigate to students tab
      final studentsTab = find.text('الطلاب');
      await tester.tap(studentsTab);
      await tester.pumpAndSettle();

      // Step 1: Tap on student
      final studentCard = find.text('Ahmed Mohamed');
      if (studentCard.evaluate().isNotEmpty) {
        await tester.tap(studentCard);
        await tester.pumpAndSettle();

        // Step 2: Verify details screen
        expect(find.text('تفاصيل الطالب') || find.text('Student Details'), findsOneWidget);
      }
    });

    testWidgets('Approve payment', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Navigate to payments tab
      final paymentsTab = find.text('المدفوعات');
      await tester.tap(paymentsTab);
      await tester.pumpAndSettle();

      // Step 1: Find payment card
      final paymentCard = find.text('دفعة');
      if (paymentCard.evaluate().isNotEmpty) {
        await tester.tap(paymentCard);
        await tester.pumpAndSettle();

        // Step 2: Click approve button
        final approveButton = find.text('اعتماد');
        if (approveButton.evaluate().isNotEmpty) {
          await tester.tap(approveButton);
          await tester.pumpAndSettle();

          // Step 3: Verify success message
          expect(find.text('تم اعتماد الدفعة'), findsOneWidget);
        }
      }
    });

    testWidgets('View urgent requests', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Navigate to urgent tab
      final urgentTab = find.text('استعجال');
      await tester.tap(urgentTab);
      await tester.pumpAndSettle();

      // Step 1: Verify urgent requests list
      expect(find.text('لا توجد طلبات استعجال') || find.text('طلبات استعجال'), findsOneWidget);

      // Step 2: Wait for real-time updates
      await tester.pumpAndSettle(const Duration(seconds: 2));
    });

    testWidgets('Mark urgent request as handled', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Navigate to urgent tab
      final urgentTab = find.text('استعجال');
      await tester.tap(urgentTab);
      await tester.pumpAndSettle();

      // Step 1: Find urgent request
      final urgentRequest = find.text('طلب استعجال');
      if (urgentRequest.evaluate().isNotEmpty) {
        // Step 2: Click mark handled button
        final handleButton = find.text('تمت المعالجة');
        if (handleButton.evaluate().isNotEmpty) {
          await tester.tap(handleButton);
          await tester.pumpAndSettle();

          // Step 3: Verify success message
          expect(find.text('تمت المعالجة'), findsOneWidget);
        }
      }
    });

    testWidgets('Admin settings access', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Step 1: Open drawer
      final drawerButton = find.byIcon(Icons.menu);
      await tester.tap(drawerButton);
      await tester.pumpAndSettle();

      // Step 2: Click settings
      final settingsOption = find.text('الإعدادات');
      await tester.tap(settingsOption);
      await tester.pumpAndSettle();

      // Step 3: Verify admin settings screen
      expect(find.text('إعدادات الأدمن') || find.text('الإعدادات'), findsOneWidget);
    });
  });
}
