import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/localized_field.dart';
import '../../core/theme/app_design.dart';
import '../../core/utils/application_link.dart';
import '../../services/application_progress_service.dart';
import '../../services/user_notification_service.dart';
import '../../shared/widgets/design_system.dart';
import '../../shared/widgets/go_uni_app_bar.dart';
import 'admin_edit_student_profile.dart';

/// Admin: manage all applications for one student.
class AdminStudentDetailScreen extends StatefulWidget {
  final String studentId;
  final String studentName;
  final String? initialApplicationId;
  final bool canAddApplications;

  const AdminStudentDetailScreen({
    super.key,
    required this.studentId,
    required this.studentName,
    this.initialApplicationId,
    this.canAddApplications = true,
  });

  @override
  State<AdminStudentDetailScreen> createState() => _AdminStudentDetailScreenState();
}

class _AdminStudentDetailScreenState extends State<AdminStudentDetailScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kDarkBg,
      appBar: GoUniAppBar(title: widget.studentName),
      floatingActionButton: widget.canAddApplications
          ? FloatingActionButton.extended(
              backgroundColor: kGold,
              onPressed: () => _addApplication(context),
              icon: const Icon(Icons.add_rounded, color: kNavy),
              label: Text(
                app.t('إضافة تقديم جديد', 'Add application'),
                style: GoogleFonts.cairo(color: kNavy, fontWeight: FontWeight.w800),
              ),
            )
          : null,
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('applications')
            .where('studentId', isEqualTo: widget.studentId)
            .snapshots(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const AppLoading();
          }
          final apps = ApplicationLink.sortApplications(snap.data?.docs ?? []);
          if (apps.isEmpty) {
            return AppEmptyState(
              icon: Icons.school_outlined,
              title: app.t('لا توجد تقديمات لهذا الطالب', 'No applications for this student'),
              actionLabel: app.t('إضافة تقديم', 'Add application'),
              onAction: () => _addApplication(context),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(0, 0, 0, 88),
            itemCount: apps.length + 1,
            itemBuilder: (_, i) {
              if (i == 0) {
                return AdminEditStudentProfileCard(studentId: widget.studentId);
              }
              final appIndex = i - 1;
              final doc = apps[appIndex];
              final data = doc.data();
              final initiallyExpanded = widget.initialApplicationId == doc.id;
              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                child: _ApplicationExpansion(
                  key: ValueKey(doc.id),
                  applicationId: doc.id,
                  studentId: widget.studentId,
                  studentName: widget.studentName,
                  initialData: data,
                  initiallyExpanded: initiallyExpanded,
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _addApplication(BuildContext context) async {
    if (widget.studentId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            app.t('معرّف الطالب غير موجود', 'Student ID missing'),
            style: GoogleFonts.cairo(),
          ),
          backgroundColor: kRed,
        ),
      );
      return;
    }

    final uni = TextEditingController();
    final major = TextEditingController();
    var loading = false;
    String? error;

    final added = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogContext, setS) => AlertDialog(
          backgroundColor: kDarkCard,
          title: Text(
            app.t('تقديم جديد', 'New application'),
            style: GoogleFonts.cairo(color: kTextPrimary, fontWeight: FontWeight.w800),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _field(uni, app.t('اسم الجامعة', 'University name')),
                _field(major, app.t('التخصص', 'Major')),
                if (error != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    error!,
                    style: GoogleFonts.cairo(color: kRed, fontSize: 12),
                    textAlign: TextAlign.start,
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: loading ? null : () => Navigator.of(ctx).pop(false),
              child: Text(
                app.t('إلغاء', 'Cancel'),
                style: GoogleFonts.cairo(color: kTextSecondary),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: kGold),
              onPressed: loading
                  ? null
                  : () async {
                      if (uni.text.trim().isEmpty) {
                        setS(() => error = app.t('أدخل اسم الجامعة', 'Enter university name'));
                        return;
                      }
                      setS(() {
                        loading = true;
                        error = null;
                      });
                      try {
                        final uniText = uni.text.trim();
                        final majorText = major.text.trim();
                        await FirebaseFirestore.instance.collection('applications').add({
                          'studentId': widget.studentId,
                          'studentName': widget.studentName,
                          'universityName': uniText,
                          'universityNameAr': app.isArabic ? uniText : '',
                          'universityNameEn': app.isArabic ? '' : uniText,
                          'major': majorText,
                          'majorAr': app.isArabic ? majorText : '',
                          'majorEn': app.isArabic ? '' : majorText,
                          'status': 'pending',
                          'completion': 0,
                          'source': 'admin',
                          'step1': false,
                          'step2': false,
                          'step3': false,
                          'step4': false,
                          'step5': false,
                          'createdAt': FieldValue.serverTimestamp(),
                        });
                        if (ctx.mounted) Navigator.of(ctx).pop(true);
                      } on FirebaseException catch (e) {
                        if (!ctx.mounted) return;
                        setS(() {
                          error = e.message ?? app.t('تعذّر الحفظ', 'Save failed');
                          loading = false;
                        });
                      } catch (e) {
                        if (!ctx.mounted) return;
                        setS(() {
                          error = e.toString();
                          loading = false;
                        });
                      }
                    },
              child: loading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(color: kNavy, strokeWidth: 2),
                    )
                  : Text(
                      app.t('إضافة', 'Add'),
                      style: GoogleFonts.cairo(color: kNavy, fontWeight: FontWeight.w700),
                    ),
            ),
          ],
        ),
      ),
    );

    uni.dispose();
    major.dispose();

    if (added == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            app.t('تم إضافة التقديم', 'Application added'),
            style: GoogleFonts.cairo(),
          ),
          backgroundColor: kGreen,
        ),
      );
    }
  }

  Widget _field(TextEditingController c, String hint) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: TextField(
          controller: c,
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

class _ApplicationExpansion extends StatefulWidget {
  final String applicationId;
  final String studentId;
  final String studentName;
  final Map<String, dynamic> initialData;
  final bool initiallyExpanded;

  const _ApplicationExpansion({
    super.key,
    required this.applicationId,
    required this.studentId,
    required this.studentName,
    required this.initialData,
    required this.initiallyExpanded,
  });

  @override
  State<_ApplicationExpansion> createState() => _ApplicationExpansionState();
}

class _ApplicationExpansionState extends State<_ApplicationExpansion> {
  late Map<String, dynamic> _data;
  late TextEditingController _scoreCtrl;
  late TextEditingController _uniCtrl;
  late TextEditingController _majorCtrl;
  late double _completion;
  bool _saving = false;

  /// كل خطوة إدارية = 20% (5 خطوات = 100%).
  double _completionFromSteps() {
    final done = [1, 2, 3, 4, 5].where((n) => _data['step$n'] == true).length;
    return (done / 5) * 100.0;
  }

  @override
  void initState() {
    super.initState();
    _data = Map.from(widget.initialData);
    _scoreCtrl = TextEditingController(text: '${_data['highSchoolScore'] ?? ''}');
    _uniCtrl = TextEditingController(text: L10n.applicationUniversity(_data));
    _majorCtrl = TextEditingController(text: L10n.applicationMajor(_data));
    final fromSteps = _completionFromSteps();
    final stored =
        ((_data['completion'] as num?)?.toDouble() ?? 0.0).clamp(0.0, 100.0);
    _completion = fromSteps > 0 ? fromSteps : stored;
  }

  @override
  void dispose() {
    _scoreCtrl.dispose();
    _uniCtrl.dispose();
    _majorCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final payload = ApplicationProgressService.applyStepTimestamps(
        previous: widget.initialData,
        current: _data,
      );
      payload['completion'] = _completion.round();
      final uniText = _uniCtrl.text.trim();
      final majorText = _majorCtrl.text.trim();
      payload['universityName'] = uniText;
      payload['major'] = majorText;
      if (app.isArabic) {
        payload['universityNameAr'] = uniText;
        payload['majorAr'] = majorText;
      } else {
        payload['universityNameEn'] = uniText;
        payload['majorEn'] = majorText;
      }
      final oldStatus = widget.initialData['status']?.toString();
      final newStatus = _data['status']?.toString();
      await FirebaseFirestore.instance
          .collection('applications')
          .doc(widget.applicationId)
          .update(payload);
      if (oldStatus != newStatus && newStatus != null) {
        final uni = L10n.applicationUniversity({..._data, ...payload});
        await UserNotificationService.instance.notifyUser(
          userId: widget.studentId,
          titleAr: 'تحديث حالة التقديم',
          titleEn: 'Application status updated',
          bodyAr: '$uni: $newStatus',
          bodyEn: '$uni: $newStatus',
          type: 'application_status',
          linkId: widget.applicationId,
        );
      }
      if (_data['highSchoolScore'] != null) {
        await FirebaseFirestore.instance.collection('users').doc(widget.studentId).update({
          'highSchoolScore': _data['highSchoolScore'],
        });
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(app.t('تم الحفظ', 'Saved'), style: GoogleFonts.cairo()),
            backgroundColor: kGreen,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _addDoc() async {
    final name = TextEditingController();
    final note = TextEditingController();
    var status = 'missing';
    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setS) => AlertDialog(
          backgroundColor: kDarkCard,
          title: Text(
            app.t('إضافة مستند', 'Add document'),
            style: GoogleFonts.cairo(color: kTextPrimary, fontWeight: FontWeight.w700),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _adminField(name, app.t('اسم المستند', 'Document name')),
              _adminField(note, app.t('ملاحظة', 'Note')),
              DropdownButtonFormField<String>(
                value: status,
                dropdownColor: kDarkCard,
                decoration: InputDecoration(
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
                items: ['missing', 'done', 'review', 'uploaded']
                    .map((s) => DropdownMenuItem(value: s, child: Text(s, style: GoogleFonts.cairo(color: kTextPrimary))))
                    .toList(),
                onChanged: (v) => setS(() => status = v!),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(app.t('إلغاء', 'Cancel'), style: GoogleFonts.cairo(color: kTextSecondary)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: kGold),
              onPressed: () async {
                if (name.text.isEmpty) return;
                await FirebaseFirestore.instance.collection('documents').add({
                  'studentId': widget.studentId,
                  'applicationId': widget.applicationId,
                  'name': name.text.trim(),
                  'note': note.text.trim(),
                  'status': status,
                  'emoji': '📄',
                  'createdAt': FieldValue.serverTimestamp(),
                });
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: Text(app.t('إضافة', 'Add'), style: GoogleFonts.cairo(color: kNavy, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addPayment() async {
    final label = TextEditingController();
    final amount = TextEditingController();
    var status = 'required';
    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setS) => AlertDialog(
          backgroundColor: kDarkCard,
          title: Text(
            app.t('إضافة دفعة', 'Add payment'),
            style: GoogleFonts.cairo(color: kTextPrimary, fontWeight: FontWeight.w700),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _adminField(label, app.t('اسم الدفعة', 'Payment label')),
              _adminField(amount, app.t('المبلغ (جنيه)', 'Amount (EGP)'), type: TextInputType.number),
              DropdownButtonFormField<String>(
                value: status,
                dropdownColor: kDarkCard,
                items: [
                  DropdownMenuItem(
                    value: 'required',
                    child: Text(
                      app.t('مطلوب — يظهر زر الدفع', 'Required — shows Pay button'),
                      style: GoogleFonts.cairo(color: kTextPrimary),
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'upcoming',
                    child: Text(
                      app.t('قادم', 'Upcoming'),
                      style: GoogleFonts.cairo(color: kTextPrimary),
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'paid',
                    child: Text(
                      app.t('مدفوع', 'Paid'),
                      style: GoogleFonts.cairo(color: kTextPrimary),
                    ),
                  ),
                ],
                onChanged: (v) => setS(() => status = v!),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(app.t('إلغاء', 'Cancel'), style: GoogleFonts.cairo(color: kTextSecondary)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: kGold),
              onPressed: () async {
                await FirebaseFirestore.instance.collection('payments').add({
                  'studentId': widget.studentId,
                  'applicationId': widget.applicationId,
                  'label': label.text.trim(),
                  'amount': int.tryParse(amount.text.trim()) ?? 0,
                  'status': status,
                  'createdAt': FieldValue.serverTimestamp(),
                });
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: Text(app.t('إضافة', 'Add'), style: GoogleFonts.cairo(color: kNavy, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _adminField(TextEditingController c, String hint, {TextInputType? type}) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: TextField(
          controller: c,
          keyboardType: type,
          textAlign: TextAlign.start,
          style: GoogleFonts.cairo(color: kTextPrimary),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.cairo(color: kTextSecondary),
            filled: true,
            fillColor: kDarkBg,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final status = _data['status']?.toString() ?? 'pending';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: AppDesign.cardDecoration(),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: widget.initiallyExpanded,
          tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          title: Text(
            ApplicationLink.applicationLabel(_data),
            style: GoogleFonts.cairo(
              fontWeight: FontWeight.w800,
              color: kTextPrimary,
              fontSize: 15,
            ),
            textAlign: TextAlign.start,
          ),
          subtitle: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: AppStatusBadge.fromStatus(status),
          ),
          children: [
            _adminField(_uniCtrl, app.t('اسم الجامعة', 'University name')),
            _adminField(_majorCtrl, app.t('التخصص', 'Major')),
            Row(
              children: [
                TextButton.icon(
                  onPressed: _addDoc,
                  icon: const Icon(Icons.description_outlined, color: kGold, size: 18),
                  label: Text(
                    app.t('مستند', 'Document'),
                    style: GoogleFonts.cairo(color: kGold, fontSize: 12),
                  ),
                ),
                TextButton.icon(
                  onPressed: _addPayment,
                  icon: const Icon(Icons.payments_outlined, color: kGold, size: 18),
                  label: Text(
                    app.t('دفعة', 'Payment'),
                    style: GoogleFonts.cairo(color: kGold, fontSize: 12),
                  ),
                ),
              ],
            ),
            Text(
              app.t('الحالة', 'Status'),
              style: GoogleFonts.cairo(fontSize: 12, color: kTextSecondary),
              textAlign: TextAlign.start,
            ),
            const SizedBox(height: 4),
            DropdownButtonFormField<String>(
              value: status,
              dropdownColor: kDarkCard,
              decoration: InputDecoration(
                filled: true,
                fillColor: kDarkBg,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
              items: ['pending', 'reviewing', 'accepted', 'rejected']
                  .map((s) => DropdownMenuItem(
                        value: s,
                        child: Text(s, style: GoogleFonts.cairo(color: kTextPrimary)),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _data['status'] = v),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${_completion.round()}%',
                  style: GoogleFonts.cairo(color: kGold, fontWeight: FontWeight.w800),
                ),
                Text(
                  app.t('نسبة الاكتمال', 'Completion'),
                  style: GoogleFonts.cairo(fontSize: 12, color: kTextSecondary),
                ),
              ],
            ),
            Slider(
              value: _completion,
              min: 0,
              max: 100,
              divisions: 100,
              activeColor: kGold,
              onChanged: (v) => setState(() => _completion = v),
            ),
            ...[1, 2, 3, 4, 5].map((n) {
              final labels = [
                app.t('استلام الأوراق', 'Docs received'),
                app.t('مراجعة الملف', 'Review'),
                app.t('التقديم للجامعة', 'Submitted'),
                app.t('انتظار الرد', 'Awaiting'),
                app.t('القبول النهائي', 'Accepted'),
              ];
              return CheckboxListTile(
                title: Text(
                  labels[n - 1],
                  style: GoogleFonts.cairo(fontWeight: FontWeight.w600, color: kTextPrimary),
                  textAlign: TextAlign.start,
                ),
                value: _data['step$n'] ?? false,
                activeColor: kGreen,
                onChanged: (v) {
                  setState(() {
                    _data['step$n'] = v;
                    _completion = _completionFromSteps();
                  });
                },
              );
            }),
            const SizedBox(height: 8),
            AppGoldButton(
              label: app.t('حفظ التغييرات', 'Save changes'),
              loading: _saving,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
