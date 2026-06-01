import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:gouni_app/services/cache_service.dart';

@GenerateMocks([SharedPreferences])
import 'cache_service_test.mocks.dart';

void main() {
  late CacheService cacheService;
  late MockSharedPreferences mockPrefs;

  setUp(() {
    mockPrefs = MockSharedPreferences();
    cacheService = CacheService();
  });

  group('CacheService - Unit Tests', () {
    test('should cache universities successfully', () async {
      final universities = [
        {'id': '1', 'name': 'Cairo University'},
        {'id': '2', 'name': 'Alexandria University'},
      ];

      final result = await cacheService.cacheUniversities(universities);

      expect(result, isTrue);
    });

    test('should retrieve cached universities', () async {
      final universities = [
        {'id': '1', 'name': 'Cairo University'},
        {'id': '2', 'name': 'Alexandria University'},
      ];

      await cacheService.cacheUniversities(universities);
      final cached = await cacheService.getCachedUniversities();

      expect(cached, isNotNull);
      expect(cached!.length, equals(2));
      expect(cached[0]['name'], equals('Cairo University'));
    });

    test('should return null when no cached universities exist', () async {
      final cached = await cacheService.getCachedUniversities();

      expect(cached, isNull);
    });

    test('should clear cache successfully', () async {
      final universities = [
        {'id': '1', 'name': 'Cairo University'},
      ];

      await cacheService.cacheUniversities(universities);
      await cacheService.clearCache();

      final cached = await cacheService.getCachedUniversities();

      expect(cached, isNull);
    });

    test('should check expiry correctly', () async {
      final universities = [
        {'id': '1', 'name': 'Cairo University'},
      ];

      await cacheService.cacheUniversities(universities);
      final isExpired = await cacheService.checkExpiry();

      expect(isExpired, isFalse);
    });

    test('should return true when cache is expired', () async {
      // Cache with old timestamp
      final universities = [
        {'id': '1', 'name': 'Cairo University'},
      ];

      await cacheService.cacheUniversities(universities);
      // Simulate expiry by setting old timestamp
      await cacheService.setCacheTimestamp(DateTime.now().subtract(const Duration(hours: 25)));

      final isExpired = await cacheService.checkExpiry();

      expect(isExpired, isTrue);
    });

    test('should handle empty universities list', () async {
      final universities = <Map<String, dynamic>>[];

      final result = await cacheService.cacheUniversities(universities);

      expect(result, isTrue);
    });

    test('should handle large universities list', () async {
      final universities = List.generate(1000, (index) => {
        'id': 'uni_$index',
        'name': 'University $index',
      });

      final stopwatch = Stopwatch()..start();
      final result = await cacheService.cacheUniversities(universities);
      stopwatch.stop();

      expect(result, isTrue);
      expect(stopwatch.elapsedMilliseconds, lessThan(1000));
    });

    test('should handle concurrent cache operations', () async {
      final futures = <Future>[];

      for (int i = 0; i < 10; i++) {
        futures.add(cacheService.cacheUniversities([
          {'id': 'uni_$i', 'name': 'University $i'},
        ]));
      }

      await Future.wait(futures);

      final cached = await cacheService.getCachedUniversities();

      expect(cached, isNotNull);
    });

    test('should validate cache data integrity', () async {
      final universities = [
        {'id': '1', 'name': 'Cairo University'},
        {'id': '2', 'name': 'Alexandria University'},
      ];

      await cacheService.cacheUniversities(universities);
      final cached = await cacheService.getCachedUniversities();

      expect(cached!.length, equals(universities.length));
      for (int i = 0; i < universities.length; i++) {
        expect(cached[i]['id'], equals(universities[i]['id']));
        expect(cached[i]['name'], equals(universities[i]['name']));
      }
    });

    test('should handle cache corruption gracefully', () async {
      // Simulate corrupted cache data
      await cacheService.setRawCacheData('invalid_json');

      final cached = await cacheService.getCachedUniversities();

      expect(cached, isNull);
    });

    test('should set cache timestamp correctly', () async {
      final now = DateTime.now();
      await cacheService.setCacheTimestamp(now);

      final timestamp = await cacheService.getCacheTimestamp();

      expect(timestamp, isNotNull);
      expect(timestamp!.difference(now).abs(), lessThan(const Duration(seconds: 1)));
    });

    test('should handle null cache timestamp', () async {
      final timestamp = await cacheService.getCacheTimestamp();

      expect(timestamp, isNull);
    });

    test('should cache with custom expiry time', () async {
      final universities = [
        {'id': '1', 'name': 'Cairo University'},
      ];

      await cacheService.cacheUniversities(universities, expiryHours: 48);
      final isExpired = await cacheService.checkExpiry();

      expect(isExpired, isFalse);
    });

    test('should return cache statistics', () async {
      final universities = [
        {'id': '1', 'name': 'Cairo University'},
        {'id': '2', 'name': 'Alexandria University'},
      ];

      await cacheService.cacheUniversities(universities);
      final stats = await cacheService.getCacheStats();

      expect(stats, isNotNull);
      expect(stats['count'], equals(2));
      expect(stats['size'], greaterThan(0));
    });

    test('should handle cache size limit', () async {
      final largeUniversities = List.generate(10000, (index) => {
        'id': 'uni_$index',
        'name': 'University $index' * 100, // Large data
      });

      final result = await cacheService.cacheUniversities(largeUniversities);

      expect(result, isTrue);
    });

    test('should clear specific cache key', () async {
      final universities = [
        {'id': '1', 'name': 'Cairo University'},
      ];

      await cacheService.cacheUniversities(universities);
      await cacheService.clearCacheKey('universities');

      final cached = await cacheService.getCachedUniversities();

      expect(cached, isNull);
    });

    test('should handle cache refresh', () async {
      final oldUniversities = [
        {'id': '1', 'name': 'Cairo University'},
      ];

      final newUniversities = [
        {'id': '1', 'name': 'Cairo University (Updated)'},
        {'id': '2', 'name': 'Alexandria University'},
      ];

      await cacheService.cacheUniversities(oldUniversities);
      await cacheService.cacheUniversities(newUniversities);

      final cached = await cacheService.getCachedUniversities();

      expect(cached!.length, equals(2));
      expect(cached[0]['name'], equals('Cairo University (Updated)'));
    });
  });
}
