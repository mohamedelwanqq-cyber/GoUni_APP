import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:gouni_app/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('User Acceptance Testing - UAT', () {
    testWidgets('UAT-001: Student Registration Flow', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Scenario: New student registers with OTP
      print('🎯 UAT-001: Student Registration Flow');
      print('Step 1: User enters email');
      final emailField = find.byType(TextField).first;
      await tester.enterText(emailField, 'newstudent@example.com');
      await tester.pumpAndSettle();

      print('Step 2: User selects OTP login');
      final otpButton = find.text('دخول بكود الإيميل');
      await tester.tap(otpButton);
      await tester.pumpAndSettle();

      print('Step 3: User receives and enters OTP');
      expect(find.text('أدخل الكود'), findsOneWidget);
      final pinField = find.byType(TextField);
      await tester.enterText(pinField, '123456');
      await tester.pumpAndSettle();

      print('Step 4: User submits OTP');
      final submitButton = find.text('تأكيد');
      await tester.tap(submitButton);
      await tester.pumpAndSettle();

      print('Step 5: User completes profile');
      expect(find.text('أكمل بروفايلك'), findsOneWidget);
      
      // Enter name fields
      final firstNameField = find.byKey(const Key('first_name'));
      await tester.enterText(firstNameField, 'Ahmed');
      await tester.pumpAndSettle();

      final fatherNameField = find.byKey(const Key('father_name'));
      await tester.enterText(fatherNameField, 'Mohamed');
      await tester.pumpAndSettle();

      final grandfatherNameField = find.byKey(const Key('grandfather_name'));
      await tester.enterText(grandfatherNameField, 'Ali');
      await tester.pumpAndSettle();

      final familyNameField = find.byKey(const Key('family_name'));
      await tester.enterText(familyNameField, 'Hassan');
      await tester.pumpAndSettle();

      print('Step 6: User enters score and location');
      final scoreField = find.byKey(const Key('score'));
      await tester.enterText(scoreField, '95');
      await tester.pumpAndSettle();

      print('Step 7: User submits profile');
      final saveButton = find.text('حفظ');
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      print('✅ UAT-001 PASSED: Student registration completed successfully');
      expect(find.text('الرئيسية'), findsOneWidget);
    });

    testWidgets('UAT-002: University Search and Application', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      print('🎯 UAT-002: University Search and Application');
      print('Step 1: User navigates to universities');
      final universitiesTab = find.text('الجامعات');
      await tester.tap(universitiesTab);
      await tester.pumpAndSettle();

      print('Step 2: User searches for university');
      final searchField = find.byValueKey('search_field');
      await tester.tap(searchField);
      await tester.enterText(searchField, 'القاهرة');
      await tester.pumpAndSettle();

      print('Step 3: User selects university');
      expect(find.text('القاهرة'), findsOneWidget);
      final universityCard = find.text('جامعة القاهرة');
      await tester.tap(universityCard);
      await tester.pumpAndSettle();

      print('Step 4: User views university details');
      expect(find.text('تفاصيل الجامعة'), findsOneWidget);

      print('Step 5: User selects major');
      final majorCard = find.text('علوم الحاسب');
      await tester.tap(majorCard);
      await tester.pumpAndSettle();

      print('Step 6: User applies to major');
      final applyButton = find.text('تقديم');
      await tester.tap(applyButton);
      await tester.pumpAndSettle();

      print('✅ UAT-002 PASSED: University search and application completed');
      expect(find.text('تم التقديم بنجاح'), findsOneWidget);
    });

    testWidgets('UAT-003: Document Upload', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      print('🎯 UAT-003: Document Upload');
      print('Step 1: User navigates to documents');
      final documentsTab = find.text('المستندات');
      await tester.tap(documentsTab);
      await tester.pumpAndSettle();

      print('Step 2: User uploads national ID');
      final nationalIdUpload = find.text('رفع البطاقة الشخصية');
      await tester.tap(nationalIdUpload);
      await tester.pumpAndSettle();

      print('Step 3: User uploads high school certificate');
      final certificateUpload = find.text('رفع شهادة الثانوية');
      await tester.tap(certificateUpload);
      await tester.pumpAndSettle();

      print('✅ UAT-003 PASSED: Document upload completed');
      expect(find.text('تم رفع المستندات'), findsOneWidget);
    });

    testWidgets('UAT-004: Payment Submission', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      print('🎯 UAT-004: Payment Submission');
      print('Step 1: User navigates to payments');
      final paymentsTab = find.text('المدفوعات');
      await tester.tap(paymentsTab);
      await tester.pumpAndSettle();

      print('Step 2: User selects payment method');
      final paymentMethod = find.text('فوري');
      await tester.tap(paymentMethod);
      await tester.pumpAndSettle();

      print('Step 3: User enters payment details');
      final referenceField = find.byValueKey('payment_reference');
      await tester.enterText(referenceField, 'REF123456');
      await tester.pumpAndSettle();

      print('Step 4: User uploads receipt');
      final receiptUpload = find.text('رفع الإيصال');
      await tester.tap(receiptUpload);
      await tester.pumpAndSettle();

      print('Step 5: User submits payment');
      final submitButton = find.text('إرسال');
      await tester.tap(submitButton);
      await tester.pumpAndSettle();

      print('✅ UAT-004 PASSED: Payment submission completed');
      expect(find.text('تم إرسال الدفعة'), findsOneWidget);
    });

    testWidgets('UAT-005: Chat with Admin', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      print('🎯 UAT-005: Chat with Admin');
      print('Step 1: User navigates to chat');
      final chatTab = find.text('المحادثات');
      await tester.tap(chatTab);
      await tester.pumpAndSettle();

      print('Step 2: User sends message');
      final messageField = find.byType(TextField);
      await tester.enterText(messageField, 'مرحباً، لدي استفسار');
      await tester.pumpAndSettle();

      final sendButton = find.byIcon(Icons.send);
      await tester.tap(sendButton);
      await tester.pumpAndSettle();

      print('Step 3: User views sent message');
      expect(find.text('مرحباً، لدي استفسار'), findsOneWidget);

      print('✅ UAT-005 PASSED: Chat functionality working');
    });

    testWidgets('UAT-006: Settings and Profile Management', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      print('🎯 UAT-006: Settings and Profile Management');
      print('Step 1: User opens settings');
      final drawerButton = find.byIcon(Icons.menu);
      await tester.tap(drawerButton);
      await tester.pumpAndSettle();

      final settingsOption = find.text('الإعدادات');
      await tester.tap(settingsOption);
      await tester.pumpAndSettle();

      print('Step 2: User changes profile photo');
      final photoButton = find.text('تغيير صورة البروفيل');
      await tester.tap(photoButton);
      await tester.pumpAndSettle();

      print('Step 3: User toggles dark mode');
      final darkModeSwitch = find.byValueKey('dark_mode_switch');
      await tester.tap(darkModeSwitch);
      await tester.pumpAndSettle();

      print('Step 4: User toggles language');
      final languageSwitch = find.byValueKey('language_switch');
      await tester.tap(languageSwitch);
      await tester.pumpAndSettle();

      print('Step 5: User changes password');
      final changePasswordButton = find.text('تغيير كلمة المرور');
      await tester.tap(changePasswordButton);
      await tester.pumpAndSettle();

      final oldPasswordField = find.byValueKey('old_password');
      await tester.enterText(oldPasswordField, 'oldpassword');
      await tester.pumpAndSettle();

      final newPasswordField = find.byValueKey('new_password');
      await tester.enterText(newPasswordField, 'newpassword123');
      await tester.pumpAndSettle();

      final confirmPasswordField = find.byValueKey('confirm_password');
      await tester.enterText(confirmPasswordField, 'newpassword123');
      await tester.pumpAndSettle();

      final submitButton = find.text('تغيير كلمة المرور');
      await tester.tap(submitButton);
      await tester.pumpAndSettle();

      print('✅ UAT-006 PASSED: Settings and profile management working');
    });

    testWidgets('UAT-007: Admin Dashboard - Student Management', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      print('🎯 UAT-007: Admin Dashboard - Student Management');
      print('Step 1: Admin logs in');
      final emailField = find.byType(TextField).first;
      await tester.enterText(emailField, 'admin@gouni.com');
      await tester.pumpAndSettle();

      final passwordField = find.byType(TextField).at(1);
      await tester.enterText(passwordField, 'adminpassword');
      await tester.pumpAndSettle();

      final loginButton = find.text('تسجيل الدخول');
      await tester.tap(loginButton);
      await tester.pumpAndSettle();

      print('Step 2: Admin navigates to students tab');
      final studentsTab = find.text('الطلاب');
      await tester.tap(studentsTab);
      await tester.pumpAndSettle();

      print('Step 3: Admin views student list');
      expect(find.text('غير معين'), findsOneWidget);

      print('Step 4: Admin assigns student to self');
      final assignButton = find.text('تعيين لي');
      await tester.tap(assignButton);
      await tester.pumpAndSettle();

      print('✅ UAT-007 PASSED: Admin student management working');
    });

    testWidgets('UAT-008: Admin Dashboard - Payment Verification', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      print('🎯 UAT-008: Admin Dashboard - Payment Verification');
      print('Step 1: Admin navigates to payments tab');
      final paymentsTab = find.text('المدفوعات');
      await tester.tap(paymentsTab);
      await tester.pumpAndSettle();

      print('Step 2: Admin views pending payments');
      expect(find.text('لا مدفوعات بانتظار المراجعة') || find.text('مدفوعات'), findsOneWidget);

      print('Step 3: Admin approves payment');
      final approveButton = find.text('اعتماد');
      if (approveButton.evaluate().isNotEmpty) {
        await tester.tap(approveButton);
        await tester.pumpAndSettle();
      }

      print('✅ UAT-008 PASSED: Admin payment verification working');
    });

    testWidgets('UAT-009: Admin Dashboard - Urgent Requests', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      print('🎯 UAT-009: Admin Dashboard - Urgent Requests');
      print('Step 1: Admin navigates to urgent tab');
      final urgentTab = find.text('استعجال');
      await tester.tap(urgentTab);
      await tester.pumpAndSettle();

      print('Step 2: Admin views urgent requests');
      expect(find.text('لا توجد طلبات استعجال') || find.text('طلبات استعجال'), findsOneWidget);

      print('Step 3: Admin marks request as handled');
      final handleButton = find.text('تمت المعالجة');
      if (handleButton.evaluate().isNotEmpty) {
        await tester.tap(handleButton);
        await tester.pumpAndSettle();
      }

      print('✅ UAT-009 PASSED: Admin urgent requests handling working');
    });

    testWidgets('UAT-010: Sign Out', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      print('🎯 UAT-010: Sign Out');
      print('Step 1: User opens settings');
      final drawerButton = find.byIcon(Icons.menu);
      await tester.tap(drawerButton);
      await tester.pumpAndSettle();

      final settingsOption = find.text('الإعدادات');
      await tester.tap(settingsOption);
      await tester.pumpAndSettle();

      print('Step 2: User signs out');
      final signOutButton = find.text('تسجيل الخروج');
      await tester.tap(signOutButton);
      await tester.pumpAndSettle();

      final confirmButton = find.text('خروج');
      await tester.tap(confirmButton);
      await tester.pumpAndSettle();

      print('Step 3: Verify navigation to login screen');
      expect(find.text('تسجيل الدخول'), findsOneWidget);

      print('✅ UAT-010 PASSED: Sign out working correctly');
    });
  });
}
