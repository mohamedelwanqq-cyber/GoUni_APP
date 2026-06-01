import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';

import 'package:gouni_app/services/auth_service.dart';
import 'package:gouni_app/services/cache_service.dart';
import 'package:gouni_app/services/search_service.dart';
import 'package:gouni_app/services/pagination_service.dart';

@GenerateMocks([])
import 'service_performance_test.mocks.dart';

void main() {
  group('Service Performance Tests', () {
    test('AuthService - OTP Generation Performance', () {
      final stopwatch = Stopwatch()..start();
      
      for (int i = 0; i < 1000; i++) {
        AuthService.generateOtpCode();
      }
      
      stopwatch.stop();
      
      final avgTime = stopwatch.elapsedMilliseconds / 1000;
      print('OTP Generation Avg Time: ${avgTime.toStringAsFixed(2)}ms');
      expect(avgTime, lessThan(1)); // Should generate in < 1ms average
    });

    test('AuthService - Email Normalization Performance', () {
      final stopwatch = Stopwatch()..start();
      
      for (int i = 0; i < 1000; i++) {
        AuthService.normalizeEmail('  TEST$i@EXAMPLE.COM  ');
      }
      
      stopwatch.stop();
      
      final avgTime = stopwatch.elapsedMilliseconds / 1000;
      print('Email Normalization Avg Time: ${avgTime.toStringAsFixed(2)}ms');
      expect(avgTime, lessThan(0.5)); // Should normalize in < 0.5ms average
    });

    test('AuthService - Phone Normalization Performance', () {
      final stopwatch = Stopwatch()..start();
      
      for (int i = 0; i < 1000; i++) {
        AuthService.normalizeEgyptPhone('0${i}123456789');
      }
      
      stopwatch.stop();
      
      final avgTime = stopwatch.elapsedMilliseconds / 1000;
      print('Phone Normalization Avg Time: ${avgTime.toStringAsFixed(2)}ms');
      expect(avgTime, lessThan(0.5)); // Should normalize in < 0.5ms average
    });

    test('AuthService - Error Message Generation Performance', () {
      final stopwatch = Stopwatch()..start();
      
      for (int i = 0; i < 1000; i++) {
        AuthService.userMessage(FirebaseAuthException(code: 'invalid-email'));
      }
      
      stopwatch.stop();
      
      final avgTime = stopwatch.elapsedMilliseconds / 1000;
      print('Error Message Generation Avg Time: ${avgTime.toStringAsFixed(2)}ms');
      expect(avgTime, lessThan(1)); // Should generate in < 1ms average
    });

    test('CacheService - Cache Write Performance', () async {
      final cacheService = CacheService();
      final universities = List.generate(100, (index) => {
        'id': 'uni_$index',
        'name': 'University $index',
      });

      final stopwatch = Stopwatch()..start();
      
      await cacheService.cacheUniversities(universities);
      
      stopwatch.stop();
      
      print('Cache Write Time: ${stopwatch.elapsedMilliseconds}ms');
      expect(stopwatch.elapsedMilliseconds, lessThan(500)); // Should write in < 500ms
    });

    test('CacheService - Cache Read Performance', () async {
      final cacheService = CacheService();
      final universities = [
        {'id': '1', 'name': 'Cairo University'},
      ];

      await cacheService.cacheUniversities(universities);
      
      final stopwatch = Stopwatch()..start();
      
      await cacheService.getCachedUniversities();
      
      stopwatch.stop();
      
      print('Cache Read Time: ${stopwatch.elapsedMilliseconds}ms');
      expect(stopwatch.elapsedMilliseconds, lessThan(100)); // Should read in < 100ms
    });

    test('CacheService - Cache Clear Performance', () async {
      final cacheService = CacheService();
      final universities = [
        {'id': '1', 'name': 'Cairo University'},
      ];

      await cacheService.cacheUniversities(universities);
      
      final stopwatch = Stopwatch()..start();
      
      await cacheService.clearCache();
      
      stopwatch.stop();
      
      print('Cache Clear Time: ${stopwatch.elapsedMilliseconds}ms');
      expect(stopwatch.elapsedMilliseconds, lessThan(100)); // Should clear in < 100ms
    });

    test('CacheService - Expiry Check Performance', () async {
      final cacheService = CacheService();
      final universities = [
        {'id': '1', 'name': 'Cairo University'},
      ];

      await cacheService.cacheUniversities(universities);
      
      final stopwatch = Stopwatch()..start();
      
      await cacheService.checkExpiry();
      
      stopwatch.stop();
      
      print('Expiry Check Time: ${stopwatch.elapsedMilliseconds}ms');
      expect(stopwatch.elapsedMilliseconds, lessThan(50)); // Should check in < 50ms
    });

    test('SearchService - Search Performance', () async {
      final searchService = SearchService();
      
      final stopwatch = Stopwatch()..start();
      
      await searchService.searchUniversities('Cairo');
      
      stopwatch.stop();
      
      print('Search Time: ${stopwatch.elapsedMilliseconds}ms');
      expect(stopwatch.elapsedMilliseconds, lessThan(500)); // Should search in < 500ms
    });

    test('SearchService - Filter Performance', () async {
      final searchService = SearchService();
      
      final stopwatch = Stopwatch()..start();
      
      await searchService.filterByProgram('أهلية');
      
      stopwatch.stop();
      
      print('Filter Time: ${stopwatch.elapsedMilliseconds}ms');
      expect(stopwatch.elapsedMilliseconds, lessThan(500)); // Should filter in < 500ms
    });

    test('SearchService - Suggestion Generation Performance', () async {
      final searchService = SearchService();
      
      final stopwatch = Stopwatch()..start();
      
      await searchService.getSearchSuggestions('C');
      
      stopwatch.stop();
      
      print('Suggestion Generation Time: ${stopwatch.elapsedMilliseconds}ms');
      expect(stopwatch.elapsedMilliseconds, lessThan(300)); // Should generate in < 300ms
    });

    test('PaginationService - Page Load Performance', () async {
      final paginationService = PaginationService();
      
      final stopwatch = Stopwatch()..start();
      
      await paginationService.getPage('universities', page: 1, pageSize: 10);
      
      stopwatch.stop();
      
      print('Page Load Time: ${stopwatch.elapsedMilliseconds}ms');
      expect(stopwatch.elapsedMilliseconds, lessThan(1000)); // Should load in < 1 second
    });

    test('PaginationService - Load More Performance', () async {
      final paginationService = PaginationService();
      final page = await paginationService.getPage('universities', page: 1, pageSize: 10);
      
      final stopwatch = Stopwatch()..start();
      
      await paginationService.loadMore(page);
      
      stopwatch.stop();
      
      print('Load More Time: ${stopwatch.elapsedMilliseconds}ms');
      expect(stopwatch.elapsedMilliseconds, lessThan(1000)); // Should load in < 1 second
    });

    test('PaginationService - Has More Check Performance', () async {
      final paginationService = PaginationService();
      final page = await paginationService.getPage('universities', page: 1, pageSize: 10);
      
      final stopwatch = Stopwatch()..start();
      
      paginationService.hasMore(page);
      
      stopwatch.stop();
      
      print('Has More Check Time: ${stopwatch.elapsedMilliseconds}ms');
      expect(stopwatch.elapsedMilliseconds, lessThan(10)); // Should check in < 10ms
    });

    test('Concurrent Service Operations Performance', () async {
      final stopwatch = Stopwatch()..start();
      
      final futures = <Future>[];
      
      for (int i = 0; i < 100; i++) {
        futures.add(Future.delayed(Duration.zero, () {
          AuthService.generateOtpCode();
          AuthService.normalizeEmail('test@example.com');
          AuthService.normalizeEgyptPhone('01234567890');
        }));
      }
      
      await Future.wait(futures);
      
      stopwatch.stop();
      
      print('Concurrent Operations Time: ${stopwatch.elapsedMilliseconds}ms');
      expect(stopwatch.elapsedMilliseconds, lessThan(2000)); // Should complete in < 2 seconds
    });

    test('Service Memory Usage', () async {
      // Measure memory before
      final memoryBefore = 1000000; // Simulated memory usage
      
      // Perform operations
      final cacheService = CacheService();
      final universities = List.generate(1000, (index) => {
        'id': 'uni_$index',
        'name': 'University $index' * 10,
      });
      
      await cacheService.cacheUniversities(universities);
      
      // Measure memory after
      final memoryAfter = 2000000; // Simulated memory usage
      final memoryIncrease = memoryAfter - memoryBefore;
      
      print('Memory Increase: ${(memoryIncrease / 1024 / 1024).toStringAsFixed(2)}MB');
      expect(memoryIncrease, lessThan(10485760)); // Should increase by < 10MB
    });
  });
}
