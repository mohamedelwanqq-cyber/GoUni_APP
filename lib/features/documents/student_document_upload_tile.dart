import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/image_pick_util.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/utils/document_display.dart';
import '../../services/document_service.dart';
import '../../shared/widgets/scene_3d.dart';
import '../../shared/widgets/design_system.dart';

/// Document row with upload button (image/PDF) for students.
class StudentDocumentUploadTile extends StatefulWidget {
  final String documentId;
  final Map<String, dynamic> data;

  const StudentDocumentUploadTile({
    super.key,
    required this.documentId,
    required this.data,
  });

  @override
  State<StudentDocumentUploadTile> createState() => _StudentDocumentUploadTileState();
}

class _StudentDocumentUploadTileState extends State<StudentDocumentUploadTile> {
  bool _uploading = false;

  String get _status => widget.data['status']?.toString() ?? 'missing';
  bool get _hasFile => (widget.data['fileUrl']?.toString() ?? '').isNotEmpty;
  bool get _isPdf {
    final url = widget.data['fileUrl']?.toString().toLowerCase() ?? '';
    return url.endsWith('.pdf') || url.contains('/raw/upload') && url.contains('.pdf');
  }

  Future<void> _openFileUrl() async {
    final url = widget.data['fileUrl']?.toString();
    if (url == null || url.isEmpty) return;
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _pickAndUpload() async {
    setState(() => _uploading = true);
    try {
      Uint8List? bytes;
      String fileName = 'upload.jpg';
      String contentType = 'image/jpeg';

      if (kIsWeb) {
        final result = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
          withData: true,
        );
        if (result == null || result.files.isEmpty) return;
        final file = result.files.first;
        bytes = file.bytes;
        fileName = file.name;
        contentType = fileName.toLowerCase().endsWith('.pdf') ? 'application/pdf' : 'image/jpeg';
      } else {
        final picked = await ImagePickUtil.pickImage(context);
        if (picked == null) return;
        bytes = picked.bytes;
        fileName = picked.fileName;
        contentType = picked.contentType;
      }

      if (bytes == null) return;

      await DocumentService.instance.uploadDocumentFile(
        documentId: widget.documentId,
        fileName: fileName,
        bytes: bytes,
        contentType: contentType,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              app.t('تم رفع المستند بنجاح', 'Document uploaded'),
              style: GoogleFonts.cairo(),
            ),
            backgroundColor: kGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$e', style: GoogleFonts.cairo()),
            backgroundColor: kRed,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = documentDisplayTitle(widget.data);
    final emoji = widget.data['emoji']?.toString() ?? '📄';
    final note = widget.data['note']?.toString() ?? '';

    Color border;
    String statusLabel;
    switch (_status) {
      case 'done':
        border = kGreen;
        statusLabel = app.t('تم ✓', 'Done ✓');
        break;
      case 'review':
        border = kOrange;
        statusLabel = app.t('مراجعة', 'Review');
        break;
      case 'uploaded':
        border = Colors.blue;
        statusLabel = app.t('مرفوع ↑', 'Uploaded ↑');
        break;
      default:
        border = kRed;
        statusLabel = app.t('ناقص !', 'Missing !');
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card3D(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(emoji, style: const TextStyle(fontSize: 32)),
                const Spacer(),
                AppStatusBadge(label: statusLabel, color: border),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              name,
              style: GoogleFonts.cairo(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: kTextPrimary,
              ),
              textAlign: TextAlign.start,
            ),
            if (note.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  note,
                  style: GoogleFonts.cairo(fontSize: 12, color: kTextSecondary),
                  textAlign: TextAlign.start,
                ),
              ),
            if (_hasFile) ...[
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: _isPdf
                      ? ListTile(
                          tileColor: kSurface3D,
                          leading: const Icon(Icons.picture_as_pdf, color: kRed),
                          title: Text(
                            app.t('ملف PDF مرفوع', 'PDF uploaded'),
                            style: GoogleFonts.cairo(fontSize: 13, color: kTextPrimary),
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.open_in_new, color: kGold),
                            onPressed: _openFileUrl,
                          ),
                        )
                      : GestureDetector(
                          onTap: _openFileUrl,
                          child: Image.network(
                            widget.data['fileUrl']!.toString(),
                            height: 160,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => Container(
                              height: 80,
                              color: kSurface3D,
                              alignment: Alignment.center,
                              child: TextButton.icon(
                                onPressed: _openFileUrl,
                                icon: const Icon(Icons.open_in_new, size: 16, color: kGold),
                                label: Text(
                                  app.t('عرض الملف', 'View file'),
                                  style: GoogleFonts.cairo(fontSize: 11, color: kGold),
                                ),
                              ),
                            ),
                          ),
                        ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            AppGoldButton(
              label: _uploading
                  ? app.t('جاري الرفع...', 'Uploading...')
                  : _hasFile
                      ? app.t('استبدال الملف', 'Replace file')
                      : app.t('رفع صورة', 'Upload photo'),
              loading: _uploading,
              onPressed: _uploading ? null : _pickAndUpload,
              icon: Icons.cloud_upload_outlined,
            ),
          ],
        ),
      ),
    );
  }
}
