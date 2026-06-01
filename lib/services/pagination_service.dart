import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Model for paginated results
class PagedResult<T> {
  final List<T> items;
  final DocumentSnapshot? nextCursor;
  final bool hasMore;
  final int totalCount;

  PagedResult({
    required this.items,
    this.nextCursor,
    required this.hasMore,
    required this.totalCount,
  });
}

/// Service for cursor-based pagination in Firestore.
/// 
/// This service provides efficient pagination using Firestore cursors
/// instead of offset-based pagination for better performance.
/// 
/// Example:
/// ```dart
/// final result = await PaginationService.instance.getPage(
///   collection: 'universities',
///   pageSize: 20,
///   orderBy: 'name',
/// );
/// ```
class PaginationService {
  PaginationService._();
  static final PaginationService instance = PaginationService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Get a page of documents from a collection
  /// 
  /// @param collection - Collection name
  /// @param pageSize - Number of items per page (default: 20)
  /// @param lastDoc - Last document from previous page (for pagination)
  /// @param orderBy - Field to order by (default: 'createdAt')
  /// @param descending - Sort order (default: true)
  /// @param filters - Optional filters map
  /// @returns PagedResult with items and pagination info
  Future<PagedResult<Map<String, dynamic>>> getPage({
    required String collection,
    int pageSize = 20,
    DocumentSnapshot? lastDoc,
    String? orderBy,
    bool descending = true,
    Map<String, dynamic>? filters,
  }) async {
    try {
      final stopwatch = Stopwatch()..start();

      Query query = _db.collection(collection);

      // Apply filters
      if (filters != null) {
        for (final entry in filters.entries) {
          if (entry.value is List) {
            query = query.where(entry.key, whereIn: entry.value);
          } else if (entry.value != null) {
            query = query.where(entry.key, isEqualTo: entry.value);
          }
        }
      }

      // Apply ordering
      final orderField = orderBy ?? 'createdAt';
      query = query.orderBy(orderField, descending: descending);

      // Apply pagination cursor
      if (lastDoc != null) {
        query = query.startAfterDocument(lastDoc);
      }

      // Apply limit
      query = query.limit(pageSize + 1); // Get one extra to check if more exists

      final snapshot = await query.get();

      stopwatch.stop();

      // Extract items
      final items = snapshot.docs.map((doc) => doc.data()).toList();

      // Check if more data exists
      final hasMore = snapshot.docs.length > pageSize;
      if (hasMore) {
        items.removeLast(); // Remove the extra item
      }

      // Get next cursor
      DocumentSnapshot? nextCursor;
      if (hasMore && snapshot.docs.isNotEmpty) {
        nextCursor = snapshot.docs.last;
      }

      // Get total count (estimate)
      final totalCount = await _getCount(collection, filters);

      final result = PagedResult<Map<String, dynamic>>(
        items: items,
        nextCursor: nextCursor,
        hasMore: hasMore,
        totalCount: totalCount,
      );

      if (kDebugMode) {
        debugPrint('📄 Page loaded in ${stopwatch.elapsedMilliseconds}ms');
        debugPrint('📄 Items: ${items.length}, Has more: $hasMore');
      }

      return result;
    } catch (e) {
      debugPrint('❌ Failed to get page: $e');
      return PagedResult<Map<String, dynamic>>(
        items: [],
        nextCursor: null,
        hasMore: false,
        totalCount: 0,
      );
    }
  }

  /// Get estimated count of documents in a collection
  /// 
  /// @param collection - Collection name
  /// @param filters - Optional filters
  /// @returns Estimated count
  Future<int> _getCount(String collection, Map<String, dynamic>? filters) async {
    try {
      // Firestore doesn't have a direct count() method
      // This is an estimation using aggregation query
      Query query = _db.collection(collection);

      if (filters != null) {
        for (final entry in filters.entries) {
          if (entry.value is List) {
            query = query.where(entry.key, whereIn: entry.value);
          } else if (entry.value != null) {
            query = query.where(entry.key, isEqualTo: entry.value);
          }
        }
      }

      // Count query (limited to avoid high costs)
      final snapshot = await query.limit(1000).get();
      return snapshot.docs.length;
    } catch (e) {
      debugPrint('❌ Failed to get count: $e');
      return 0;
    }
  }

  /// Get first page
  /// 
  /// @param collection - Collection name
  /// @param pageSize - Number of items per page
  /// @param orderBy - Field to order by
  /// @param descending - Sort order
  /// @returns First page of results
  Future<PagedResult<Map<String, dynamic>>> getFirstPage({
    required String collection,
    int pageSize = 20,
    String? orderBy,
    bool descending = true,
    Map<String, dynamic>? filters,
  }) async {
    return getPage(
      collection: collection,
      pageSize: pageSize,
      orderBy: orderBy,
      descending: descending,
      filters: filters,
    );
  }

  /// Get next page
  /// 
  /// @param collection - Collection name
  /// @param pageSize - Number of items per page
  /// @param lastDoc - Last document from current page
  /// @param orderBy - Field to order by
  /// @param descending - Sort order
  /// @returns Next page of results
  Future<PagedResult<Map<String, dynamic>>> getNextPage({
    required String collection,
    required DocumentSnapshot lastDoc,
    int pageSize = 20,
    String? orderBy,
    bool descending = true,
    Map<String, dynamic>? filters,
  }) async {
    return getPage(
      collection: collection,
      pageSize: pageSize,
      lastDoc: lastDoc,
      orderBy: orderBy,
      descending: descending,
      filters: filters,
    );
  }

  /// Load more items (infinite scroll)
  /// 
  /// @param collection - Collection name
  /// @param pageSize - Number of items per page
  /// @param currentItems - Current items list
  /// @param lastDoc - Last document from current page
  /// @param orderBy - Field to order by
  /// @param descending - Sort order
  /// @returns Updated list with new items
  Future<List<Map<String, dynamic>>> loadMore({
    required String collection,
    int pageSize = 20,
    required List<Map<String, dynamic>> currentItems,
    DocumentSnapshot? lastDoc,
    String? orderBy,
    bool descending = true,
    Map<String, dynamic>? filters,
  }) async {
    try {
      final result = await getPage(
        collection: collection,
        pageSize: pageSize,
        lastDoc: lastDoc,
        orderBy: orderBy,
        descending: descending,
        filters: filters,
      );

      if (result.items.isEmpty) {
        return currentItems;
      }

      // Append new items to current list
      final updatedItems = List<Map<String, dynamic>>.from(currentItems);
      updatedItems.addAll(result.items);

      return updatedItems;
    } catch (e) {
      debugPrint('❌ Failed to load more: $e');
      return currentItems;
    }
  }

  /// Refresh page (reload current page)
  /// 
  /// @param collection - Collection name
  /// @param pageSize - Number of items per page
  /// @param orderBy - Field to order by
  /// @param descending - Sort order
  /// @returns First page of results
  Future<PagedResult<Map<String, dynamic>>> refresh({
    required String collection,
    int pageSize = 20,
    String? orderBy,
    bool descending = true,
    Map<String, dynamic>? filters,
  }) async {
    return getFirstPage(
      collection: collection,
      pageSize: pageSize,
      orderBy: orderBy,
      descending: descending,
      filters: filters,
    );
  }
}
