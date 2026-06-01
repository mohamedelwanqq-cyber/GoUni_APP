import 'dart:io';
import 'dart:typed_data';

import '../core/l10n/app_strings.dart';
import 'cloudinary_service.dart';

class StorageService {
  StorageService._();
  static final StorageService instance = StorageService._();

  /// Upload university image (logo, cover, or gallery)
  /// Returns the download URL
  Future<String> uploadUniversityImage({
    required dynamic image, // File for mobile, Uint8List for web
    required String universityId,
    required String type, // 'logo', 'cover', or 'gallery'
    String? fileName,
  }) async {
    debugPrint('[STORAGE] Starting uploadUniversityImage using Cloudinary');
    try {
      // Convert image to bytes
      Uint8List bytes;
      if (image is Uint8List) {
        bytes = image;
      } else if (image is File) {
        bytes = await image.readAsBytes();
      } else {
        throw Exception('Invalid image type');
      }

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final name = fileName ?? '${type}_$timestamp';
      final folder = 'universities/$universityId/$type';
      debugPrint('[STORAGE] Folder: $folder, FileName: $name');

      final result = await CloudinaryService.instance.upload(
        bytes: bytes,
        fileName: name,
        folder: folder,
        contentType: 'image/jpeg',
      );
      debugPrint('[STORAGE] Cloudinary returned URL: ${result.secureUrl}');
      return result.secureUrl;
    } catch (e) {
      debugPrint('[STORAGE] Error uploading university image: $e');
      throw Exception('Failed to upload image: $e');
    }
  }

  /// Upload student document or receipt
  /// Returns the download URL
  Future<String> uploadStudentDocument({
    required dynamic data, // File for mobile, Uint8List for web
    required String studentId,
    required String documentType, // 'receipt', 'document', etc.
    String? fileName,
  }) async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final name = fileName ?? '${documentType}_$timestamp';
      final path = 'students/$studentId/$documentType/$name';

      final ref = _storage.ref().child(path);

      if (kIsWeb) {
        // Web: upload bytes
        if (data is Uint8List) {
          final metadata = SettableMetadata(contentType: 'image/jpeg');
          await ref.putData(data, metadata);
        } else {
          throw UnimplementedError('Web requires Uint8List for image upload');
        }
      } else {
        // Mobile: upload file
        if (data is File) {
          final metadata = SettableMetadata(contentType: 'image/jpeg');
          await ref.putFile(data, metadata);
        } else {
          throw UnimplementedError('Mobile requires File for image upload');
        }
      }

      final url = await ref.getDownloadURL();
      debugPrint('Document uploaded successfully: $url');
      return url;
    } catch (e) {
      debugPrint('Error uploading student document: $e');
      throw Exception('Failed to upload document');
    }
  }

  /// Delete image from Firebase Storage
  Future<void> deleteImage(String url) async {
    try {
      final ref = _storage.refFromURL(url);
      await ref.delete();
      debugPrint('Image deleted successfully: $url');
    } catch (e) {
      debugPrint('Error deleting image: $e');
      throw Exception('Failed to delete image');
    }
  }

  /// Get download URL for a given path
  Future<String> getDownloadURL(String path) async {
    try {
      final ref = _storage.ref().child(path);
      final url = await ref.getDownloadURL();
      return url;
    } catch (e) {
      debugPrint('Error getting download URL: $e');
      throw Exception('Failed to get download URL');
    }
  }
}
