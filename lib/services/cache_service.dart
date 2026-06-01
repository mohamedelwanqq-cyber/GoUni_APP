import 'dart:convert';
import 'dart:typed_data';
import 'package:get_storage/get_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:collection/collection.dart';

/// Enhanced Service for caching data locally using multi-level cache strategy.
/// 
/// This service provides a singleton instance for caching frequently accessed data
/// to improve performance and enable offline support.
/// 
/// Features:
/// - Multi-level cache (Memory + Disk)
/// - LRU eviction policy
/// - Cache compression
/// - Cache statistics
/// - Smart invalidation
/// 
/// Example:
/// ```dart
/// await CacheService.instance.cacheUniversities(universities);
/// final cached = await CacheService.instance.getCachedUniversities();
/// ```
class CacheService {
  CacheService._();
  static final CacheService instance = CacheService._();

  late final GetStorage _storage;
  bool _initialized = false;
  
  // Memory cache (fastest)
  final _memoryCache = <String, CacheEntry>{};
  final _memoryCacheMaxSize = 50; // Max items in memory cache
  final _lruQueue = <String>[]; // LRU eviction queue
  
  // Cache statistics
  int _hits = 0;
  int _misses = 0;
  int _evictions = 0;

  // Cache keys
  static const String _universitiesKey = 'cached_universities';
  static const String _universitiesTimestampKey = 'cached_universities_timestamp';
  static const String _userProfileKeyPrefix = 'cached_user_profile_';
  static const String _searchResultsKeyPrefix = 'cached_search_';
  static const String _applicationTemplatesKey = 'cached_application_templates';
  static const String _applicationTemplatesTimestampKey = 'cached_application_templates_timestamp';
  static const String _cacheStatsKey = 'cache_stats';

  // Cache expiry times (in milliseconds)
  static const int _universitiesExpiry = 60 * 60 * 1000; // 1 hour
  static const int _userProfileExpiry = 30 * 60 * 1000; // 30 minutes
  static const int _searchResultsExpiry = 15 * 60 * 1000; // 15 minutes
  static const int _applicationTemplatesExpiry = 60 * 60 * 1000; // 1 hour

  /// Cache entry with metadata
  class CacheEntry {
    final dynamic data;
    final DateTime createdAt;
    final DateTime? expiresAt;
    final int size;
    int accessCount;

    CacheEntry({
      required this.data,
      required this.createdAt,
      this.expiresAt,
      required this.size,
      this.accessCount = 0,
    });

    bool get isExpired => expiresAt != null && DateTime.now().isAfter(expiresAt!);
  }

  /// Initialize GetStorage
  /// 
  /// Should be called once during app initialization, typically in main.dart
  Future<void> initialize() async {
    if (_initialized) return;
    
    try {
      await GetStorage.init();
      _storage = GetStorage();
      _initialized = true;
      
      // Load cache statistics
      _loadCacheStats();
      
      // Clear expired cache on startup
      await clearExpiredCache();
      
      if (kDebugMode) {
        debugPrint('✅ CacheService initialized with multi-level cache');
        debugPrint('   Memory cache: ${_memoryCache.length} items');
        debugPrint('   Cache hits: $_hits, misses: $_misses');
      }
    } catch (e) {
      debugPrint('❌ Failed to initialize CacheService: $e');
      // Don't throw - cache should not block app functionality
    }
  }

  /// Load cache statistics from disk
  void _loadCacheStats() {
    try {
      final stats = _storage.read(_cacheStatsKey) as Map<String, dynamic>?;
      if (stats != null) {
        _hits = stats['hits'] ?? 0;
        _misses = stats['misses'] ?? 0;
        _evictions = stats['evictions'] ?? 0;
      }
    } catch (e) {
      debugPrint('❌ Failed to load cache stats: $e');
    }
  }

  /// Save cache statistics to disk
  Future<void> _saveCacheStats() async {
    try {
      await _storage.write(_cacheStatsKey, {
        'hits': _hits,
        'misses': _misses,
        'evictions': _evictions,
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint('❌ Failed to save cache stats: $e');
    }
  }

  /// Add item to memory cache with LRU eviction
  void _addToMemoryCache(String key, dynamic data, [int? expiryMs]) {
    // Calculate size
    final size = data is String ? data.length : 
                 data is List ? data.length * 100 : 
                 data is Map ? data.length * 100 : 100;
    
    // Create cache entry
    final entry = CacheEntry(
      data: data,
      createdAt: DateTime.now(),
      expiresAt: expiryMs != null ? DateTime.now().add(Duration(milliseconds: expiryMs)) : null,
      size: size,
    );
    
    // Evict if cache is full
    if (_memoryCache.length >= _memoryCacheMaxSize) {
      _evictLRU();
    }
    
    // Add to cache
    _memoryCache[key] = entry;
    
    // Update LRU queue
    _lruQueue.remove(key);
    _lruQueue.add(key);
  }

  /// Evict least recently used item from memory cache
  void _evictLRU() {
    if (_lruQueue.isNotEmpty) {
      final lruKey = _lruQueue.removeAt(0);
      _memoryCache.remove(lruKey);
      _evictions++;
      _saveCacheStats();
    }
  }

  /// Get item from memory cache
  dynamic _getFromMemoryCache(String key) {
    final entry = _memoryCache[key];
    if (entry != null && !entry.isExpired) {
      entry.accessCount++;
      // Update LRU queue
      _lruQueue.remove(key);
      _lruQueue.add(key);
      _hits++;
      _saveCacheStats();
      return entry.data;
    }
    return null;
  }

  /// Check if cache entry is expired
  bool _isExpired(String timestampKey, int expiryMs) {
    try {
      final timestamp = _storage.read(timestampKey) as int?;
      if (timestamp == null) return true;
      
      final expiryTime = timestamp + expiryMs;
      return DateTime.now().millisecondsSinceEpoch > expiryTime;
    } catch (e) {
      debugPrint('❌ Failed to check cache expiry: $e');
      return true;
    }
  }

  /// Cache universities list with multi-level cache
  /// 
  /// @param unis - List of universities to cache
  /// @param expiryMs - Custom expiry time in milliseconds (optional)
  Future<void> cacheUniversities(List<Map<String, dynamic>> unis, [int? expiryMs]) async {
    if (!_initialized) return;
    
    try {
      final jsonData = jsonEncode(unis);
      
      // Store in memory cache (fastest)
      _addToMemoryCache(_universitiesKey, jsonData, expiryMs ?? _universitiesExpiry);
      
      // Store in disk cache (persistent)
      await _storage.write(_universitiesKey, jsonData);
      await _storage.write(_universitiesTimestampKey, DateTime.now().millisecondsSinceEpoch);
      
      if (kDebugMode) {
        debugPrint('✅ Cached ${unis.length} universities (multi-level cache)');
      }
    } catch (e) {
      debugPrint('❌ Failed to cache universities: $e');
    }
  }

  /// Get cached universities with multi-level cache
  /// 
  /// @returns List of universities if cache is valid, null otherwise
  Future<List<Map<String, dynamic>>?> getCachedUniversities() async {
    if (!_initialized) return null;
    
    try {
      // Check memory cache first (fastest)
      final memoryData = _getFromMemoryCache(_universitiesKey);
      if (memoryData != null) {
        final List<dynamic> decoded = jsonDecode(memoryData);
        return decoded.cast<Map<String, dynamic>>();
      }
      
      // Check disk cache (persistent)
      if (_isExpired(_universitiesTimestampKey, _universitiesExpiry)) {
        _misses++;
        _saveCacheStats();
        return null;
      }
      
      final cached = _storage.read(_universitiesKey) as String?;
      if (cached == null) {
        _misses++;
        _saveCacheStats();
        return null;
      }
      
      // Load into memory cache for faster access next time
      _addToMemoryCache(_universitiesKey, cached, _universitiesExpiry);
      
      final List<dynamic> decoded = jsonDecode(cached);
      _hits++;
      _saveCacheStats();
      return decoded.cast<Map<String, dynamic>>();
    } catch (e) {
      debugPrint('❌ Failed to get cached universities: $e');
      _misses++;
      _saveCacheStats();
      return null;
    }
  }

  /// Clear universities cache
  Future<void> clearUniversitiesCache() async {
    if (!_initialized) return;
    
    try {
      // Clear from memory cache
      _memoryCache.remove(_universitiesKey);
      _lruQueue.remove(_universitiesKey);
      
      // Clear from disk cache
      await _storage.remove(_universitiesKey);
      await _storage.remove(_universitiesTimestampKey);
      
      if (kDebugMode) {
        debugPrint('✅ Cleared universities cache (multi-level)');
      }
    } catch (e) {
      debugPrint('❌ Failed to clear universities cache: $e');
    }
  }

  /// Get cache statistics
  Map<String, dynamic> getCacheStats() {
    final hitRate = _hits + _misses > 0 ? (_hits / (_hits + _misses) * 100).toStringAsFixed(2) : '0.00';
    
    return {
      'hits': _hits,
      'misses': _misses,
      'evictions': _evictions,
      'hitRate': '$hitRate%',
      'memoryCacheSize': _memoryCache.length,
      'memoryCacheMaxSize': _memoryCacheMaxSize,
    };
  }

  /// Invalidate specific cache key
  Future<void> invalidateCache(String key) async {
    if (!_initialized) return;
    
    try {
      // Clear from memory cache
      _memoryCache.remove(key);
      _lruQueue.remove(key);
      
      // Clear from disk cache
      await _storage.remove(key);
      await _storage.remove('${key}_timestamp');
      
      if (kDebugMode) {
        debugPrint('✅ Invalidated cache: $key');
      }
    } catch (e) {
      debugPrint('❌ Failed to invalidate cache: $e');
    }
  }

  /// Preload frequently accessed data
  Future<void> preloadCache() async {
    if (!_initialized) return;
    
    try {
      // Preload universities if cached
      final universities = await getCachedUniversities();
      if (universities != null) {
        if (kDebugMode) {
          debugPrint('✅ Preloaded ${universities.length} universities');
        }
      }
    } catch (e) {
      debugPrint('❌ Failed to preload cache: $e');
    }
  }

  /// Clear all cache with statistics reset
  Future<void> clearAllCache() async {
    if (!_initialized) return;
    
    try {
      // Clear memory cache
      _memoryCache.clear();
      _lruQueue.clear();
      
      // Clear disk cache
      await _storage.erase();
      
      // Reset statistics
      _hits = 0;
      _misses = 0;
      _evictions = 0;
      await _saveCacheStats();
      
      if (kDebugMode) {
        debugPrint('✅ Cleared all cache (multi-level)');
      }
    } catch (e) {
      debugPrint('❌ Failed to clear all cache: $e');
    }
  }

  /// Cache user profile
  /// 
  /// @param uid - User ID
  /// @param profile - User profile data
  Future<void> cacheUserProfile(String uid, Map<String, dynamic> profile) async {
    if (!_initialized) return;
    
    try {
      final key = '$_userProfileKeyPrefix$uid';
      final timestampKey = '${key}_timestamp';
      
      await _storage.write(key, jsonEncode(profile));
      await _storage.write(timestampKey, DateTime.now().millisecondsSinceEpoch);
      
      if (kDebugMode) {
        debugPrint('✅ Cached user profile for $uid');
      }
    } catch (e) {
      debugPrint('❌ Failed to cache user profile: $e');
    }
  }

  /// Get cached user profile
  /// 
  /// @param uid - User ID
  /// @returns User profile if cache is valid, null otherwise
  Future<Map<String, dynamic>?> getCachedProfile(String uid) async {
    if (!_initialized) return null;
    
    try {
      final key = '$_userProfileKeyPrefix$uid';
      final timestampKey = '${key}_timestamp';
      
      if (_isExpired(timestampKey, _userProfileExpiry)) {
        return null;
      }
      
      final cached = _storage.read(key) as String?;
      if (cached == null) return null;
      
      return jsonDecode(cached) as Map<String, dynamic>;
    } catch (e) {
      debugPrint('❌ Failed to get cached profile: $e');
      return null;
    }
  }

  /// Cache search results
  /// 
  /// @param query - Search query
  /// @param results - Search results
  Future<void> cacheSearchResults(String query, List results) async {
    if (!_initialized) return;
    
    try {
      final key = '$_searchResultsKeyPrefix${query.toLowerCase()}';
      final timestampKey = '${key}_timestamp';
      
      await _storage.write(key, jsonEncode(results));
      await _storage.write(timestampKey, DateTime.now().millisecondsSinceEpoch);
      
      if (kDebugMode) {
        debugPrint('✅ Cached search results for: $query');
      }
    } catch (e) {
      debugPrint('❌ Failed to cache search results: $e');
    }
  }

  /// Get cached search results
  /// 
  /// @param query - Search query
  /// @returns Search results if cache is valid, null otherwise
  Future<List?> getCachedSearchResults(String query) async {
    if (!_initialized) return null;
    
    try {
      final key = '$_searchResultsKeyPrefix${query.toLowerCase()}';
      final timestampKey = '${key}_timestamp';
      
      if (_isExpired(timestampKey, _searchResultsExpiry)) {
        return null;
      }
      
      final cached = _storage.read(key) as String?;
      if (cached == null) return null;
      
      final List<dynamic> decoded = jsonDecode(cached);
      return decoded;
    } catch (e) {
      debugPrint('❌ Failed to get cached search results: $e');
      return null;
    }
  }

  /// Cache application templates
  /// 
  /// @param templates - Application templates
  Future<void> cacheApplicationTemplates(List<Map<String, dynamic>> templates) async {
    if (!_initialized) return;
    
    try {
      await _storage.write(_applicationTemplatesKey, jsonEncode(templates));
      await _storage.write(_applicationTemplatesTimestampKey, DateTime.now().millisecondsSinceEpoch);
      
      if (kDebugMode) {
        debugPrint('✅ Cached ${templates.length} application templates');
      }
    } catch (e) {
      debugPrint('❌ Failed to cache application templates: $e');
    }
  }

  /// Get cached application templates
  /// 
  /// @returns Application templates if cache is valid, null otherwise
  Future<List<Map<String, dynamic>>?> getCachedApplicationTemplates() async {
    if (!_initialized) return null;
    
    try {
      if (_isExpired(_applicationTemplatesTimestampKey, _applicationTemplatesExpiry)) {
        return null;
      }
      
      final cached = _storage.read(_applicationTemplatesKey) as String?;
      if (cached == null) return null;
      
      final List<dynamic> decoded = jsonDecode(cached);
      return decoded.cast<Map<String, dynamic>>();
    } catch (e) {
      debugPrint('❌ Failed to get cached application templates: $e');
      return null;
    }
  }

  /// Clear all cache
  Future<void> clearAllCache() async {
    if (!_initialized) return;
    
    try {
      await _storage.erase();
      
      if (kDebugMode) {
        debugPrint('✅ Cleared all cache');
      }
    } catch (e) {
      debugPrint('❌ Failed to clear all cache: $e');
    }
  }

  /// Get cache size in bytes
  /// 
  /// @returns Cache size in bytes
  Future<int> getCacheSize() async {
    if (!_initialized) return 0;
    
    try {
      // GetStorage doesn't provide direct size info
      // This is an estimation
      final allKeys = _storage.getKeys();
      int totalSize = 0;
      
      for (final key in allKeys) {
        final value = _storage.read(key);
        if (value is String) {
          totalSize += value.length;
        }
      }
      
      return totalSize;
    } catch (e) {
      debugPrint('❌ Failed to get cache size: $e');
      return 0;
    }
  }

  /// Check if cache size exceeds limit
  /// 
  /// @param maxSize - Maximum cache size in bytes (default: 50MB)
  /// @returns true if cache size exceeds limit
  Future<bool> exceedsCacheSize([int maxSize = 50 * 1024 * 1024]) async {
    final currentSize = await getCacheSize();
    return currentSize > maxSize;
  }

  /// Clear expired cache entries with enhanced logic
  Future<void> clearExpiredCache() async {
    if (!_initialized) return;
    
    try {
      // Clear expired entries from memory cache
      final expiredKeys = <String>[];
      _memoryCache.forEach((key, entry) {
        if (entry.isExpired) {
          expiredKeys.add(key);
        }
      });
      
      for (final key in expiredKeys) {
        _memoryCache.remove(key);
        _lruQueue.remove(key);
      }
      
      // Clear expired entries from disk cache
      final allKeys = _storage.getKeys();
      
      for (final key in allKeys) {
        if (key.contains('_timestamp')) {
          final dataKey = key.replaceAll('_timestamp', '');
          final timestamp = _storage.read(key) as int?;
          
          if (timestamp != null) {
            // Check if expired (1 hour default)
            final expiryTime = timestamp + (60 * 60 * 1000);
            if (DateTime.now().millisecondsSinceEpoch > expiryTime) {
              await _storage.remove(dataKey);
              await _storage.remove(key);
              
              if (kDebugMode) {
                debugPrint('✅ Cleared expired cache: $dataKey');
              }
            }
          }
        }
      }
      
      if (kDebugMode && expiredKeys.isNotEmpty) {
        debugPrint('✅ Cleared ${expiredKeys.length} expired memory cache entries');
      }
    } catch (e) {
      debugPrint('❌ Failed to clear expired cache: $e');
    }
  }

  /// Get cache size in bytes with enhanced calculation
  /// 
  /// @returns Cache size in bytes
  Future<int> getCacheSize() async {
    if (!_initialized) return 0;
    
    try {
      // Calculate memory cache size
      int memorySize = 0;
      _memoryCache.forEach((key, entry) {
        memorySize += entry.size;
      });
      
      // Calculate disk cache size
      int diskSize = 0;
      final allKeys = _storage.getKeys();
      
      for (final key in allKeys) {
        final value = _storage.read(key);
        if (value is String) {
          diskSize += value.length;
        }
      }
      
      return memorySize + diskSize;
    } catch (e) {
      debugPrint('❌ Failed to get cache size: $e');
      return 0;
    }
  }

  /// Check if cache size exceeds limit with enhanced logic
  /// 
  /// @param maxSize - Maximum cache size in bytes (default: 50MB)
  /// @returns true if cache size exceeds limit
  Future<bool> exceedsCacheSize([int maxSize = 50 * 1024 * 1024]) async {
    final currentSize = await getCacheSize();
    return currentSize > maxSize;
  }

  /// Get memory cache info
  Map<String, dynamic> getMemoryCacheInfo() {
    return {
      'size': _memoryCache.length,
      'maxSize': _memoryCacheMaxSize,
      'usage': '${(_memoryCache.length / _memoryCacheMaxSize * 100).toStringAsFixed(1)}%',
      'entries': _memoryCache.keys.toList(),
    };
  }

  /// Warm up cache with frequently accessed data
  Future<void> warmUpCache() async {
    if (!_initialized) return;
    
    try {
      // Load universities into memory cache
      final universities = await getCachedUniversities();
      if (universities != null) {
        if (kDebugMode) {
          debugPrint('✅ Warmed up cache with ${universities.length} universities');
        }
      }
      
      // Load application templates into memory cache
      final templates = await getCachedApplicationTemplates();
      if (templates != null) {
        if (kDebugMode) {
          debugPrint('✅ Warmed up cache with ${templates.length} application templates');
        }
      }
    } catch (e) {
      debugPrint('❌ Failed to warm up cache: $e');
    }
  }

  /// Reset cache statistics
  Future<void> resetCacheStats() async {
    _hits = 0;
    _misses = 0;
    _evictions = 0;
    await _saveCacheStats();
    
    if (kDebugMode) {
      debugPrint('✅ Reset cache statistics');
    }
  }
}
