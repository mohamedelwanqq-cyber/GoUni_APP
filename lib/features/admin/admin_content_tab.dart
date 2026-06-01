import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/l10n/app_locale.dart';
import '../../services/content_service.dart';
import '../../shared/widgets/design_system.dart';

/// أدمن: إدارة أخبار · مواعيد · أسئلة شائعة
class AdminContentTab extends StatefulWidget {
  const AdminContentTab({super.key});

  @override
  State<AdminContentTab> createState() => _AdminContentTabState();
}

class _AdminContentTabState extends State<AdminContentTab> with SingleTickerProviderStateMixin {
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TabBar(
          controller: _tabs,
          indicatorColor: kGold,
          labelColor: kGold,
          unselectedLabelColor: kTextSecondary,
          tabs: [
            Tab(text: app.t('أخبار', 'News')),
            Tab(text: app.t('مواعيد', 'Events')),
            Tab(text: app.t('أسئلة', 'FAQ')),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabs,
            children: [
              _AdminList(
                collection: 'announcements',
                emptyLabel: app.t('لا أخبار', 'No news'),
                onAdd: () => _addAnnouncement(context),
                onEdit: (id, d) => _addAnnouncement(context, docId: id, initial: d),
                itemBuilder: (id, d) => '${d['titleAr'] ?? ''}',
                onDelete: (id) => FirebaseFirestore.instance.collection('announcements').doc(id).delete(),
              ),
              _AdminList(
                collection: 'events',
                emptyLabel: app.t('لا مواعيد', 'No events'),
                onAdd: () => _addEvent(context),
                onEdit: (id, d) => _addEvent(context, docId: id, initial: d),
                itemBuilder: (id, d) => '${d['titleAr'] ?? ''}',
                onDelete: (id) => FirebaseFirestore.instance.collection('events').doc(id).delete(),
              ),
              _AdminList(
                collection: 'faq_items',
                emptyLabel: app.t('لا أسئلة', 'No FAQ'),
                onAdd: () => _addFaq(context),
                onEdit: (id, d) => _addFaq(context, docId: id, initial: d),
                itemBuilder: (id, d) => ContentService.instance.faqQuestion(d),
                onDelete: (id) => FirebaseFirestore.instance.collection('faq_items').doc(id).delete(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _addAnnouncement(
    BuildContext context, {
    String? docId,
    Map<String, dynamic>? initial,
  }) async {
    final titleAr = TextEditingController(text: initial?['titleAr']?.toString() ?? '');
    final titleEn = TextEditingController(text: initial?['titleEn']?.toString() ?? '');
    final bodyAr = TextEditingController(text: initial?['bodyAr']?.toString() ?? '');
    final bodyEn = TextEditingController(text: initial?['bodyEn']?.toString() ?? '');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kDarkCard,
        title: Text(
          docId == null ? app.t('خبر جديد', 'New announcement') : app.t('تعديل خبر', 'Edit announcement'),
          style: GoogleFonts.cairo(color: kTextPrimary),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _tf(titleAr, 'عنوان عربي'),
              _tf(titleEn, 'Title EN'),
              _tf(bodyAr, 'نص عربي', maxLines: 4),
              _tf(bodyEn, 'Body EN', maxLines: 4),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(app.t('إلغاء', 'Cancel'))),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(app.t('نشر', 'Publish'), style: GoogleFonts.cairo(color: kGold))),
        ],
      ),
    );
    if (ok == true && titleAr.text.trim().isNotEmpty) {
      final payload = {
        'titleAr': titleAr.text.trim(),
        'titleEn': titleEn.text.trim().isEmpty ? titleAr.text.trim() : titleEn.text.trim(),
        'bodyAr': bodyAr.text.trim(),
        'bodyEn': bodyEn.text.trim(),
        'active': true,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (docId == null) {
        await FirebaseFirestore.instance.collection('announcements').add({
          ...payload,
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else {
        await FirebaseFirestore.instance.collection('announcements').doc(docId).update(payload);
      }
    }
  }

  Future<void> _addEvent(
    BuildContext context, {
    String? docId,
    Map<String, dynamic>? initial,
  }) async {
    final titleAr = TextEditingController(text: initial?['titleAr']?.toString() ?? '');
    final descAr = TextEditingController(text: initial?['descriptionAr']?.toString() ?? '');
    final eventTs = initial?['eventDate'];
    var date = eventTs is Timestamp
        ? eventTs.toDate()
        : DateTime.now().add(const Duration(days: 7));
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setS) => AlertDialog(
          backgroundColor: kDarkCard,
          title: Text(
          docId == null ? app.t('موعد جديد', 'New event') : app.t('تعديل موعد', 'Edit event'),
          style: GoogleFonts.cairo(color: kTextPrimary),
        ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _tf(titleAr, app.t('العنوان', 'Title')),
              _tf(descAr, app.t('الوصف', 'Description'), maxLines: 3),
              ListTile(
                title: Text('${date.year}-${date.month}-${date.day}', style: GoogleFonts.cairo(color: kTextPrimary)),
                trailing: const Icon(Icons.calendar_today, color: kGold),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: date,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 730)),
                  );
                  if (picked != null) setS(() => date = picked);
                },
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(app.t('إلغاء', 'Cancel'))),
            TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(app.t('حفظ', 'Save'), style: GoogleFonts.cairo(color: kGold))),
          ],
        ),
      ),
    );
    if (ok == true && titleAr.text.trim().isNotEmpty) {
      final payload = {
        'titleAr': titleAr.text.trim(),
        'titleEn': titleAr.text.trim(),
        'descriptionAr': descAr.text.trim(),
        'descriptionEn': descAr.text.trim(),
        'eventDate': Timestamp.fromDate(date),
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (docId == null) {
        await FirebaseFirestore.instance.collection('events').add({
          ...payload,
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else {
        await FirebaseFirestore.instance.collection('events').doc(docId).update(payload);
      }
    }
  }

  Future<void> _addFaq(
    BuildContext context, {
    String? docId,
    Map<String, dynamic>? initial,
  }) async {
    final qAr = TextEditingController(text: initial?['questionAr']?.toString() ?? '');
    final aAr = TextEditingController(text: initial?['answerAr']?.toString() ?? '');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kDarkCard,
        title: Text(
          docId == null ? app.t('سؤال جديد', 'New FAQ') : app.t('تعديل سؤال', 'Edit FAQ'),
          style: GoogleFonts.cairo(color: kTextPrimary),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _tf(qAr, app.t('السؤال', 'Question')),
            _tf(aAr, app.t('الإجابة', 'Answer'), maxLines: 4),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(app.t('إلغاء', 'Cancel'))),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(app.t('إضافة', 'Add'), style: GoogleFonts.cairo(color: kGold))),
        ],
      ),
    );
    if (ok == true && qAr.text.trim().isNotEmpty) {
      final payload = {
        'questionAr': qAr.text.trim(),
        'questionEn': qAr.text.trim(),
        'answerAr': aAr.text.trim(),
        'answerEn': aAr.text.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (docId == null) {
        final existing = await FirebaseFirestore.instance.collection('faq_items').get();
        await FirebaseFirestore.instance.collection('faq_items').add({
          ...payload,
          'order': existing.docs.length,
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else {
        await FirebaseFirestore.instance.collection('faq_items').doc(docId).update(payload);
      }
    }
  }

  Widget _tf(TextEditingController c, String hint, {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TextField(
        controller: c,
        maxLines: maxLines,
        textAlign: TextAlign.start,
        style: GoogleFonts.cairo(color: kTextPrimary),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.cairo(color: kTextSecondary),
          filled: true,
          fillColor: kDarkBg,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }
}

class _AdminList extends StatelessWidget {
  final String collection;
  final String emptyLabel;
  final VoidCallback onAdd;
  final void Function(String id, Map<String, dynamic> data) onEdit;
  final String Function(String id, Map<String, dynamic> d) itemBuilder;
  final void Function(String id) onDelete;

  const _AdminList({
    required this.collection,
    required this.emptyLabel,
    required this.onAdd,
    required this.onEdit,
    required this.itemBuilder,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance.collection(collection).snapshots(),
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: kGold, strokeWidth: 2));
            }
            final docs = snap.data?.docs ?? [];
            if (docs.isEmpty) {
              return Center(child: Text(emptyLabel, style: GoogleFonts.cairo(color: kTextSecondary)));
            }
            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
              itemCount: docs.length,
              itemBuilder: (_, i) {
                final doc = docs[i];
                return Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => onEdit(doc.id, doc.data()),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: kDarkCard,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: kDarkBorder),
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: kRed),
                            onPressed: () => onDelete(doc.id),
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit_outlined, color: kGold),
                            onPressed: () => onEdit(doc.id, doc.data()),
                          ),
                          Expanded(
                            child: Text(
                              itemBuilder(doc.id, doc.data()),
                              style: GoogleFonts.cairo(color: kTextPrimary, fontWeight: FontWeight.w600),
                              textAlign: TextAlign.start,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
        Positioned(
          left: 16,
          bottom: 16,
          child: FloatingActionButton(
            backgroundColor: kGold,
            onPressed: onAdd,
            child: const Icon(Icons.add, color: kNavy),
          ),
        ),
      ],
    );
  }
}
