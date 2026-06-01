import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import '../constants/app_colors.dart';
import '../l10n/app_locale.dart';

class PickedImageBytes {
  final Uint8List bytes;
  final String contentType;
  final String fileName;

  const PickedImageBytes({
    required this.bytes,
    required this.contentType,
    required this.fileName,
  });
}

/// Pick an image from gallery/camera (mobile) or file dialog (web).
class ImagePickUtil {
  ImagePickUtil._();

  static String contentTypeFromFileName(String name) {
    final lower = name.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    return 'image/jpeg';
  }

  static Future<PickedImageBytes?> pickImage(BuildContext context) async {
    if (kIsWeb) {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) return null;
      final file = result.files.first;
      final bytes = file.bytes;
      if (bytes == null) return null;
      final fileName = file.name.isNotEmpty ? file.name : 'photo.jpg';
      return PickedImageBytes(
        bytes: bytes,
        contentType: contentTypeFromFileName(fileName),
        fileName: fileName,
      );
    }

    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: kDarkCard,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library, color: kGold),
              title: Text(
                app.t('من المعرض', 'Gallery'),
                style: GoogleFonts.cairo(color: kTextPrimary),
              ),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: kGold),
              title: Text(
                app.t('الكاميرا', 'Camera'),
                style: GoogleFonts.cairo(color: kTextPrimary),
              ),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
          ],
        ),
      ),
    );
    if (source == null) return null;

    final picked = await ImagePicker().pickImage(source: source, imageQuality: 85);
    if (picked == null) return null;
    final bytes = await picked.readAsBytes();
    final fileName = picked.name.isNotEmpty ? picked.name : 'photo.jpg';
    return PickedImageBytes(
      bytes: bytes,
      contentType: contentTypeFromFileName(fileName),
      fileName: fileName,
    );
  }
}
