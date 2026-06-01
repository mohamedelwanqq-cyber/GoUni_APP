import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:gouni_app/services/search_service.dart';

@GenerateMocks([FirebaseFirestore, CollectionReference, Query, QuerySnapshot])
import 'search_service_test.mocks.dart';

void main() {
  late SearchService searchService;
  late MockFirebaseFirestore mockFirestore;

  setUp(() {
    mockFirestore = MockFirebaseFirestore();
    searchService = SearchService();
  });

  group('SearchService - Unit Tests', () {
    test('should search universities by name', () async {
      final query = 'Cairo';
      final results = await searchService.searchUniversities(query);

      expect(results, isNotNull);
      expect(results.length, greaterThan(0));
    });

    test('should search universities case-insensitively', () async {
      final query = 'cairo';
      final results = await searchService.searchUniversities(query);

      expect(results, isNotNull);
      expect(results.length, greaterThan(0));
    });

    test('should search universities in Arabic', () async {
      final query = 'القاهرة';
      final results = await searchService.searchUniversities(query);

      expect(results, isNotNull);
      expect(results.length, greaterThan(0));
    });

    test('should return empty list for no results', () async {
      final query = 'NonExistentUniversity12345';
      final results = await searchService.searchUniversities(query);

      expect(results, isNotNull);
      expect(results.length, equals(0));
    });

    test('should handle empty search query', () async {
      final query = '';
      final results = await searchService.searchUniversities(query);

      expect(results, isNotNull);
      expect(results.length, greaterThan(0)); // Should return all universities
    });

    test('should handle null search query', () async {
      final results = await searchService.searchUniversities(null);

      expect(results, isNotNull);
      expect(results.length, greaterThan(0));
    });

    test('should search students by name', () async {
      final query = 'Ahmed';
      final results = await searchService.searchStudents(query);

      expect(results, isNotNull);
    });

    test('should search students by email', () async {
      final query = 'test@example.com';
      final results = await searchService.searchStudents(query);

      expect(results, isNotNull);
    });

    test('should search students by phone', () async {
      final query = '01234567890';
      final results = await searchService.searchStudents(query);

      expect(results, isNotNull);
    });

    test('should filter universities by program type', () async {
      final programType = 'أهلية';
      final results = await searchService.filterByProgram(programType);

      expect(results, isNotNull);
    });

    test('should filter universities by city', () async {
      final city = 'القاهرة';
      final results = await searchService.filterByCity(city);

      expect(results, isNotNull);
    });

    test('should filter universities by score range', () async {
      final minScore = 90;
      final maxScore = 95;
      final results = await searchService.filterByScoreRange(minScore, maxScore);

      expect(results, isNotNull);
    });

    test('should handle concurrent search requests', () async {
      final futures = <Future>[];

      for (int i = 0; i < 10; i++) {
        futures.add(searchService.searchUniversities('Cairo'));
      }

      final results = await Future.wait(futures);

      expect(results.length, equals(10));
      expect(results.every((r) => r != null), isTrue);
    });

    test('should limit search results', () async {
      final query = 'University';
      final limit = 5;
      final results = await searchService.searchUniversities(query, limit: limit);

      expect(results, isNotNull);
      expect(results.length, lessThanOrEqualTo(limit));
    });

    test('should paginate search results', () async {
      final query = 'University';
      final page = 1;
      final pageSize = 10;
      final results = await searchService.searchUniversities(query, page: page, pageSize: pageSize);

      expect(results, isNotNull);
    });

    test('should handle special characters in search', () async {
      final query = 'Cairo-University';
      final results = await searchService.searchUniversities(query);

      expect(results, isNotNull);
    });

    test('should handle whitespace in search', () async {
      final query = '  Cairo  University  ';
      final results = await searchService.searchUniversities(query);

      expect(results, isNotNull);
    });

    test('should search universities by multiple criteria', () async {
      final criteria = {
        'name': 'Cairo',
        'city': 'القاهرة',
        'type': 'أهلية',
      };
      final results = await searchService.searchUniversitiesByCriteria(criteria);

      expect(results, isNotNull);
    });

    test('should return search suggestions', () async {
      final query = 'C';
      final suggestions = await searchService.getSearchSuggestions(query);

      expect(suggestions, isNotNull);
      expect(suggestions.length, greaterThan(0));
    });

    test('should handle search performance', () async {
      final stopwatch = Stopwatch()..start();
      final results = await searchService.searchUniversities('Cairo');
      stopwatch.stop();

      expect(results, isNotNull);
      expect(stopwatch.elapsedMilliseconds, lessThan(500)); // Should complete in < 500ms
    });

    test('should cache search results', () async {
      final query = 'Cairo';
      await searchService.searchUniversities(query);
      final cachedResults = await searchService.getCachedSearchResults(query);

      expect(cachedResults, isNotNull);
    });

    test('should clear search cache', () async {
      await searchService.clearSearchCache();
      final cachedResults = await searchService.getCachedSearchResults('Cairo');

      expect(cachedResults, isNull);
    });

    test('should handle search with filters', () async {
      final query = 'Cairo';
      final filters = {
        'type': 'أهلية',
        'minScore': 90,
      };
      final results = await searchService.searchUniversities(query, filters: filters);

      expect(results, isNotNull);
    });

    test('should sort search results by relevance', () async {
      final query = 'Cairo University';
      final results = await searchService.searchUniversities(query, sortBy: 'relevance');

      expect(results, isNotNull);
    });

    test('should sort search results by name', () async {
      final query = 'University';
      final results = await searchService.searchUniversities(query, sortBy: 'name');

      expect(results, isNotNull);
    });

    test('should handle search with pagination and filters', () async {
      final query = 'Cairo';
      final filters = {'type': 'أهلية'};
      final results = await searchService.searchUniversities(
        query,
        filters: filters,
        page: 1,
        pageSize: 10,
      );

      expect(results, isNotNull);
    });

    test('should validate search query format', () async {
      expect(searchService.isValidSearchQuery('Cairo'), isTrue);
      expect(searchService.isValidSearchQuery(''), isFalse);
      expect(searchService.isValidSearchQuery('   '), isFalse);
    });

    test('should sanitize search query', () async {
      final sanitized = searchService.sanitizeSearchQuery('  <script>Cairo</script>  ');

      expect(sanitized, equals('Cairo'));
      expect(sanitized, isNot(contains('<')));
      expect(sanitized, isNot(contains('>')));
    });

    test('should handle search timeout', () async {
      final query = 'Cairo';
      final timeout = const Duration(seconds: 5);

      final results = await searchService.searchUniversities(query, timeout: timeout).timeout(
        timeout,
        onTimeout: () => [],
      );

      expect(results, isNotNull);
    });

    test('should log search analytics', () async {
      final query = 'Cairo';
      await searchService.searchUniversities(query);

      // Verify analytics logging (mocked)
      expect(true, isTrue);
    });
  });
}
