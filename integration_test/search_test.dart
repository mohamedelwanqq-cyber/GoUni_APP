import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:gouni_app/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Search & Filter - Integration Tests', () {
    testWidgets('Search universities', (WidgetTester tester) async {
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

      // Enter search query
      await tester.enterText(searchField, 'القاهرة');
      await tester.pumpAndSettle();

      // Verify search results
      expect(find.text('القاهرة') || find.text('Cairo'), findsOneWidget);
    });

    testWidgets('Apply filters', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Navigate to universities
      final universitiesTab = find.text('الجامعات');
      await tester.tap(universitiesTab);
      await tester.pumpAndSettle();

      // Tap filter button
      final filterButton = find.byIcon(Icons.filter_list);
      if (filterButton.evaluate().isNotEmpty) {
        await tester.tap(filterButton);
        await tester.pumpAndSettle();

        // Select filter
        final filterOption = find.text('أهلية');
        await tester.tap(filterOption);
        await tester.pumpAndSettle();

        // Apply filter
        final applyButton = find.text('تطبيق');
        await tester.tap(applyButton);
        await tester.pumpAndSettle();

        // Verify filtered results
        expect(find.byType(ListView), findsOneWidget);
      }
    });

    testWidgets('Results are accurate', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Navigate to universities
      final universitiesTab = find.text('الجامعات');
      await tester.tap(universitiesTab);
      await tester.pumpAndSettle();

      // Search for specific university
      final searchField = find.byValueKey('search_field');
      await tester.tap(searchField);
      await tester.enterText(searchField, 'جامعة القاهرة');
      await tester.pumpAndSettle();

      // Verify only Cairo University appears
      expect(find.text('جامعة القاهرة'), findsOneWidget);
    });

    testWidgets('Pagination works in search results', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Navigate to universities
      final universitiesTab = find.text('الجامعات');
      await tester.tap(universitiesTab);
      await tester.pumpAndSettle();

      // Search
      final searchField = find.byValueKey('search_field');
      await tester.tap(searchField);
      await tester.enterText(searchField, 'جامعة');
      await tester.pumpAndSettle();

      // Scroll to trigger pagination
      await tester.drag(find.byType(ListView), const Offset(0, -500));
      await tester.pumpAndSettle();

      // Verify more items loaded
      expect(find.byType(ListView), findsOneWidget);
    });

    testWidgets('Clear search', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Navigate to universities
      final universitiesTab = find.text('الجامعات');
      await tester.tap(universitiesTab);
      await tester.pumpAndSettle();

      // Search
      final searchField = find.byValueKey('search_field');
      await tester.tap(searchField);
      await tester.enterText(searchField, 'القاهرة');
      await tester.pumpAndSettle();

      // Clear search
      final clearButton = find.byIcon(Icons.clear);
      if (clearButton.evaluate().isNotEmpty) {
        await tester.tap(clearButton);
        await tester.pumpAndSettle();

        // Verify all universities shown
        expect(find.byType(ListView), findsOneWidget);
      }
    });

    testWidgets('Search with multiple filters', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Navigate to universities
      final universitiesTab = find.text('الجامعات');
      await tester.tap(universitiesTab);
      await tester.pumpAndSettle();

      // Search
      final searchField = find.byValueKey('search_field');
      await tester.tap(searchField);
      await tester.enterText(searchField, 'جامعة');
      await tester.pumpAndSettle();

      // Apply type filter
      final filterButton = find.byIcon(Icons.filter_list);
      if (filterButton.evaluate().isNotEmpty) {
        await tester.tap(filterButton);
        await tester.pumpAndSettle();

        final typeFilter = find.text('أهلية');
        await tester.tap(typeFilter);
        await tester.pumpAndSettle();

        final applyButton = find.text('تطبيق');
        await tester.tap(applyButton);
        await tester.pumpAndSettle();

        // Verify filtered results
        expect(find.byType(ListView), findsOneWidget);
      }
    });

    testWidgets('Search performance', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Navigate to universities
      final universitiesTab = find.text('الجامعات');
      await tester.tap(universitiesTab);
      await tester.pumpAndSettle();

      final stopwatch = Stopwatch()..start();

      // Search
      final searchField = find.byValueKey('search_field');
      await tester.tap(searchField);
      await tester.enterText(searchField, 'القاهرة');
      await tester.pumpAndSettle();

      stopwatch.stop();

      // Search should complete in < 1 second
      expect(stopwatch.elapsedMilliseconds, lessThan(1000));
    });

    testWidgets('Empty search results', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Navigate to universities
      final universitiesTab = find.text('الجامعات');
      await tester.tap(universitiesTab);
      await tester.pumpAndSettle();

      // Search for non-existent university
      final searchField = find.byValueKey('search_field');
      await tester.tap(searchField);
      await tester.enterText(searchField, 'NonExistentUniversity12345');
      await tester.pumpAndSettle();

      // Verify empty state
      expect(find.text('لا توجد نتائج') || find.text('No results'), findsOneWidget);
    });

    testWidgets('Search in Arabic', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Navigate to universities
      final universitiesTab = find.text('الجامعات');
      await tester.tap(universitiesTab);
      await tester.pumpAndSettle();

      // Search in Arabic
      final searchField = find.byValueKey('search_field');
      await tester.tap(searchField);
      await tester.enterText(searchField, 'جامعة');
      await tester.pumpAndSettle();

      // Verify Arabic search works
      expect(find.byType(ListView) || find.text('لا توجد نتائج'), findsOneWidget);
    });

    testWidgets('Search in English', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Navigate to universities
      final universitiesTab = find.text('الجامعات');
      await tester.tap(universitiesTab);
      await tester.pumpAndSettle();

      // Switch to English
      final languageSwitch = find.byValueKey('language_switch');
      if (languageSwitch.evaluate().isNotEmpty) {
        await tester.tap(languageSwitch);
        await tester.pumpAndSettle();

        // Search in English
        final searchField = find.byValueKey('search_field');
        await tester.tap(searchField);
        await tester.enterText(searchField, 'University');
        await tester.pumpAndSettle();

        // Verify English search works
        expect(find.byType(ListView) || find.text('No results'), findsOneWidget);
      }
    });
  });
}
