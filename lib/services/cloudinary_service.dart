import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../core/constants/cloudinary_config.dart';
import '../core/l10n/app_locale.dart';

class CloudinaryNotConfiguredException implements Exception {
  @override
  String toString() => app.t(
        'لم يُضبط Cloudinary بعد — راجع ملف cloudinary_config.dart',
        'Cloudinary is not configured — edit cloudinary_config.dart',
      );
}

class CloudinaryUploadResult {
  final String secureUrl;
  final String publicId;

  const CloudinaryUploadResult({
    required this.secureUrl,
    required this.publicId,
  });
}

/// رفع ملفات إلى Cloudinary (صور / PDF) عبر Upload preset غير موقّع.
class CloudinaryService {
  CloudinaryService._();
  static final CloudinaryService instance = CloudinaryService._();

  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 90),
      sendTimeout: const Duration(seconds: 90),
    ),
  );

  Future<CloudinaryUploadResult> upload({
    required Uint8List bytes,
    required String fileName,
    required String folder,
    String? contentType,
  }) async {
    if (!CloudinaryConfig.isConfigured) {
      throw CloudinaryNotConfiguredException();
    }

    final lower = fileName.toLowerCase();
    final isPdf = lower.endsWith('.pdf') || (contentType?.contains('pdf') ?? false);
    final resourceType = isPdf ? 'raw' : 'image';
    final url =
        'https://api.cloudinary.com/v1_1/${CloudinaryConfig.cloudName}/$resourceType/upload';

    final formData = FormData.fromMap({
      'upload_preset': CloudinaryConfig.uploadPreset,
      'folder': folder,
      'file': MultipartFile.fromBytes(
        bytes,
        filename: fileName,
      ),
    });

    try {
      final response = await _dio.post<Map<String, dynamic>>(
        url,
        data: formData,
        options: Options(
          validateStatus: (s) => s != null && s < 500,
          responseType: ResponseType.json,
        ),
      );

      final data = response.data;
      if (response.statusCode != 200 || data == null) {
        final err = data?['error'];
        final msg = err is Map ? err['message']?.toString() : response.statusMessage;
        throw Exception(msg ?? 'Cloudinary upload failed (${response.statusCode})');
      }

      final secureUrl = data['secure_url']?.toString();
      final publicId = data['public_id']?.toString();
      if (secureUrl == null || secureUrl.isEmpty) {
        throw Exception(app.t('لم يُرجع Cloudinary رابط الملف', 'Cloudinary returned no file URL'));
      }

      return CloudinaryUploadResult(
        secureUrl: secureUrl,
        publicId: publicId ?? '',
      );
    } on DioException catch (e) {
      final body = e.response?.data;
      if (body is Map && body['error'] is Map) {
        throw Exception(body['error']['message']?.toString() ?? e.message);
      }
      throw Exception('Cloudinary upload error: ${e.message}');
    } catch (e) {
      throw Exception('Failed to upload to Cloudinary: ${e.toString()}');
    }
  }
}
