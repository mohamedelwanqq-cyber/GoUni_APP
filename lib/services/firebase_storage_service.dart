import 'dart:async';
import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:image/image.dart' as img;

class FirebaseStorageService {
  FirebaseStorageService._();
  static final FirebaseStorageService instance = FirebaseStorageService._();

  final _storage = FirebaseStorage.instance;

  /// ضغط الصورة إلى حجم أصغر (max 2MB)
  static Uint8List _compressImage(Uint8List bytes) {
    try {
      final image = img.decodeImage(bytes);
      if (image == null) return bytes;

      // تغيير الحجم إلى أقصى عرض 1200 بكسل
      final resized = img.copyResize(
        image,
        width: image.width > 1200 ? 1200 : image.width,
        height: image.height > 1200 ? 1200 : image.height,
        interpolation: img.Interpolation.linear,
      );

      // ضغط JPEG إلى 85% جودة
      final compressed = img.encodeJpg(resized, quality: 85);

      print(
        '🗜️ Image compressed: ${(bytes.length / 1024 / 1024).toStringAsFixed(2)} MB → ${(compressed.length / 1024 / 1024).toStringAsFixed(2)} MB',
      );
      return compressed;
    } catch (e) {
      print('⚠️ Compression failed (using original): $e');
      return bytes; // استخدم الأصلية إذا فشل الضغط
    }
  }

  /// رفع ملف إلى Firebase Storage مع ضغط الصور
  /// folder مثلاً: `universities/{uniId}/logos`
  /// returns: download URL
  Future<String> uploadFile({
    required String folder,
    required String fileName,
    required Uint8List bytes,
    String? contentType,
  }) async {
    final path = '$folder/$fileName';
    final isImage = contentType?.startsWith('image/') ?? false;

    print(
      '📤 Firebase Storage: Uploading to $path (${(bytes.length / 1024 / 1024).toStringAsFixed(2)} MB)',
    );

    try {
      // ضغط الصور قبل الرفع
      final uploadBytes = isImage ? _compressImage(bytes) : bytes;
      final ref = _storage.ref(path);

      // رفع مع timeout طويل (3 دقائق)
      final uploadTask = ref.putData(
        uploadBytes,
        SettableMetadata(contentType: contentType ?? 'image/jpeg'),
      );

      // انتظر الرفع مع timeout
      await uploadTask.timeout(
        const Duration(minutes: 3),
        onTimeout: () {
          throw TimeoutException('Upload timeout after 3 minutes', null);
        },
      );

      final url = await ref.getDownloadURL();

      print('✅ Firebase Storage: File uploaded successfully: $url');
      return url;
    } catch (e) {
      print('❌ Firebase Storage upload error: $e');
      throw Exception(
        'Failed to upload file to Firebase Storage: ${e.toString()}',
      );
    }
  }

  /// حذف ملف من Firebase Storage
  Future<void> deleteFile(String fullPath) async {
    try {
      await _storage.ref(fullPath).delete();
      print('🗑️ Firebase Storage: File deleted: $fullPath');
    } catch (e) {
      print('⚠️ Firebase Storage delete error: $e');
      // لا نُرمي exception - حذف اختياري
    }
  }
}
