import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_colors.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/localized_field.dart';
import '../../core/navigation/app_page_route.dart';
import '../../core/constants/application_fees.dart';
import '../../services/university_service.dart';
import '../../shared/widgets/uni_network_image.dart';
import '../../shared/widgets/go_uni_app_bar.dart';
import 'major_detail_screen.dart';

class UniDetailScreen extends StatelessWidget {
  final Map<String, dynamic> data;
  final String docId;

  const UniDetailScreen({super.key, required this.data, required this.docId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('universities').doc(docId).snapshots(),
      builder: (context, snap) {
        final live = snap.data?.data() ?? data;
        return _UniDetailBody(data: live, docId: docId);
      },
    );
  }
}

class _UniDetailBody extends StatelessWidget {
  final Map<String, dynamic> data;
  final String docId;

  const _UniDetailBody({required this.data, required this.docId});

  @override
  Widget build(BuildContext context) {
    final majors = List<Map<String, dynamic>>.from(data['majors'] ?? []);
    final type = data['type']?.toString() ?? '';
    final country = L10n.universityCountry(data);
    final coverUrl = normalizeImageUrl(data['coverUrl']) ?? normalizeImageUrl(data['logoUrl']);
    final logoUrl = normalizeImageUrl(data['logoUrl']);
    final gallery = (data['galleryUrls'] as List?)
            ?.map((e) => normalizeImageUrl(e))
            .whereType<String>()
            .toList() ??
        <String>[];

    return Scaffold(
      backgroundColor: app.bg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: kNavy,
            foregroundColor: Colors.white,
            leading: GoUniAppBar.backLeading(context, color: Colors.white),
            automaticallyImplyLeading: false,
            flexibleSpace: FlexibleSpaceBar(
              centerTitle: false,
              titlePadding: const EdgeInsets.only(left: 16, right: 16, bottom: 14),
              title: Text(
                L10n.universityName(data),
                style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  UniNetworkImage(
                    url: coverUrl,
                    fit: BoxFit.cover,
                    placeholder: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [kNavy, kNavyLight],
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                        ),
                      ),
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.2),
                          Colors.black.withValues(alpha: 0.65),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Transform.translate(
              offset: const Offset(0, -32),
              child: Center(
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 4),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: UniNetworkImage(
                      url: logoUrl,
                      width: 72,
                      height: 72,
                      fit: BoxFit.cover,
                      placeholder: Container(
                        width: 72,
                        height: 72,
                        color: app.card,
                        child: Center(
                          child: Text(data['emoji'] ?? '🏛️', style: const TextStyle(fontSize: 32)),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Text(
                  '${L10n.universityCity(data)} · $country · ${_typeLabel(type)}',
                  style: GoogleFonts.cairo(fontSize: 14, color: app.subText),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                _LinksRow(data: data),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${majors.length}',
                      style: GoogleFonts.cairo(fontSize: 13, color: kGold, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      app.t('التخصصات — اضغط للتفاصيل والمصاريف', 'Majors — tap for fees & details'),
                      style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.w800, color: app.text),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (majors.isEmpty)
                  _emptyMajors()
                else
                  ...majors.map((m) => _MajorListTile(
                        major: m,
                        universityData: data,
                        onTap: () => Navigator.push(
                          context,
                          appSlideRoute(
                            MajorDetailScreen(
                              universityId: docId,
                              universityData: data,
                              major: m,
                            ),
                          ),
                        ),
                      )),
                const SizedBox(height: 24),
                Text(
                  app.t('عن الجامعة', 'About the university'),
                  style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.w700, color: app.subText),
                ),
                const SizedBox(height: 10),
                if (L10n.universityDescription(data).isNotEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: app.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: app.border),
                    ),
                    child: Text(
                      L10n.universityDescription(data),
                      style: GoogleFonts.cairo(fontSize: 14, color: app.subText, height: 1.6),
                      textAlign: TextAlign.start,
                    ),
                  ),
                if (gallery.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    app.t('صور الجامعة', 'Photos'),
                    style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.w700, color: app.text),
                    textAlign: TextAlign.start,
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 110,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: gallery.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (_, i) => ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: UniNetworkImage(
                          url: gallery[i],
                          width: 150,
                          height: 110,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                _ReviewsSection(docId: docId),
                const SizedBox(height: 32),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyMajors() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: app.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: app.border),
      ),
      child: Text(
        app.t('لا توجد تخصصات مسجّلة بعد', 'No majors listed yet'),
        style: GoogleFonts.cairo(color: app.subText),
        textAlign: TextAlign.center,
      ),
    );
  }

  String _typeLabel(String type) => L10n.universityTypeLabel(type);
}

class _MajorListTile extends StatelessWidget {
  final Map<String, dynamic> major;
  final Map<String, dynamic> universityData;
  final VoidCallback onTap;

  const _MajorListTile({
    required this.major,
    required this.universityData,
    required this.onTap,
  });

  static String _formatFees(int fees) {
    final s = fees.toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return buf.toString();
  }

  @override
  Widget build(BuildContext context) {
    final name = L10n.majorName(major);
    final fees = UniversityService.parseMoney(major['fees'] ?? major['tuition']);
    final serviceFee = ApplicationFees.resolveServiceFee(
      major: major,
      university: universityData,
    );
    final min = UniversityService.parsePercent(major['minScore']);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: kDarkCard,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: kHighlight.withValues(alpha: 0.25), width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  name,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.cairo(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: kTextPrimary,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: kGold.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: kGold.withValues(alpha: 0.45)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.receipt_long_rounded, color: kGold, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        app.t(
                          'رسوم التقديم: ${ApplicationFees.formatAmount(serviceFee)}',
                          'Application fee: ${ApplicationFees.formatAmount(serviceFee)}',
                        ),
                        style: GoogleFonts.cairo(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: kGold,
                        ),
                      ),
                    ],
                  ),
                ),
                if (fees != null || min != null) ...[
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      if (min != null)
                        Expanded(
                          child: _MajorStatBox(
                            label: app.t('الحد الأدنى للمجموع', 'Min. score'),
                            value: '$min%',
                            valueColor: kGreen,
                            borderColor: kGreen.withValues(alpha: 0.6),
                          ),
                        ),
                      if (fees != null && min != null) const SizedBox(width: 12),
                      if (fees != null)
                        Expanded(
                          child: _MajorStatBox(
                            label: app.t('المصاريف السنوية', 'Annual fees'),
                            value: '${_formatFees(fees)} ${app.t('ج', 'EGP')}',
                            valueColor: kGold,
                            borderColor: kGold.withValues(alpha: 0.6),
                          ),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      app.t('اضغط للتفاصيل والتقديم', 'Tap for details & apply'),
                      style: GoogleFonts.cairo(fontSize: 11, color: kTextSecondary),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.chevron_left, size: 16, color: kTextSecondary),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MajorStatBox extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final Color borderColor;

  const _MajorStatBox({
    required this.label,
    required this.value,
    required this.valueColor,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      decoration: BoxDecoration(
        color: kDarkBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: 2),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: kTextSecondary,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: valueColor,
                height: 1.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewsSection extends StatefulWidget {
  final String docId;

  const _ReviewsSection({required this.docId});

  @override
  State<_ReviewsSection> createState() => _ReviewsSectionState();
}

class _ReviewsSectionState extends State<_ReviewsSection> {
  Future<bool> _canReview() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return false;
    final apps = await FirebaseFirestore.instance
        .collection('applications')
        .where('studentId', isEqualTo: uid)
        .where('universityId', isEqualTo: widget.docId)
        .limit(1)
        .get();
    return apps.docs.isNotEmpty;
  }

  Future<void> _addReview() async {
    final ok = await _canReview();
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            app.t('يجب أن تكون تقدّمت على هذه الجامعة لتقييمها', 'You must have applied to this university to review it'),
            style: GoogleFonts.cairo(),
          ),
          backgroundColor: kRed,
        ),
      );
      return;
    }
    final result = await showDialog<_ReviewData>(
      context: context,
      builder: (_) => const _AddReviewDialog(),
    );
    if (result == null || !mounted) return;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final name = FirebaseAuth.instance.currentUser?.displayName ?? '';
    if (uid == null) return;
    await FirebaseFirestore.instance
        .collection('universities')
        .doc(widget.docId)
        .collection('reviews')
        .add({
      'studentId': uid,
      'studentName': name,
      'rating': result.rating,
      'comment': result.comment,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Widget build(BuildContext context) {
    final reviewsRef = FirebaseFirestore.instance
        .collection('universities')
        .doc(widget.docId)
        .collection('reviews')
        .orderBy('createdAt', descending: true);

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: reviewsRef.snapshots(),
      builder: (context, snap) {
        final docs = snap.data?.docs ?? [];
        final avg = docs.isEmpty
            ? 0.0
            : docs.fold<int>(0, (s, d) => s + ((d.data()['rating'] as num?)?.toInt() ?? 0)) /
                docs.length;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (avg > 0) ...[
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(5, (i) => Icon(
                      i < avg.round() ? Icons.star : Icons.star_border,
                      color: kGold, size: 20,
                    )),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    avg.toStringAsFixed(1),
                    style: GoogleFonts.cairo(fontWeight: FontWeight.w800, color: kGold, fontSize: 16),
                  ),
                  const SizedBox(width: 4),
                ],
                Text(
                  '(${docs.length} ${app.t('تقييم', 'reviews')})',
                  style: GoogleFonts.cairo(color: app.subText, fontSize: 12),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: _addReview,
                  icon: const Icon(Icons.star_outline, size: 16, color: kGold),
                  label: Text(
                    app.t('تقييم', 'Rate'),
                    style: GoogleFonts.cairo(color: kGold, fontWeight: FontWeight.w700, fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (docs.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  app.t('لا توجد تقييمات بعد — كن أول من يقيم', 'No reviews yet — be the first to rate'),
                  style: GoogleFonts.cairo(color: app.subText, fontSize: 13),
                  textAlign: TextAlign.center,
                ),
              )
            else
              ...docs.take(10).map((doc) {
                final d = doc.data();
                final r = (d['rating'] as num?)?.toInt() ?? 0;
                final name = d['studentName']?.toString() ?? '';
                final comment = d['comment']?.toString() ?? '';
                final ts = d['createdAt'];
                final date = ts is Timestamp ? ts.toDate() : null;
                final dateStr = date != null
                    ? '${date.day}/${date.month}/${date.year}'
                    : '';
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: app.card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: app.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: List.generate(5, (i) => Icon(
                              i < r ? Icons.star : Icons.star_border,
                              color: kGold, size: 14,
                            )),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              name,
                              style: GoogleFonts.cairo(
                                fontWeight: FontWeight.w700, fontSize: 13, color: app.text,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (dateStr.isNotEmpty)
                            Text(
                              dateStr,
                              style: GoogleFonts.cairo(fontSize: 10, color: app.subText),
                            ),
                        ],
                      ),
                      if (comment.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          comment,
                          style: GoogleFonts.cairo(fontSize: 13, color: app.subText, height: 1.35),
                          textAlign: TextAlign.start,
                        ),
                      ],
                    ],
                  ),
                );
              }),
          ],
        );
      },
    );
  }
}

class _ReviewData {
  final int rating;
  final String comment;
  const _ReviewData({required this.rating, required this.comment});
}

class _AddReviewDialog extends StatefulWidget {
  const _AddReviewDialog();
  @override
  State<_AddReviewDialog> createState() => _AddReviewDialogState();
}

class _AddReviewDialogState extends State<_AddReviewDialog> {
  int _rating = 0;
  final _comment = TextEditingController();

  @override
  void dispose() { _comment.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: kDarkCard,
      title: Text(
        app.t('تقييم الجامعة', 'Rate this university'),
        style: GoogleFonts.cairo(fontWeight: FontWeight.w800, color: kTextPrimary),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (i) {
              final star = i + 1;
              return IconButton(
                icon: Icon(
                  star <= _rating ? Icons.star : Icons.star_border,
                  color: kGold, size: 36,
                ),
                onPressed: () => setState(() => _rating = star),
              );
            }),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _comment,
            maxLines: 3,
            textAlign: TextAlign.start,
            style: GoogleFonts.cairo(color: kTextPrimary),
            decoration: InputDecoration(
              hintText: app.t('اكتب رأيك (اختياري)', 'Write your review (optional)'),
              hintStyle: GoogleFonts.cairo(color: kTextSecondary),
              filled: true,
              fillColor: kDarkBg,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            app.t('إلغاء', 'Cancel'),
            style: GoogleFonts.cairo(color: kTextSecondary),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: kGold),
          onPressed: _rating == 0
              ? null
              : () => Navigator.pop(
                  context,
                  _ReviewData(rating: _rating, comment: _comment.text.trim()),
                ),
          child: Text(
            app.t('إرسال', 'Submit'),
            style: GoogleFonts.cairo(color: kNavy, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class _LinksRow extends StatelessWidget {
  final Map<String, dynamic> data;

  const _LinksRow({required this.data});

  Future<void> _open(String? raw) async {
    if (raw == null || raw.trim().isEmpty) return;
    var url = raw.trim();
    if (!url.startsWith('http')) url = 'https://$url';
    final uri = Uri.tryParse(url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final website = data['website']?.toString();
    final maps = data['mapsUrl']?.toString() ?? data['locationUrl']?.toString();
    final phone = data['phone']?.toString();
    if ((website == null || website.isEmpty) &&
        (maps == null || maps.isEmpty) &&
        (phone == null || phone.isEmpty)) {
      return const SizedBox.shrink();
    }
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: [
        if (website != null && website.isNotEmpty)
          ActionChip(
            avatar: const Icon(Icons.language, size: 18, color: kNavy),
            label: Text(app.t('الموقع', 'Website'), style: GoogleFonts.cairo(fontSize: 12)),
            onPressed: () => _open(website),
          ),
        if (maps != null && maps.isNotEmpty)
          ActionChip(
            avatar: const Icon(Icons.map_outlined, size: 18, color: kNavy),
            label: Text(app.t('الموقع على الخريطة', 'Map'), style: GoogleFonts.cairo(fontSize: 12)),
            onPressed: () => _open(maps),
          ),
        if (phone != null && phone.isNotEmpty)
          ActionChip(
            avatar: const Icon(Icons.phone, size: 18, color: kNavy),
            label: Text(phone, style: GoogleFonts.cairo(fontSize: 12)),
            onPressed: () => _open('tel:$phone'),
          ),
      ],
    );
  }
}
