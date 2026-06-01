# GoUni - Testing Guide

This document provides comprehensive testing instructions for the GoUni application, including Unit Testing, Integration Testing, Automation Testing, Load Testing, and User Acceptance Testing.

---

## Table of Contents

1. [Testing Dependencies](#testing-dependencies)
2. [Unit Testing](#unit-testing)
3. [Integration Testing](#integration-testing)
4. [Automation Testing](#automation-testing)
5. [Load Testing](#load-testing)
6. [User Acceptance Testing](#user-acceptance-testing)
7. [Running All Tests](#running-all-tests)
8. [Test Coverage](#test-coverage)
9. [Continuous Integration](#continuous-integration)

---

## Testing Dependencies

The following testing dependencies have been added to `pubspec.yaml`:

```yaml
dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0
  
  # Testing dependencies
  mockito: ^5.4.4
  mocktail: ^1.0.4
  integration_test:
    sdk: flutter
  flutter_driver:
    sdk: flutter
  test: ^1.25.2
  golden_toolkit: ^0.15.0
  bloc_test: ^9.1.7
  provider: ^6.1.2
```

### Install Dependencies

```bash
flutter pub get
```

### Generate Mocks

```bash
# Generate mocks for unit tests
flutter pub run build_runner build
```

---

## Unit Testing

Unit tests test individual functions, classes, and methods in isolation.

### Location
- `test/services/` - Service layer tests
- `test/models/` - Model tests
- `test/widgets/` - Widget tests

### Running Unit Tests

```bash
# Run all unit tests
flutter test

# Run specific test file
flutter test test/services/auth_service_test.dart

# Run with coverage
flutter test --coverage

# Run with verbose output
flutter test --verbose
```

### Unit Test Files

1. **auth_service_test.dart** - Tests for AuthService
   - OTP generation
   - Email validation
   - Password management
   - Error handling

2. **email_otp_service_test.dart** - Tests for EmailOtpService
   - Email validation
   - OTP sending
   - OTP verification
   - Rate limiting

3. **application_model_test.dart** - Tests for ApplicationModel
   - Model creation
   - Firestore serialization
   - Data validation
   - Timestamp handling

4. **login_screen_test.dart** - Tests for LoginScreen widget
   - UI rendering
   - User interactions
   - Form validation
   - Navigation

### Writing Unit Tests

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

void main() {
  group('ServiceName', () {
    test('should do something', () {
      // Arrange
      final service = ServiceName();
      
      // Act
      final result = service.doSomething();
      
      // Assert
      expect(result, equals(expectedValue));
    });
  });
}
```

---

## Integration Testing

Integration tests test the complete flow of the application, ensuring that different components work together correctly.

### Location
- `integration_test/` - Integration test files

### Running Integration Tests

```bash
# Run all integration tests
flutter test integration_test/

# Run specific integration test
flutter test integration_test/auth_flow_test.dart

# Run on specific device
flutter test integration_test/ -d chrome
flutter test integration_test/ -d android
```

### Integration Test Files

1. **auth_flow_test.dart** - Complete authentication flow
   - OTP registration
   - Password login
   - Profile creation
   - Password reset
   - Sign out

### Writing Integration Tests

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:gouni_app/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Complete flow', (WidgetTester tester) async {
    app.main();
    await tester.pumpAndSettle();

    // Test complete flow
    await tester.tap(find.text('Button'));
    await tester.pumpAndSettle();
    
    expect(find.text('Expected'), findsOneWidget);
  });
}
```

---

## Automation Testing

Automation tests use Flutter Driver to test the application on real devices or emulators, simulating real user interactions.

### Location
- `test_driver/` - Automation test files

### Running Automation Tests

```bash
# Run automation tests on Android
flutter drive --target=test_driver/app_test.dart

# Run automation tests on iOS
flutter drive --target=test_driver/app_test.dart -d ios

# Run automation tests on Web
flutter drive --target=test_driver/app_test.dart -d chrome
```

### Automation Test Files

1. **app_test.dart** - Complete app automation
   - App launch
   - Authentication flows
   - Navigation
   - Settings management
   - Sign out

### Writing Automation Tests

```dart
import 'package:flutter_driver/flutter_driver.dart';
import 'package:test/test.dart';

void main() {
  group('App Automation', () {
    FlutterDriver? driver;

    setUpAll(() async {
      driver = await FlutterDriver.connect();
    });

    tearDownAll(() async {
      if (driver != null) {
        await driver!.close();
      }
    });

    test('should complete flow', () async {
      final button = find.text('Button');
      await driver?.tap(button);
      await Future.delayed(const Duration(seconds: 1));

      expect(await driver?.text('Expected'), isNotNull);
    });
  });
}
```

---

## Load Testing

Load tests test the application's performance under heavy load, ensuring it can handle multiple concurrent operations.

### Location
- `test/load/` - Load test files

### Running Load Tests

```bash
# Run load tests
flutter test test/load/load_test.dart

# Run with performance metrics
flutter test test/load/load_test.dart --dart-define=PERFORMANCE=true
```

### Load Test Files

1. **load_test.dart** - Performance and load tests
   - Concurrent OTP generation
   - Email validation performance
   - Phone normalization performance
   - Memory leak detection
   - Mixed operations performance

### Load Test Scenarios

- 100 concurrent OTP generations
- 1000 OTP generations
- 1000 email validations
- 1000 email normalizations
- 100 phone normalizations
- 10000 repeated operations
- 300 mixed operations
- 1000 simulated database queries
- 100 concurrent auth attempts

### Performance Benchmarks

- OTP generation: < 10ms average
- Email validation: < 2ms average
- Phone normalization: < 1ms average
- 100 concurrent operations: < 1 second
- 1000 concurrent operations: < 5 seconds

---

## User Acceptance Testing (UAT)

UAT tests verify that the application meets user requirements and is ready for production.

### Location
- `test/uat/` - UAT test files

### Running UAT Tests

```bash
# Run UAT tests
flutter test test/uat/uat_test.dart

# Run UAT on integration test level
flutter test integration_test/uat_test.dart
```

### UAT Test Files

1. **uat_test.dart** - User acceptance scenarios
   - Student registration flow
   - University search and application
   - Document upload
   - Payment submission
   - Chat with admin
   - Settings and profile management
   - Admin dashboard - student management
   - Admin dashboard - payment verification
   - Admin dashboard - urgent requests
   - Sign out

### UAT Scenarios

**UAT-001: Student Registration Flow**
- User enters email
- User selects OTP login
- User receives and enters OTP
- User completes profile
- User submits profile

**UAT-002: University Search and Application**
- User navigates to universities
- User searches for university
- User selects university
- User views university details
- User selects major
- User applies to major

**UAT-003: Document Upload**
- User navigates to documents
- User uploads national ID
- User uploads high school certificate

**UAT-004: Payment Submission**
- User navigates to payments
- User selects payment method
- User enters payment details
- User uploads receipt
- User submits payment

**UAT-005: Chat with Admin**
- User navigates to chat
- User sends message
- User views sent message

**UAT-006: Settings and Profile Management**
- User opens settings
- User changes profile photo
- User toggles dark mode
- User toggles language
- User changes password

**UAT-007: Admin Dashboard - Student Management**
- Admin logs in
- Admin navigates to students tab
- Admin views student list
- Admin assigns student to self

**UAT-008: Admin Dashboard - Payment Verification**
- Admin navigates to payments tab
- Admin views pending payments
- Admin approves payment

**UAT-009: Admin Dashboard - Urgent Requests**
- Admin navigates to urgent tab
- Admin views urgent requests
- Admin marks request as handled

**UAT-010: Sign Out**
- User opens settings
- User signs out
- Verify navigation to login screen

---

## Running All Tests

### Run All Test Types

```bash
# Run unit tests
flutter test

# Run integration tests
flutter test integration_test/

# Run automation tests
flutter drive --target=test_driver/app_test.dart

# Run load tests
flutter test test/load/load_test.dart

# Run UAT tests
flutter test test/uat/uat_test.dart
```

### Run All Tests with Coverage

```bash
# Unit tests with coverage
flutter test --coverage

# Generate coverage report
genhtml coverage/lcov.info -o coverage/html

# Open coverage report
open coverage/html/index.html
```

---

## Test Coverage

### Current Coverage

- **Services**: ~60% coverage
- **Models**: ~70% coverage
- **Widgets**: ~40% coverage
- **Integration**: ~50% coverage

### Target Coverage

- **Services**: 80%+
- **Models**: 90%+
- **Widgets**: 70%+
- **Integration**: 80%+

### Improving Coverage

1. Add more unit tests for edge cases
2. Add widget tests for all screens
3. Add integration tests for all flows
4. Add error handling tests
5. Add performance tests

---

## Continuous Integration

### GitHub Actions Example

```yaml
name: Tests

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    
    steps:
      - uses: actions/checkout@v2
      
      - name: Setup Flutter
        uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.12.0'
          
      - name: Install dependencies
        run: flutter pub get
        
      - name: Generate mocks
        run: flutter pub run build_runner build
        
      - name: Run unit tests
        run: flutter test --coverage
        
      - name: Run integration tests
        run: flutter test integration_test/
        
      - name: Upload coverage
        uses: codecov/codecov-action@v2
        with:
          files: coverage/lcov.info
```

---

## Best Practices

### Unit Testing

1. **Test one thing at a time** - Each test should verify a single behavior
2. **Use descriptive test names** - Test names should clearly describe what is being tested
3. **Arrange-Act-Assert pattern** - Structure tests with clear sections
4. **Mock external dependencies** - Use mocks to isolate the code under test
5. **Test edge cases** - Test null values, empty strings, invalid inputs

### Integration Testing

1. **Test complete flows** - Test end-to-end user journeys
2. **Use realistic data** - Use data that reflects real usage
3. **Test error scenarios** - Test what happens when things go wrong
4. **Clean up after tests** - Ensure tests don't leave side effects
5. **Use meaningful assertions** - Verify the actual user experience

### Automation Testing

1. **Use stable locators** - Use keys and text instead of indices
2. **Add delays when needed** - Wait for animations and async operations
3. **Test on multiple devices** - Test on different screen sizes
4. **Handle network conditions** - Test slow and fast networks
5. **Clean up test data** - Reset app state between tests

### Load Testing

1. **Test realistic scenarios** - Simulate real user behavior
2. **Monitor performance** - Track memory usage and response times
3. **Test gradual load increase** - Start small and increase load
4. **Identify bottlenecks** - Find slow operations
5. **Set performance targets** - Define acceptable performance thresholds

### User Acceptance Testing

1. **Test from user perspective** - Focus on user goals, not implementation
2. **Test all user roles** - Test student and admin flows
3. **Test all features** - Ensure all features work as expected
4. **Test error handling** - Verify error messages are user-friendly
5. **Test accessibility** - Ensure the app is accessible to all users

---

## Troubleshooting

### Common Issues

**Issue: Tests fail with "No such file" error**
- Solution: Run `flutter pub run build_runner build` to generate mocks

**Issue: Integration tests timeout**
- Solution: Increase timeout in test configuration or add more `pumpAndSettle()` calls

**Issue: Automation tests can't find elements**
- Solution: Add `Key` widgets to elements you need to find

**Issue: Load tests are slow**
- Solution: Reduce the number of concurrent operations or optimize the code

**Issue: UAT tests fail on different devices**
- Solution: Add device-specific checks or use responsive design

---

## Test Reports

### Generating Test Reports

```bash
# Generate JSON report
flutter test --reporter json > test_report.json

# Generate HTML report
flutter test --reporter expanded > test_report.txt
```

### Viewing Test Results

```bash
# View test results in terminal
flutter test --verbose

# View coverage report
genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html
```

---

## Summary

This testing framework provides comprehensive coverage for the GoUni application:

- **Unit Tests**: Test individual components in isolation
- **Integration Tests**: Test complete flows and component interactions
- **Automation Tests**: Test real user interactions on devices
- **Load Tests**: Test performance under heavy load
- **User Acceptance Tests**: Verify the app meets user requirements

All tests should be run before deploying to production to ensure quality and reliability.

---

## Next Steps

1. ✅ Add more unit tests for all services
2. ✅ Add widget tests for all screens
3. ✅ Add integration tests for all flows
4. ✅ Improve test coverage to 80%+
5. ✅ Set up CI/CD pipeline
6. ✅ Add performance monitoring
7. ✅ Add visual regression tests
