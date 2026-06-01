import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/gouni_packages.dart';
import '../../core/l10n/app_locale.dart';
import '../../services/packages_catalog_service.dart';

/// Super-admin: edit package prices and labels in Firestore.
class AdminPackagesTab extends StatelessWidget {
  const AdminPackagesTab({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<GoUniPackage>>(
      stream: PackagesCatalogService.instance.watchPackages(),
      builder: (context, snap) {
        final packages = snap.data ?? GoUniPackages.all;
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      app.t(
                        'الباقات تظهر للطلاب فور الحفظ',
                        'Packages update for students immediately after save',
                      ),
                      style: GoogleFonts.cairo(fontSize: 12, color: kTextSecondary),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () async {
                      await PackagesCatalogService.instance.seedDefaultsIfEmpty();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              app.t('تم مزامنة الباقات الافتراضية', 'Default packages synced'),
                              style: GoogleFonts.cairo(),
                            ),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.sync_rounded, color: kGold, size: 18),
                    label: Text(
                      app.t('مزامنة', 'Sync defaults'),
                      style: GoogleFonts.cairo(color: kGold, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                itemCount: packages.length,
                itemBuilder: (_, i) {
                  final p = packages[i];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: kDarkCard,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: p.featured ? kGold.withValues(alpha: 0.5) : kDarkBorder,
                      ),
                    ),
                    child: Row(
                      children: [
                        // Show image if available, otherwise show emoji
                        p.imageUrl != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.network(
                                  p.imageUrl!,
                                  width: 50,
                                  height: 50,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      width: 50,
                                      height: 50,
                                      decoration: BoxDecoration(
                                        color: kNavy.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Center(
                                        child: Text(p.iconEmoji, style: const TextStyle(fontSize: 28)),
                                      ),
                                    );
                                  },
                                ),
                              )
                            : Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: kNavy.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Center(
                                  child: Text(p.iconEmoji, style: const TextStyle(fontSize: 28)),
                                ),
                              ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p.name,
                                style: GoogleFonts.cairo(
                                  fontWeight: FontWeight.w800,
                                  color: kTextPrimary,
                                ),
                              ),
                              Text(
                                p.priceLabel,
                                style: GoogleFonts.cairo(color: kGold, fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit_rounded, color: kGold),
                          onPressed: () => _edit(context, p, i),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _edit(BuildContext context, GoUniPackage p, int sortOrder) async {
    final priceCtrl = TextEditingController(text: '${p.priceAmount ?? ''}');
    final nameArCtrl = TextEditingController(text: p.nameAr);
    final nameEnCtrl = TextEditingController(text: p.nameEn);
    
    // Image upload
    final ImagePicker imagePicker = ImagePicker();
    String? imageUrl = p.imageUrl;
    File? imageFile;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: kDarkCard,
          title: Text(
            app.t('تعديل الباقة', 'Edit package'),
            style: GoogleFonts.cairo(color: kTextPrimary, fontWeight: FontWeight.w800),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Image upload section
                Text(
                  app.t('صورة الباقة', 'Package image'),
                  style: GoogleFonts.cairo(fontWeight: FontWeight.w700, color: kTextPrimary, fontSize: 14),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () async {
                    try {
                      final XFile? image = await imagePicker.pickImage(
                        source: ImageSource.gallery,
                        maxWidth: 800,
                        maxHeight: 600,
                        imageQuality: 85,
                      );
                      if (image != null) {
                        setState(() {
                          imageFile = File(image.path);
                          imageUrl = null;
                        });
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('فشل اختيار الصورة: $e'), backgroundColor: kRed),
                        );
                      }
                    }
                  },
                  child: Container(
                    width: double.infinity,
                    height: 150,
                    decoration: BoxDecoration(
                      color: kNavy.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: kDarkBorder, width: 2),
                    ),
                    child: imageFile != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.file(
                              imageFile!,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: 150,
                            ),
                          )
                        : imageUrl != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.network(
                                  imageUrl!,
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
                const SizedBox(height: 16),
                TextField(
                  controller: nameArCtrl,
                  style: GoogleFonts.cairo(color: kTextPrimary),
                  decoration: InputDecoration(
                    labelText: app.t('الاسم (عربي)', 'Name (Arabic)'),
                    labelStyle: GoogleFonts.cairo(color: kTextSecondary),
                  ),
                ),
                TextField(
                  controller: nameEnCtrl,
                  style: GoogleFonts.cairo(color: kTextPrimary),
                  decoration: InputDecoration(
                    labelText: app.t('الاسم (إنجليزي)', 'Name (English)'),
                    labelStyle: GoogleFonts.cairo(color: kTextSecondary),
                  ),
                ),
                TextField(
                  controller: priceCtrl,
                  keyboardType: TextInputType.number,
                  style: GoogleFonts.cairo(color: kTextPrimary),
                  decoration: InputDecoration(
                    labelText: app.t('السعر (ج.م)', 'Price (EGP)'),
                    labelStyle: GoogleFonts.cairo(color: kTextSecondary),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(app.t('إلغاء', 'Cancel'), style: GoogleFonts.cairo(color: kTextSecondary)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: kGold),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(app.t('حفظ', 'Save'), style: GoogleFonts.cairo(color: kNavy)),
            ),
          ],
        ),
      ),
    );

    if (ok != true) return;

    final amount = int.tryParse(priceCtrl.text.trim());
    final updated = GoUniPackage(
      id: p.id,
      nameAr: nameArCtrl.text.trim().isEmpty ? p.nameAr : nameArCtrl.text.trim(),
      nameEn: nameEnCtrl.text.trim().isEmpty ? p.nameEn : nameEnCtrl.text.trim(),
      priceAmount: amount ?? p.priceAmount,
      priceLabelAr: amount != null ? null : p.priceLabelAr,
      priceLabelEn: amount != null ? null : p.priceLabelEn,
      featured: p.featured,
      featuresAr: p.featuresAr,
      featuresEn: p.featuresEn,
      iconEmoji: p.iconEmoji,
      imageUrl: imageUrl,
    );
    await PackagesCatalogService.instance.upsertPackage(updated, sortOrder: sortOrder);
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
            style: GoogleFonts.cairo(fontSize: 12, color: kTextSecondary),
          ),
        ],
      ),
    );
  }
}
