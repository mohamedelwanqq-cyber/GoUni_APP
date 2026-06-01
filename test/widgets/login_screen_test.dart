import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:gouni_app/features/auth/login_screen.dart';

@GenerateMocks([FirebaseAuth])
import 'login_screen_test.mocks.dart';

void main() {
  group('LoginScreen - Widget Tests', () {
    testWidgets('should display email input field', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: LoginScreen(),
        ),
      );

      expect(find.byType(TextField), findsWidgets);
      expect(find.text('البريد الإلكتروني'), findsOneWidget);
    });

    testWidgets('should display password input field', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: LoginScreen(),
        ),
      );

      expect(find.byType(TextField), findsWidgets);
      expect(find.text('كلمة المرور'), findsOneWidget);
    });

    testWidgets('should display login button', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: LoginScreen(),
        ),
      );

      expect(find.text('تسجيل الدخول'), findsOneWidget);
    });

    testWidgets('should display OTP login option', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: LoginScreen(),
        ),
      );

      expect(find.text('دخول بكود الإيميل'), findsOneWidget);
    });

    testWidgets('should validate empty email', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: LoginScreen(),
        ),
      );

      final loginButton = find.text('تسجيل الدخول');
      await tester.tap(loginButton);
      await tester.pump();

      expect(find.text('أدخل البريد الإلكتروني'), findsOneWidget);
    });

    testWidgets('should validate empty password', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: LoginScreen(),
        ),
      );

      final emailField = find.byType(TextField).first;
      await tester.enterText(emailField, 'test@example.com');
      
      final loginButton = find.text('تسجيل الدخول');
      await tester.tap(loginButton);
      await tester.pump();

      expect(find.text('أدخل كلمة المرور'), findsOneWidget);
    });

    testWidgets('should show loading indicator during login', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: LoginScreen(),
        ),
      );

      final emailField = find.byType(TextField).first;
      await tester.enterText(emailField, 'test@example.com');
      
      final passwordField = find.byType(TextField).at(1);
      await tester.enterText(passwordField, 'password123');
      
      final loginButton = find.text('تسجيل الدخول');
      await tester.tap(loginButton);
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('should toggle between password and OTP login', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: LoginScreen(),
        ),
      );

      final otpButton = find.text('دخول بكود الإيميل');
      await tester.tap(otpButton);
      await tester.pump();

      expect(find.text('أدخل البريد الإلكتروني'), findsOneWidget);
    });

    testWidgets('should display forgot password link', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: LoginScreen(),
        ),
      );

      expect(find.text('نسيت كلمة المرور؟'), findsOneWidget);
    });

    testWidgets('should handle Arabic text correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: LoginScreen(),
        ),
      );

      expect(find.text('تسجيل الدخول'), findsOneWidget);
      expect(find.text('البريد الإلكتروني'), findsOneWidget);
      expect(find.text('كلمة المرور'), findsOneWidget);
    });
  });
}
