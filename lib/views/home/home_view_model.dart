import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:image_optimization_app/services/image_service.dart';

class HomeViewModel extends ChangeNotifier {
  final ImageService _imageService = ImageService();

  // The accumulated list of all loaded images so far
  List<Map<String, dynamic>> images = [];

  // Tracks where the next batch should start from
  DocumentSnapshot? lastDocument;

  // Prevents firing multiple fetches at the same time
  bool isLoadingMore = false;

  // Becomes false when a batch returns fewer docs than the limit
  bool hasMore = true;

  // How many documents to load per batch
  final int _limit = 10;

  // Called once when the screen opens
  Future<void> fetchImages() async {
    if (isLoadingMore) return;
    isLoadingMore = true;
    notifyListeners();

    try {
      final result = await _imageService.fetchImagesPaginated(
        limit: _limit,
        lastDocument: null, // first fetch has no cursor
      );

      images = result['images'];
      lastDocument = result['lastDocument'];
      // If we got fewer docs than limit, no more pages exist
      hasMore = result['images'].length == _limit;
    } catch (e) {
      debugPrint('Error fetching images: $e');
    } finally {
      isLoadingMore = false;
      notifyListeners();
    }
  }

  // Called every time the user scrolls near the bottom
  Future<void> fetchMoreImages() async {
    // Guard: do nothing if already loading, no cursor, or nothing left
    if (isLoadingMore || !hasMore || lastDocument == null) return;

    isLoadingMore = true;
    notifyListeners();

    try {
      final result = await _imageService.fetchImagesPaginated(
        limit: _limit,
        lastDocument: lastDocument,
      );

      // APPEND the new batch to the existing list
      images.addAll(result['images']);
      lastDocument = result['lastDocument'];
      hasMore = result['images'].length == _limit;
    } catch (e) {
      debugPrint('Error fetching more images: $e');
    } finally {
      isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<void> clearCache() async {
    await DefaultCacheManager().emptyCache();
    notifyListeners();
  }
}