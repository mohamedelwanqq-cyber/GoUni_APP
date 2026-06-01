import 'package:flutter_driver/flutter_driver.dart';
import 'package:test/test.dart';

void main() {
  group('GoUni App - Automation Tests', () {
    FlutterDriver? driver;

    setUpAll(() async {
      driver = await FlutterDriver.connect();
    });

    tearDownAll(() async {
      if (driver != null) {
        await driver!.close();
      }
    });

    test('should launch app and display login screen', () async {
      expect(await driver?.text('تسجيل الدخول'), isNotNull);
    });

    test('should complete OTP registration flow', () async {
      // Enter email
      final emailField = find.byValueKey('email_field');
      await driver?.tap(emailField);
      await driver?.enterText('test@example.com');

      // Click OTP login
      final otpButton = find.text('دخول بكود الإيميل');
      await driver?.tap(otpButton);
      await Future.delayed(const Duration(seconds: 1));

      // Verify OTP screen
      expect(await driver?.text('أدخل الكود'), isNotNull);

      // Enter OTP code
      final pinField = find.byValueKey('pin_field');
      await driver?.tap(pinField);
      await driver?.enterText('123456');

      // Submit OTP
      final submitButton = find.text('تأكيد');
      await driver?.tap(submitButton);
      await Future.delayed(const Duration(seconds: 2));

      // Verify navigation
      expect(
        await driver?.text('أكمل بروفايلك') ?? await driver?.text('الرئيسية'),
        isNotNull,
      );
    });

    test('should complete profile creation', () async {
      // Enter first name
      final firstNameField = find.byValueKey('first_name');
      await driver?.tap(firstNameField);
      await driver?.enterText('Ahmed');

      // Enter father name
      final fatherNameField = find.byValueKey('father_name');
      await driver?.tap(fatherNameField);
      await driver?.enterText('Mohamed');

      // Enter grandfather name
      final grandfatherNameField = find.byValueKey('grandfather_name');
      await driver?.tap(grandfatherNameField);
      await driver?.enterText('Ali');

      // Enter family name
      final familyNameField = find.byValueKey('family_name');
      await driver?.tap(familyNameField);
      await driver?.enterText('Hassan');

      // Enter score
      final scoreField = find.byValueKey('score');
      await driver?.tap(scoreField);
      await driver?.enterText('95');

      // Select governorate
      final governorateField = find.byValueKey('governorate');
      await driver?.tap(governorateField);
      await Future.delayed(const Duration(seconds: 1));

      final cairoOption = find.text('القاهرة');
      await driver?.tap(cairoOption);
      await Future.delayed(const Duration(seconds: 1));

      // Select city
      final cityField = find.byValueKey('city');
      await driver?.tap(cityField);
      await Future.delayed(const Duration(seconds: 1));

      final nasrCityOption = find.text('مدينة نصر');
      await driver?.tap(nasrCityOption);
      await Future.delayed(const Duration(seconds: 1));

      // Submit profile
      final submitButton = find.text('حفظ');
      await driver?.tap(submitButton);
      await Future.delayed(const Duration(seconds: 2));

      // Verify navigation
      expect(await driver?.text('الرئيسية'), isNotNull);
    });

    test('should navigate to universities screen', () async {
      // Open bottom navigation
      final universitiesTab = find.text('الجامعات');
      await driver?.tap(universitiesTab);
      await Future.delayed(const Duration(seconds: 1));

      // Verify universities screen
      expect(await driver?.text('الجامعات'), isNotNull);
    });

    test('should search for universities', () async {
      // Tap search field
      final searchField = find.byValueKey('search_field');
      await driver?.tap(searchField);
      await driver?.enterText('القاهرة');
      await Future.delayed(const Duration(seconds: 1));

      // Verify search results
      expect(await driver?.text('القاهرة'), isNotNull);
    });

    test('should navigate to documents screen', () async {
      // Open bottom navigation
      final documentsTab = find.text('المستندات');
      await driver?.tap(documentsTab);
      await Future.delayed(const Duration(seconds: 1));

      // Verify documents screen
      expect(await driver?.text('المستندات'), isNotNull);
    });

    test('should navigate to payments screen', () async {
      // Open bottom navigation
      final paymentsTab = find.text('المدفوعات');
      await driver?.tap(paymentsTab);
      await Future.delayed(const Duration(seconds: 1));

      // Verify payments screen
      expect(await driver?.text('المدفوعات'), isNotNull);
    });

    test('should navigate to chat screen', () async {
      // Open bottom navigation
      final chatTab = find.text('المحادثات');
      await driver?.tap(chatTab);
      await Future.delayed(const Duration(seconds: 1));

      // Verify chat screen
      expect(await driver?.text('المحادثات'), isNotNull);
    });

    test('should navigate to settings screen', () async {
      // Open drawer
      final drawerButton = find.byTooltip('Open navigation menu');
      await driver?.tap(drawerButton);
      await Future.delayed(const Duration(seconds: 1));

      // Click settings
      final settingsOption = find.text('الإعدادات');
      await driver?.tap(settingsOption);
      await Future.delayed(const Duration(seconds: 1));

      // Verify settings screen
      expect(await driver?.text('الإعدادات'), isNotNull);
    });

    test('should toggle dark mode', () async {
      // Navigate to settings
      final drawerButton = find.byTooltip('Open navigation menu');
      await driver?.tap(drawerButton);
      await Future.delayed(const Duration(seconds: 1));

      final settingsOption = find.text('الإعدادات');
      await driver?.tap(settingsOption);
      await Future.delayed(const Duration(seconds: 1));

      // Toggle dark mode
      final darkModeSwitch = find.byValueKey('dark_mode_switch');
      await driver?.tap(darkModeSwitch);
      await Future.delayed(const Duration(seconds: 1));

      // Verify toggle
      expect(await driver?.text('الوضع الداكن'), isNotNull);
    });

    test('should toggle language', () async {
      // Navigate to settings
      final drawerButton = find.byTooltip('Open navigation menu');
      await driver?.tap(drawerButton);
      await Future.delayed(const Duration(seconds: 1));

      final settingsOption = find.text('الإعدادات');
      await driver?.tap(settingsOption);
      await Future.delayed(const Duration(seconds: 1));

      // Toggle language
      final languageSwitch = find.byValueKey('language_switch');
      await driver?.tap(languageSwitch);
      await Future.delayed(const Duration(seconds: 1));

      // Verify toggle
      expect(await driver?.text('English') ?? await driver?.text('العربية'), isNotNull);
    });

    test('should sign out', () async {
      // Navigate to settings
      final drawerButton = find.byTooltip('Open navigation menu');
      await driver?.tap(drawerButton);
      await Future.delayed(const Duration(seconds: 1));

      final settingsOption = find.text('الإعدادات');
      await driver?.tap(settingsOption);
      await Future.delayed(const Duration(seconds: 1));

      // Click sign out
      final signOutButton = find.text('تسجيل الخروج');
      await driver?.tap(signOutButton);
      await Future.delayed(const Duration(seconds: 1));

      // Confirm sign out
      final confirmButton = find.text('خروج');
      await driver?.tap(confirmButton);
      await Future.delayed(const Duration(seconds: 2));

      // Verify navigation to login screen
      expect(await driver?.text('تسجيل الدخول'), isNotNull);
    });
  });
}
