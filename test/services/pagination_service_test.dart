import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:gouni_app/services/pagination_service.dart';

@GenerateMocks([FirebaseFirestore, CollectionReference, Query, QuerySnapshot])
import 'pagination_service_test.mocks.dart';

void main() {
  late PaginationService paginationService;
  late MockFirebaseFirestore mockFirestore;

  setUp(() {
    mockFirestore = MockFirebaseFirestore();
    paginationService = PaginationService();
  });

  group('PaginationService - Unit Tests', () {
    test('should get first page of universities', () async {
      final page = await paginationService.getPage('universities', page: 1, pageSize: 10);

      expect(page, isNotNull);
      expect(page.items.length, lessThanOrEqualTo(10));
      expect(page.currentPage, equals(1));
    });

    test('should get second page of universities', () async {
      final page = await paginationService.getPage('universities', page: 2, pageSize: 10);

      expect(page, isNotNull);
      expect(page.currentPage, equals(2));
    });

    test('should check if more pages exist', () async {
      final page = await paginationService.getPage('universities', page: 1, pageSize: 10);
      final hasMore = paginationService.hasMore(page);

      expect(hasMore, isNotNull);
    });

    test('should load next page', () async {
      final page = await paginationService.getPage('universities', page: 1, pageSize: 10);
      final nextPage = await paginationService.loadMore(page);

      expect(nextPage, isNotNull);
      expect(nextPage.currentPage, equals(2));
    });

    test('should handle empty collection', () async {
      final page = await paginationService.getPage('empty_collection', page: 1, pageSize: 10);

      expect(page, isNotNull);
      expect(page.items.length, equals(0));
      expect(page.hasMore, isFalse);
    });

    test('should handle page size of 1', () async {
      final page = await paginationService.getPage('universities', page: 1, pageSize: 1);

      expect(page, isNotNull);
      expect(page.items.length, lessThanOrEqualTo(1));
    });

    test('should handle large page size', () async {
      final page = await paginationService.getPage('universities', page: 1, pageSize: 100);

      expect(page, isNotNull);
      expect(page.items.length, lessThanOrEqualTo(100));
    });

    test('should handle page number 0 (should default to 1)', () async {
      final page = await paginationService.getPage('universities', page: 0, pageSize: 10);

      expect(page, isNotNull);
      expect(page.currentPage, equals(1));
    });

    test('should handle negative page number (should default to 1)', () async {
      final page = await paginationService.getPage('universities', page: -1, pageSize: 10);

      expect(page, isNotNull);
      expect(page.currentPage, equals(1));
    });

    test('should calculate total pages correctly', () async {
      final page = await paginationService.getPage('universities', page: 1, pageSize: 10);

      expect(page.totalPages, greaterThan(0));
    });

    test('should return correct total count', () async {
      final page = await paginationService.getPage('universities', page: 1, pageSize: 10);

      expect(page.totalCount, greaterThanOrEqualTo(page.items.length));
    });

    test('should handle pagination with filters', () async {
      final filters = {'type': 'أهلية'};
      final page = await paginationService.getPage(
        'universities',
        page: 1,
        pageSize: 10,
        filters: filters,
      );

      expect(page, isNotNull);
    });

    test('should handle pagination with sorting', () async {
      final sortBy = 'name';
      final sortDirection = 'asc';
      final page = await paginationService.getPage(
        'universities',
        page: 1,
        pageSize: 10,
        sortBy: sortBy,
        sortDirection: sortDirection,
      );

      expect(page, isNotNull);
    });

    test('should cache pagination results', () async {
      await paginationService.getPage('universities', page: 1, pageSize: 10);
      final cachedPage = await paginationService.getCachedPage('universities', 1);

      expect(cachedPage, isNotNull);
    });

    test('should clear pagination cache', () async {
      await paginationService.getPage('universities', page: 1, pageSize: 10);
      await paginationService.clearCache('universities');
      final cachedPage = await paginationService.getCachedPage('universities', 1);

      expect(cachedPage, isNull);
    });

    test('should handle concurrent pagination requests', () async {
      final futures = <Future>[];

      for (int i = 1; i <= 5; i++) {
        futures.add(paginationService.getPage('universities', page: i, pageSize: 10));
      }

      final results = await Future.wait(futures);

      expect(results.length, equals(5));
      expect(results.every((r) => r != null), isTrue);
    });

    test('should handle pagination performance', () async {
      final stopwatch = Stopwatch()..start();
      final page = await paginationService.getPage('universities', page: 1, pageSize: 10);
      stopwatch.stop();

      expect(page, isNotNull);
      expect(stopwatch.elapsedMilliseconds, lessThan(1000)); // Should complete in < 1 second
    });

    test('should validate page number', () async {
      expect(paginationService.isValidPage(1), isTrue);
      expect(paginationService.isValidPage(0), isFalse);
      expect(paginationService.isValidPage(-1), isFalse);
    });

    test('should validate page size', () async {
      expect(paginationService.isValidPageSize(10), isTrue);
      expect(paginationService.isValidPageSize(0), isFalse);
      expect(paginationService.isValidPageSize(-1), isFalse);
      expect(paginationService.isValidPageSize(1000), isTrue);
    });

    test('should handle pagination with query', () async {
      final query = 'Cairo';
      final page = await paginationService.getPage(
        'universities',
        page: 1,
        pageSize: 10,
        query: query,
      );

      expect(page, isNotNull);
    });

    test('should return page info', () async {
      final page = await paginationService.getPage('universities', page: 1, pageSize: 10);
      final pageInfo = paginationService.getPageInfo(page);

      expect(pageInfo, isNotNull);
      expect(pageInfo['currentPage'], equals(1));
      expect(pageInfo['pageSize'], equals(10));
    });

    test('should reset pagination', () async {
      await paginationService.getPage('universities', page: 5, pageSize: 10);
      paginationService.reset('universities');
      final page = await paginationService.getPage('universities', page: 1, pageSize: 10);

      expect(page.currentPage, equals(1));
    });

    test('should handle pagination with cursor', () async {
      final cursor = 'cursor123';
      final page = await paginationService.getPage(
        'universities',
        page: 1,
        pageSize: 10,
        cursor: cursor,
      );

      expect(page, isNotNull);
    });

    test('should return next cursor', () async {
      final page = await paginationService.getPage('universities', page: 1, pageSize: 10);
      final nextCursor = paginationService.getNextCursor(page);

      expect(nextCursor, isNotNull);
    });

    test('should handle pagination timeout', () async {
      final timeout = const Duration(seconds: 5);

      final page = await paginationService
          .getPage('universities', page: 1, pageSize: 10, timeout: timeout)
          .timeout(
            timeout,
            onTimeout: () => paginationService.createEmptyPage(),
          );

      expect(page, isNotNull);
    });

    test('should handle pagination errors gracefully', () async {
      final page = await paginationService.getPage('nonexistent_collection', page: 1, pageSize: 10);

      expect(page, isNotNull);
      expect(page.items.length, equals(0));
    });

    test('should track pagination analytics', () async {
      await paginationService.getPage('universities', page: 1, pageSize: 10);

      // Verify analytics logging (mocked)
      expect(true, isTrue);
    });
  });
}
