import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/constants/app_colors.dart';
import '../../core/l10n/app_locale.dart';
import '../../services/cloudinary_service.dart';
import '../../services/university_service.dart';
import '../../shared/widgets/go_uni_app_bar.dart';

class MajorDraft {
  String nameAr;
  String nameEn;
  String fees;
  String serviceFee;
  String minScore;

  MajorDraft({
    this.nameAr = '',
    this.nameEn = '',
    this.fees = '',
    this.serviceFee = '',
    this.minScore = '',
  });
}

/// Admin: add or edit university with logo, cover, gallery, and per-college min score.
class AddUniversityScreen extends StatefulWidget {
  final String? universityId;

  const AddUniversityScreen({super.key, this.universityId});

  @override
  State<AddUniversityScreen> createState() => _AddUniversityScreenState();
}

class _AddUniversityScreenState extends State<AddUniversityScreen> {
  final _nameAr = TextEditingController();
  final _nameEn = TextEditingController();
  final _cityAr = TextEditingController();
  final _cityEn = TextEditingController();
  final _countryAr = TextEditingController(text: 'مصر');
  final _countryEn = TextEditingController(text: 'Egypt');
  final _descAr = TextEditingController();
  final _descEn = TextEditingController();
  final _website = TextEditingController();

  final _majorNameAr = TextEditingController();
  final _majorNameEn = TextEditingController();
  final _majorFees = TextEditingController();
  final _majorServiceFee = TextEditingController();
  final _majorMinScore = TextEditingController();
  final _defaultServiceFee = TextEditingController();

  String _type = 'خاصة';
  final List<MajorDraft> _majors = [];
  bool _saving = false;
  bool _loadingDoc = false;
  String? _saveProgress;
  String? _errorMessage;
  
  // Image upload
  final ImagePicker _imagePicker = ImagePicker();
  String? _logoUrl;
  String? _coverUrl;
  File? _logoFile;
  File? _coverFile;
  Uint8List? _logoBytes;
  Uint8List? _coverBytes;
  bool _uploadingLogo = false;
  bool _uploadingCover = false;

  bool get _isEdit => widget.universityId != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) _loadUniversity();
  }

  Future<void> _loadUniversity() async {
    setState(() => _loadingDoc = true);
    try {
      final snap = await FirebaseFirestore.instance
          .collection('universities')
          .doc(widget.universityId)
          .get();
      final data = snap.data();
      if (data == null || !mounted) return;
      _nameAr.text = data['nameAr']?.toString() ?? data['name']?.toString() ?? '';
      _nameEn.text = data['nameEn']?.toString() ?? '';
      _cityAr.text = data['cityAr']?.toString() ?? data['city']?.toString() ?? '';
      _cityEn.text = data['cityEn']?.toString() ?? '';
      _countryAr.text = data['countryAr']?.toString() ?? data['country']?.toString() ?? 'مصر';
      _countryEn.text = data['countryEn']?.toString() ?? 'Egypt';
      _descAr.text = data['descriptionAr']?.toString() ?? data['description']?.toString() ?? '';
      _descEn.text = data['descriptionEn']?.toString() ?? '';
      _website.text = data['website']?.toString() ?? '';
      _defaultServiceFee.text = data['serviceFee']?.toString() ?? '';
      _type = data['type']?.toString() ?? 'خاصة';
      _logoUrl = data['logoUrl']?.toString();
      _coverUrl = data['coverUrl']?.toString();
      _majors.clear();
      final rawMajors = data['majors'];
      if (rawMajors is List) {
        for (final m in rawMajors) {
          if (m is! Map) continue;
          _majors.add(MajorDraft(
            nameAr: m['nameAr']?.toString() ?? m['name']?.toString() ?? '',
            nameEn: m['nameEn']?.toString() ?? '',
            fees: m['fees']?.toString() ?? '',
            serviceFee: m['serviceFee']?.toString() ?? '',
            minScore: m['minScore']?.toString() ?? '',
          ));
        }
      }
      setState(() {});
    } finally {
      if (mounted) setState(() => _loadingDoc = false);
    }
  }

  Future<void> _pickLogoImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      if (image != null && mounted) {
        if (kIsWeb) {
          final bytes = await image.readAsBytes();
          setState(() {
            _logoBytes = bytes;
            _logoUrl = null; // Reset URL when new file is picked
          });
        } else {
          setState(() {
            _logoFile = File(image.path);
            _logoUrl = null; // Reset URL when new file is picked
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('فشل اختيار الصورة: $e'), backgroundColor: kRed),
        );
      }
    }
  }

  Future<void> _pickCoverImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        maxHeight: 600,
        imageQuality: 85,
      );
      if (image != null && mounted) {
        if (kIsWeb) {
          final bytes = await image.readAsBytes();
          setState(() {
            _coverBytes = bytes;
            _coverUrl = null; // Reset URL when new file is picked
          });
        } else {
          setState(() {
            _coverFile = File(image.path);
            _coverUrl = null; // Reset URL when new file is picked
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('فشل اختيار الصورة: $e'), backgroundColor: kRed),
        );
      }
    }
  }

  Future<String?> _uploadImage(dynamic image, String path) async {
    debugPrint('[UPLOAD] Starting upload for path: $path');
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

      // Extract type from path (logo or cover)
      final type = path.contains('logo') ? 'logo' : 'cover';
      final uniId = _isEdit ? widget.universityId! : DateTime.now().millisecondsSinceEpoch.toString();
      final fileName = '${type}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final folder = 'universities/$uniId';

      debugPrint('[UPLOAD] Using CloudinaryService');
      debugPrint('[UPLOAD] Folder: $folder, FileName: $fileName');
      final result = await CloudinaryService.instance.upload(
        bytes: bytes,
        fileName: fileName,
        folder: folder,
        contentType: 'image/jpeg',
      );
      debugPrint('[UPLOAD] Cloudinary returned URL: ${result.secureUrl}');
      return result.secureUrl;
    } catch (e) {
      debugPrint('[UPLOAD] Error uploading image: $e');
      return null;
    }
  }

  @override
  void dispose() {
    _nameAr.dispose();
    _nameEn.dispose();
    _cityAr.dispose();
    _cityEn.dispose();
    _countryAr.dispose();
    _countryEn.dispose();
    _descAr.dispose();
    _descEn.dispose();
    _website.dispose();
    _majorNameAr.dispose();
    _majorNameEn.dispose();
    _majorFees.dispose();
    _majorServiceFee.dispose();
    _majorMinScore.dispose();
    _defaultServiceFee.dispose();
    super.dispose();
  }

  bool _validateMajorInputs() {
    if (_majorMinScore.text.isNotEmpty) {
      final s = int.tryParse(_majorMinScore.text.trim());
      if (s == null || s < 0 || s > 100) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(app.t('الحد الأدنى من 0 إلى 100', 'Min score must be 0–100'))),
        );
        return false;
      }
    }
    if (_majorFees.text.isNotEmpty) {
      final f = int.tryParse(_majorFees.text.trim());
      if (f == null || f < 0 || f > 9999999) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(app.t('مصاريف غير صحيحة', 'Invalid fees'))),
        );
        return false;
      }
    }
    if (_majorServiceFee.text.isNotEmpty) {
      final f = int.tryParse(_majorServiceFee.text.trim());
      if (f == null || f < 0 || f > 9999999) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(app.t('رسوم التقديم غير صحيحة', 'Invalid service fee'))),
        );
        return false;
      }
    }
    return true;
  }

  void _addMajor() {
    if (_majorNameAr.text.trim().isEmpty) return;
    if (!_validateMajorInputs()) return;
    setState(() {
      _majors.add(MajorDraft(
        nameAr: _majorNameAr.text.trim(),
        nameEn: _majorNameEn.text.trim(),
        fees: _majorFees.text.trim(),
        serviceFee: _majorServiceFee.text.trim(),
        minScore: _majorMinScore.text.trim(),
      ));
      _majorNameAr.clear();
      _majorNameEn.clear();
      _majorFees.clear();
      _majorServiceFee.clear();
      _majorMinScore.clear();
    });
  }

  List<Map<String, dynamic>> _majorsPayload() {
    return _majors.map((m) {
      final fees = UniversityService.parseMoney(m.fees);
      final serviceFee = UniversityService.parseMoney(m.serviceFee);
      final minScore = UniversityService.parsePercent(m.minScore);
      return {
        'name': m.nameAr,
        'nameAr': m.nameAr,
        'nameEn': m.nameEn.isNotEmpty ? m.nameEn : m.nameAr,
        if (fees != null) 'fees': fees,
        if (serviceFee != null) 'serviceFee': serviceFee,
        if (minScore != null) 'minScore': minScore,
      };
    }).toList();
  }

  Map<String, dynamic> _universityPayload(List<Map<String, dynamic>> majors, int? tMin, int? tMax) {
    final nameAr = _nameAr.text.trim();
    final nameEn = _nameEn.text.trim();
    final cityAr = _cityAr.text.trim();
    final cityEn = _cityEn.text.trim();
    final data = <String, dynamic>{
      'name': nameAr,
      'nameAr': nameAr,
      'nameEn': nameEn.isNotEmpty ? nameEn : nameAr,
      'city': cityAr,
      'cityAr': cityAr,
      'cityEn': cityEn.isNotEmpty ? cityEn : cityAr,
      'country': _countryAr.text.trim(),
      'countryAr': _countryAr.text.trim(),
      'countryEn': _countryEn.text.trim().isNotEmpty ? _countryEn.text.trim() : 'Egypt',
      'description': _descAr.text.trim(),
      'descriptionAr': _descAr.text.trim(),
      'descriptionEn': _descEn.text.trim(),
      'type': _type,
      'majors': majors,
      'emoji': _type == 'دولية' ? '🌍' : '🏛️',
      'updatedAt': FieldValue.serverTimestamp(),
    };
    final site = _website.text.trim();
    if (site.isNotEmpty) {
      data['website'] = site;
    } else if (_isEdit) {
      data['website'] = FieldValue.delete();
    }
    final uniServiceFee = UniversityService.parseMoney(_defaultServiceFee.text.trim());
    if (uniServiceFee != null) {
      data['serviceFee'] = uniServiceFee;
    } else if (_isEdit) {
      data['serviceFee'] = FieldValue.delete();
    }
    if (tMin != null) {
      data['tuitionMin'] = tMin;
    } else if (_isEdit) {
      data['tuitionMin'] = FieldValue.delete();
    }
    if (tMax != null) {
      data['tuitionMax'] = tMax;
    } else if (_isEdit) {
      data['tuitionMax'] = FieldValue.delete();
    }
    if (_logoUrl != null) {
      data['logoUrl'] = _logoUrl;
    }
    if (_coverUrl != null) {
      data['coverUrl'] = _coverUrl;
    }
    if (!_isEdit) {
      data['active'] = true;
      data['createdAt'] = FieldValue.serverTimestamp();
    }
    return data;
  }

  Future<void> _save() async {
    debugPrint('[SAVE] Starting save process');
    if (_nameAr.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(app.t('أدخل اسم الجامعة بالعربي', 'Enter university name in Arabic'))),
      );
      return;
    }
    if (_majors.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(app.t('أضف كلية واحدة على الأقل', 'Add at least one college'))),
      );
      return;
    }
    setState(() {
      _saving = true;
      _saveProgress = app.t('جاري رفع الصور...', 'Uploading images...');
      _errorMessage = null;
    });
    debugPrint('[SAVE] Loading state set to true');
    try {
      // Upload logo image if selected
      if (_logoFile != null || _logoBytes != null) {
        debugPrint('[SAVE] Logo image detected, starting upload');
        final uniId = _isEdit ? widget.universityId! : DateTime.now().millisecondsSinceEpoch.toString();
        final logoPath = 'universities/$uniId/logo_${DateTime.now().millisecondsSinceEpoch}.jpg';
        debugPrint('[SAVE] Logo path: $logoPath');
        final image = kIsWeb ? _logoBytes : _logoFile;
        debugPrint('[SAVE] Calling _uploadImage for logo');
        final logoUrl = await _uploadImage(image!, logoPath);
        debugPrint('[SAVE] Logo upload completed, URL: $logoUrl');
        if (logoUrl != null) {
          _logoUrl = logoUrl;
          debugPrint('[SAVE] Logo URL set successfully');
        } else {
          throw Exception(app.t('فشل رفع صورة الشعار', 'Failed to upload logo'));
        }
      } else {
        debugPrint('[SAVE] No logo image to upload');
      }
      
      // Upload cover image if selected
      if (_coverFile != null || _coverBytes != null) {
        debugPrint('[SAVE] Cover image detected, starting upload');
        final uniId = _isEdit ? widget.universityId! : DateTime.now().millisecondsSinceEpoch.toString();
        final coverPath = 'universities/$uniId/cover_${DateTime.now().millisecondsSinceEpoch}.jpg';
        debugPrint('[SAVE] Cover path: $coverPath');
        final image = kIsWeb ? _coverBytes : _coverFile;
        debugPrint('[SAVE] Calling _uploadImage for cover');
        final coverUrl = await _uploadImage(image!, coverPath);
        debugPrint('[SAVE] Cover upload completed, URL: $coverUrl');
        if (coverUrl != null) {
          _coverUrl = coverUrl;
          debugPrint('[SAVE] Cover URL set successfully');
        } else {
          throw Exception(app.t('فشل رفع صورة الغلاف', 'Failed to upload cover'));
        }
      } else {
        debugPrint('[SAVE] No cover image to upload');
      }

      setState(() => _saveProgress = app.t('جاري حفظ البيانات...', 'Saving data...'));
      debugPrint('[SAVE] Progress updated to "Saving data..."');

      final majors = _majorsPayload();
      debugPrint('[SAVE] Majors payload created');
      final (tMin, tMax) = _tuitionFromMajors(majors);
      debugPrint('[SAVE] Tuition range: min=$tMin, max=$tMax');

      if (_isEdit) {
        debugPrint('[SAVE] Updating existing university');
        await FirebaseFirestore.instance
            .collection('universities')
            .doc(widget.universityId)
            .update(_universityPayload(majors, tMin, tMax));
        debugPrint('[SAVE] University updated successfully');
      } else {
        debugPrint('[SAVE] Creating new university');
        await FirebaseFirestore.instance
            .collection('universities')
            .add(_universityPayload(majors, tMin, tMax));
        debugPrint('[SAVE] University created successfully');
      }

      if (!mounted) return;
      setState(() => _saving = false);
      debugPrint('[SAVE] Loading state set to false');
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEdit
                ? app.t('تم تحديث الجامعة', 'University updated')
                : app.t('تم حفظ الجامعة', 'University saved'),
          ),
          backgroundColor: kGreen,
        ),
      );
    } catch (e) {
      debugPrint('[SAVE] Error: $e');
      if (mounted) {
        setState(() {
          _saving = false;
          _errorMessage = e.toString();
        });
      }
    }
  }

  (int?, int?) _tuitionFromMajors(List<Map<String, dynamic>> majors) {
    int? minF;
    int? maxF;
    for (final m in majors) {
      final f = m['fees'];
      final n = f is num ? f.toInt() : int.tryParse(f?.toString() ?? '');
      if (n == null) continue;
      minF = minF == null ? n : (n < minF ? n : minF);
      maxF = maxF == null ? n : (n > maxF ? n : maxF);
    }
    return (minF, maxF);
  }

  @override
  Widget build(BuildContext context) {
    if (_loadingDoc) {
      return Scaffold(
        backgroundColor: app.bg,
        appBar: GoUniAppBar(title: app.t('تعديل جامعة', 'Edit university')),
        body: const Center(child: CircularProgressIndicator(color: kNavy)),
      );
    }
    return Scaffold(
      backgroundColor: app.bg,
      appBar: GoUniAppBar(
        title: _isEdit ? app.t('تعديل جامعة', 'Edit university') : app.t('إضافة جامعة', 'Add University'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _sectionTitle(app.t('بيانات الجامعة', 'University info')),
            Text(
              app.t('العربية', 'Arabic'),
              style: GoogleFonts.cairo(fontWeight: FontWeight.w700, color: app.subText, fontSize: 12),
            ),
            _field(_nameAr, app.t('اسم الجامعة (عربي)', 'University name (Arabic)'), Icons.school_outlined),
            _field(_cityAr, app.t('المدينة (عربي)', 'City (Arabic)'), Icons.location_on_outlined),
            _field(_countryAr, app.t('الدولة (عربي)', 'Country (Arabic)'), Icons.public_outlined),
            _field(_descAr, app.t('الوصف (عربي)', 'Description (Arabic)'), Icons.description_outlined, maxLines: 4),
            const SizedBox(height: 12),
            Text(
              app.t('English', 'English'),
              style: GoogleFonts.cairo(fontWeight: FontWeight.w700, color: app.subText, fontSize: 12),
            ),
            _field(_nameEn, app.t('University name (English)', 'University name (English)'), Icons.school_outlined),
            _field(_cityEn, app.t('City (English)', 'City (English)'), Icons.location_on_outlined),
            _field(_countryEn, app.t('Country (English)', 'Country (English)'), Icons.public_outlined),
            _field(_descEn, app.t('Description (English)', 'Description (English)'), Icons.description_outlined, maxLines: 4),
            _field(_website, app.t('الموقع (اختياري)', 'Website (optional)'), Icons.language_outlined),
            const SizedBox(height: 8),
            Text(app.t('نوع الجامعة', 'University type'), style: GoogleFonts.cairo(fontWeight: FontWeight.w600)),
            Wrap(
              spacing: 4,
              children: [
                _typeRadio('خاصة', app.t('خاصة', 'Private')),
                _typeRadio('أهلية', app.t('أهلية', 'National')),
                _typeRadio('دولية', app.t('دولية', 'International')),
              ],
            ),
            const SizedBox(height: 20),
            _sectionTitle(app.t('صور الجامعة', 'University images')),
            _imageUploadSection(),
            const SizedBox(height: 20),
            _sectionTitle(app.t('الكليات / التخصصات', 'Colleges & majors')),
            _field(
              _defaultServiceFee,
              app.t(
                'رسوم تقديم افتراضية للجامعة (جنيه) — تُستخدم إن لم تُحدَّد لكل كلية',
                'Default application fee (EGP) — used when a college has no fee set',
              ),
              Icons.receipt_long_outlined,
              type: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(7),
              ],
            ),
            Text(
              app.t('الحد الأدنى للمجموع يُحدَّد لكل كلية', 'Min score is set per college'),
              style: GoogleFonts.cairo(fontSize: 12, color: app.subText),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: app.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: app.border),
              ),
              child: Column(
                children: [
                  _field(_majorNameAr, app.t('اسم الكلية (عربي)', 'College name (Arabic)'), Icons.menu_book_outlined),
                  _field(_majorNameEn, app.t('College name (English)', 'College name (English)'), Icons.menu_book_outlined),
                  Row(
                    children: [
                      Expanded(
                        child: _field(
                          _majorFees,
                          app.t('مصاريف الجامعة/سنة', 'University fees/year'),
                          Icons.payments_outlined,
                          type: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(7),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _field(
                          _majorServiceFee,
                          app.t('رسوم تقديم GoUni', 'GoUni service fee'),
                          Icons.receipt_long_outlined,
                          type: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(7),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: _field(
                          _majorMinScore,
                          app.t('الحد الأدنى %', 'Min score %'),
                          Icons.grade_outlined,
                          type: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(3),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _addMajor,
                      icon: const Icon(Icons.add, color: kNavy),
                      label: Text(app.t('إضافة كلية', 'Add college'), style: GoogleFonts.cairo(color: kNavy)),
                      style: OutlinedButton.styleFrom(side: const BorderSide(color: kNavy)),
                    ),
                  ),
                ],
              ),
            ),
            if (_majors.isNotEmpty) ...[
              const SizedBox(height: 10),
              ..._majors.asMap().entries.map((e) {
                final m = e.value;
                final min = UniversityService.parsePercent(m.minScore);
                final fees = UniversityService.parseMoney(m.fees);
                final serviceFee = UniversityService.parseMoney(m.serviceFee);
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: kNavy.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: app.border),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => setState(() => _majors.removeAt(e.key)),
                        icon: const Icon(Icons.delete_outline, color: kRed, size: 20),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${m.nameAr}${m.nameEn.isNotEmpty ? ' / ${m.nameEn}' : ''}',
                              style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
                            ),
                            Text(
                              '${app.t('حد أدنى', 'Min')}: ${min ?? "—"}% · ${fees ?? "—"} ${app.t("ج/سنة", "EGP/yr")}${serviceFee != null ? ' · ${app.t("تقديم", "Apply")}: $serviceFee' : ''}',
                              style: GoogleFonts.cairo(fontSize: 12, color: app.subText),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
            const SizedBox(height: 28),
            if (_errorMessage != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: kRed.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: kRed.withValues(alpha: 0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.error_outline, color: kRed, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          app.t('حدث خطأ', 'Error occurred'),
                          style: GoogleFonts.cairo(
                            fontWeight: FontWeight.w700,
                            color: kRed,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _errorMessage!,
                      style: GoogleFonts.cairo(
                        fontSize: 13,
                        color: kTextSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _save,
                            icon: const Icon(Icons.refresh, size: 18),
                            label: Text(
                              app.t('إعادة المحاولة', 'Retry'),
                              style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: kRed,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => setState(() => _errorMessage = null),
                            icon: const Icon(Icons.close, size: 18),
                            label: Text(
                              app.t('إغلاق', 'Close'),
                              style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: kTextSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              )
            else if (_saving)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: kGold.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: kGold.withValues(alpha: 0.3)),
                ),
                child: Column(
                  children: [
                    const CircularProgressIndicator(color: kGold),
                    const SizedBox(height: 16),
                    Text(
                      _saveProgress ?? app.t('جاري الحفظ...', 'Saving...'),
                      style: GoogleFonts.cairo(
                        fontWeight: FontWeight.w600,
                        color: kTextPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () => setState(() => _saving = false),
                      icon: const Icon(Icons.close, size: 18),
                      label: Text(
                        app.t('إلغاء', 'Cancel'),
                        style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: kTextSecondary,
                      ),
                    ),
                  ],
                ),
              )
            else
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kGold,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text(
                    _isEdit
                        ? app.t('حفظ التعديلات', 'Save changes')
                        : app.t('حفظ الجامعة والكليات', 'Save university & colleges'),
                    style: GoogleFonts.cairo(fontWeight: FontWeight.w800, color: kNavy, fontSize: 16),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _typeRadio(String value, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Radio<String>(
          value: value,
          groupValue: _type,
          onChanged: (v) => setState(() => _type = v!),
          activeColor: kNavy,
        ),
        Text(label, style: GoogleFonts.cairo(fontSize: 13)),
      ],
    );
  }

  Widget _sectionTitle(String t) {
    return Text(
      t,
      style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.w800, color: kNavy),
      textAlign: TextAlign.start,
    );
  }

  Widget _field(
    TextEditingController c,
    String hint,
    IconData icon, {
    TextInputType? type,
    int maxLines = 1,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: c,
        keyboardType: type,
        maxLines: maxLines,
        inputFormatters: inputFormatters,
        textAlign: TextAlign.start,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.cairo(fontSize: 14),
          prefixIcon: Icon(icon, color: kNavy, size: 22),
          filled: true,
          fillColor: app.card,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: app.border)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: app.border)),
        ),
      ),
    );
  }

  Widget _imageUploadSection() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: app.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: app.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Logo Image
          Text(
            app.t('شعار الجامعة (Logo)', 'University Logo'),
            style: GoogleFonts.cairo(fontWeight: FontWeight.w700, color: kNavy, fontSize: 14),
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: _pickLogoImage,
            child: Container(
              width: double.infinity,
              height: 120,
              decoration: BoxDecoration(
                color: kNavy.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: app.border, width: 2),
              ),
              child: _logoFile != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: kIsWeb && _logoBytes != null
                          ? Image.memory(
                              _logoBytes!,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: 120,
                            )
                          : Image.file(
                              _logoFile!,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: 120,
                            ),
                    )
                  : _logoBytes != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.memory(
                            _logoBytes!,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: 120,
                          ),
                        )
                      : _logoUrl != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.network(
                                _logoUrl!,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                height: 120,
                                errorBuilder: (context, error, stackTrace) {
                                  return _imagePlaceholder(Icons.image_not_supported);
                                },
                              ),
                            )
                          : _imagePlaceholder(Icons.add_photo_alternate),
            ),
          ),
          const SizedBox(height: 16),
          // Cover Image
          Text(
            app.t('صورة الغلاف (Cover)', 'Cover Image'),
            style: GoogleFonts.cairo(fontWeight: FontWeight.w700, color: kNavy, fontSize: 14),
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: _pickCoverImage,
            child: Container(
              width: double.infinity,
              height: 150,
              decoration: BoxDecoration(
                color: kNavy.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: app.border, width: 2),
              ),
              child: _coverFile != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: kIsWeb && _coverBytes != null
                          ? Image.memory(
                              _coverBytes!,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: 150,
                            )
                          : Image.file(
                              _coverFile!,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: 150,
                            ),
                    )
                  : _coverBytes != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.memory(
                            _coverBytes!,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: 150,
                          ),
                        )
                      : _coverUrl != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.network(
                                _coverUrl!,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                height: 150,
                                errorBuilder: (context, error, stackTrace) {
                                  return _imagePlaceholder(Icons.image_not_supported);
                                },
                              ),
                            )
                          : _imagePlaceholder(Icons.add_photo_alternate),
            ),
          ),
        ],
      ),
    );
  }

  Widget _imagePlaceholder(IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: kNavy.withValues(alpha: 0.3), size: 40),
          const SizedBox(height: 8),
          Text(
            app.t('اضغط لاختيار صورة', 'Tap to select image'),
            style: GoogleFonts.cairo(fontSize: 12, color: app.subText),
          ),
        ],
      ),
    );
  }
}
