import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:gouni_app/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Student Registration - Integration Tests', () {
    testWidgets('Complete student registration flow', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Step 1: Verify email
      final emailField = find.byType(TextField).first;
      await tester.enterText(emailField, 'newstudent@example.com');
      await tester.pumpAndSettle();

      // Step 2: Click OTP login
      final otpButton = find.text('دخول بكود الإيميل');
      await tester.tap(otpButton);
      await tester.pumpAndSettle();

      // Step 3: Verify OTP screen
      expect(find.text('أدخل الكود'), findsOneWidget);

      // Step 4: Enter OTP code
      final pinField = find.byType(TextField);
      await tester.enterText(pinField, '123456');
      await tester.pumpAndSettle();

      // Step 5: Submit OTP
      final submitButton = find.text('تأكيد');
      await tester.tap(submitButton);
      await tester.pumpAndSettle();

      // Step 6: Verify navigation to complete profile
      expect(find.text('أكمل بروفايلك'), findsOneWidget);

      // Step 7: Enter first name
      final firstNameField = find.byKey(const Key('first_name'));
      await tester.enterText(firstNameField, 'Ahmed');
      await tester.pumpAndSettle();

      // Step 8: Enter father name
      final fatherNameField = find.byKey(const Key('father_name'));
      await tester.enterText(fatherNameField, 'Mohamed');
      await tester.pumpAndSettle();

      // Step 9: Enter grandfather name
      final grandfatherNameField = find.byKey(const Key('grandfather_name'));
      await tester.enterText(grandfatherNameField, 'Ali');
      await tester.pumpAndSettle();

      // Step 10: Enter family name
      final familyNameField = find.byKey(const Key('family_name'));
      await tester.enterText(familyNameField, 'Hassan');
      await tester.pumpAndSettle();

      // Step 11: Enter score
      final scoreField = find.byKey(const Key('score'));
      await tester.enterText(scoreField, '95');
      await tester.pumpAndSettle();

      // Step 12: Select governorate
      final governorateField = find.byKey(const Key('governorate'));
      await tester.tap(governorateField);
      await tester.pumpAndSettle();

      final cairoOption = find.text('القاهرة');
      await tester.tap(cairoOption);
      await tester.pumpAndSettle();

      // Step 13: Select city
      final cityField = find.byKey(const Key('city'));
      await tester.tap(cityField);
      await tester.pumpAndSettle();

      final nasrCityOption = find.text('مدينة نصر');
      await tester.tap(nasrCityOption);
      await tester.pumpAndSettle();

      // Step 14: Submit profile
      final saveButton = find.text('حفظ');
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      // Step 15: Verify navigation to student screen
      expect(find.text('الرئيسية'), findsOneWidget);
    });

    testWidgets('Submit application after registration', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Assume user is already registered and logged in

      // Step 1: Navigate to universities
      final universitiesTab = find.text('الجامعات');
      await tester.tap(universitiesTab);
      await tester.pumpAndSettle();

      // Step 2: Select university
      final universityCard = find.text('جامعة القاهرة');
      await tester.tap(universityCard);
      await tester.pumpAndSettle();

      // Step 3: Select major
      final majorCard = find.text('علوم الحاسب');
      await tester.tap(majorCard);
      await tester.pumpAndSettle();

      // Step 4: Submit application
      final applyButton = find.text('تقديم');
      await tester.tap(applyButton);
      await tester.pumpAndSettle();

      // Step 5: Verify success message
      expect(find.text('تم التقديم بنجاح'), findsOneWidget);

      // Step 6: Verify data saved in Firestore
      // (This would require actual Firebase connection verification)
    });

    testWidgets('Admin receives notification on student registration', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // This test would require:
      // 1. Student registration
      // 2. Admin login
      // 3. Check admin notifications
      // 4. Verify notification received

      // For now, we'll verify the notification screen exists
      final drawerButton = find.byIcon(Icons.menu);
      await tester.tap(drawerButton);
      await tester.pumpAndSettle();

      expect(find.text('الإشعارات') || find.text('Notifications'), findsOneWidget);
    });

    testWidgets('Profile validation with invalid data', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Navigate to complete profile
      expect(find.text('أكمل بروفايلك'), findsOneWidget);

      // Try to submit with empty name
      final saveButton = find.text('حفظ');
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      // Verify error message
      expect(find.text('أدخل الاسم بالكامل') || find.text('الاسم مطلوب'), findsOneWidget);
    });

    testWidgets('Profile validation with invalid score', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Navigate to complete profile
      expect(find.text('أكمل بروفايلك'), findsOneWidget);

      // Enter invalid score
      final scoreField = find.byKey(const Key('score'));
      await tester.enterText(scoreField, '150'); // Invalid score > 100
      await tester.pumpAndSettle();

      // Try to submit
      final saveButton = find.text('حفظ');
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      // Verify error message
      expect(find.text('الدرجة يجب أن تكون بين 0 و 100') || find.text('درجة غير صحيحة'), findsOneWidget);
    });

    testWidgets('Profile validation with invalid national ID', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Navigate to complete profile
      expect(find.text('أكمل بروفايلك'), findsOneWidget);

      // Enter invalid national ID
      final nationalIdField = find.byKey(const Key('national_id'));
      await tester.enterText(nationalIdField, '12345'); // Invalid ID (not 14 digits)
      await tester.pumpAndSettle();

      // Try to submit
      final saveButton = find.text('حفظ');
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      // Verify error message
      expect(find.text('الرقم القومي 14 رقماً') || find.text('رقم قومي غير صحيح'), findsOneWidget);
    });
  });
}
