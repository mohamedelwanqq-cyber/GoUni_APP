import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:gouni_app/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Authentication Flow - Integration Tests', () {
    testWidgets('Complete OTP Registration Flow', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Step 1: Navigate to login screen
      expect(find.text('تسجيل الدخول'), findsOneWidget);

      // Step 2: Enter email
      final emailField = find.byType(TextField).first;
      await tester.enterText(emailField, 'test@example.com');
      await tester.pumpAndSettle();

      // Step 3: Click OTP login
      final otpButton = find.text('دخول بكود الإيميل');
      await tester.tap(otpButton);
      await tester.pumpAndSettle();

      // Step 4: Verify OTP screen is displayed
      expect(find.text('أدخل الكود'), findsOneWidget);

      // Step 5: Enter OTP code
      final pinField = find.byType(TextField);
      await tester.enterText(pinField, '123456');
      await tester.pumpAndSettle();

      // Step 6: Submit OTP
      final submitButton = find.text('تأكيد');
      await tester.tap(submitButton);
      await tester.pumpAndSettle();

      // Step 7: Verify navigation to complete profile or student screen
      expect(
        find.text('أكمل بروفايلك') || find.text('الرئيسية'),
        findsOneWidget,
      );
    });

    testWidgets('Complete Password Login Flow', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Step 1: Enter email
      final emailField = find.byType(TextField).first;
      await tester.enterText(emailField, 'test@example.com');
      await tester.pumpAndSettle();

      // Step 2: Enter password
      final passwordField = find.byType(TextField).at(1);
      await tester.enterText(passwordField, 'password123');
      await tester.pumpAndSettle();

      // Step 3: Click login
      final loginButton = find.text('تسجيل الدخول');
      await tester.tap(loginButton);
      await tester.pumpAndSettle();

      // Step 4: Verify navigation to student screen
      expect(find.text('الرئيسية'), findsOneWidget);
    });

    testWidgets('Complete Profile Creation Flow', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Navigate to complete profile screen
      // (Assuming user is already authenticated)

      // Step 1: Enter first name
      final firstNameField = find.byKey(const Key('first_name'));
      await tester.enterText(firstNameField, 'Ahmed');
      await tester.pumpAndSettle();

      // Step 2: Enter father name
      final fatherNameField = find.byKey(const Key('father_name'));
      await tester.enterText(fatherNameField, 'Mohamed');
      await tester.pumpAndSettle();

      // Step 3: Enter grandfather name
      final grandfatherNameField = find.byKey(const Key('grandfather_name'));
      await tester.enterText(grandfatherNameField, 'Ali');
      await tester.pumpAndSettle();

      // Step 4: Enter family name
      final familyNameField = find.byKey(const Key('family_name'));
      await tester.enterText(familyNameField, 'Hassan');
      await tester.pumpAndSettle();

      // Step 5: Enter score
      final scoreField = find.byKey(const Key('score'));
      await tester.enterText(scoreField, '95');
      await tester.pumpAndSettle();

      // Step 6: Select governorate
      final governorateField = find.byKey(const Key('governorate'));
      await tester.tap(governorateField);
      await tester.pumpAndSettle();

      final cairoOption = find.text('القاهرة');
      await tester.tap(cairoOption);
      await tester.pumpAndSettle();

      // Step 7: Select city
      final cityField = find.byKey(const Key('city'));
      await tester.tap(cityField);
      await tester.pumpAndSettle();

      final nasrCityOption = find.text('مدينة نصر');
      await tester.tap(nasrCityOption);
      await tester.pumpAndSettle();

      // Step 8: Submit profile
      final submitButton = find.text('حفظ');
      await tester.tap(submitButton);
      await tester.pumpAndSettle();

      // Step 9: Verify navigation to student screen
      expect(find.text('الرئيسية'), findsOneWidget);
    });

    testWidgets('Password Reset Flow', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Step 1: Click forgot password
      final forgotPasswordLink = find.text('نسيت كلمة المرور؟');
      await tester.tap(forgotPasswordLink);
      await tester.pumpAndSettle();

      // Step 2: Enter email
      final emailField = find.byType(TextField);
      await tester.enterText(emailField, 'test@example.com');
      await tester.pumpAndSettle();

      // Step 3: Submit
      final submitButton = find.text('إرسال');
      await tester.tap(submitButton);
      await tester.pumpAndSettle();

      // Step 4: Verify success message
      expect(find.text('تم إرسال رابط إعادة تعيين كلمة المرور'), findsOneWidget);
    });

    testWidgets('Sign Out Flow', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Assume user is logged in

      // Step 1: Open drawer
      final drawerButton = find.byIcon(Icons.menu);
      await tester.tap(drawerButton);
      await tester.pumpAndSettle();

      // Step 2: Click settings
      final settingsOption = find.text('الإعدادات');
      await tester.tap(settingsOption);
      await tester.pumpAndSettle();

      // Step 3: Click sign out
      final signOutButton = find.text('تسجيل الخروج');
      await tester.tap(signOutButton);
      await tester.pumpAndSettle();

      // Step 4: Confirm sign out
      final confirmButton = find.text('خروج');
      await tester.tap(confirmButton);
      await tester.pumpAndSettle();

      // Step 5: Verify navigation to login screen
      expect(find.text('تسجيل الدخول'), findsOneWidget);
    });
  });
}
