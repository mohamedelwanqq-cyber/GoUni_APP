import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/l10n/app_locale.dart';
import '../../services/review_service.dart';
import '../../shared/widgets/go_uni_app_bar.dart';

class RatingScreen extends StatefulWidget {
  final Map<String, dynamic> userData;

  const RatingScreen({super.key, required this.userData});

  @override
  State<RatingScreen> createState() => _RatingScreenState();
}

class _RatingScreenState extends State<RatingScreen> {
  int _rating = 5;
  final _comment = TextEditingController();
  bool _loading = false;
  bool _submitted = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_comment.text.trim().length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(app.t('اكتب تعليقاً (10 أحرف على الأقل)', 'Write at least 10 characters'))),
      );
      return;
    }
    setState(() => _loading = true);
    try {
      await ReviewService.instance.submitReview(
        rating: _rating,
        comment: _comment.text.trim(),
        studentName: widget.userData['name']?.toString() ?? '',
      );
      if (mounted) setState(() { _submitted = true; _loading = false; });
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: app.bg,
      appBar: GoUniAppBar(title: app.t('تقييم الخدمة', 'Rate our service')),
      body: _submitted ? _success() : _form(),
    );
  }

  Widget _success() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle_rounded, color: kGreen, size: 72),
            const SizedBox(height: 16),
            Text(
              app.t('شكراً لتقييمك!', 'Thank you for your feedback!'),
              style: GoogleFonts.cairo(fontSize: 20, fontWeight: FontWeight.w800, color: app.text),
            ),
          ],
        ),
      ),
    );
  }

  Widget _form() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            app.t('قيّم تجربتك مع GoUni', 'Rate your GoUni experience'),
            style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.w800, color: app.text),
            textAlign: TextAlign.start,
          ),
          Text(
            app.t('رأيك يساعدنا نحسّن التطبيق والخدمة', 'Your opinion helps us improve'),
            style: GoogleFonts.cairo(fontSize: 13, color: app.subText),
            textAlign: TextAlign.start,
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (i) {
              final star = i + 1;
              return IconButton(
                onPressed: () => setState(() => _rating = star),
                icon: Icon(
                  star <= _rating ? Icons.star_rounded : Icons.star_outline_rounded,
                  color: kGold,
                  size: 40,
                ),
              );
            }),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _comment,
            maxLines: 6,
            textAlign: TextAlign.start,
            decoration: InputDecoration(
              hintText: app.t(
                'اكتب تعليقك عن التطبيق والخدمة...',
                'Write about the app and service...',
              ),
              hintStyle: GoogleFonts.cairo(),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: _loading ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: kGold,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: _loading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(color: kNavy, strokeWidth: 2),
                    )
                  : Text(
                      app.t('إرسال التقييم', 'Submit rating'),
                      style: GoogleFonts.cairo(fontWeight: FontWeight.w700, color: kNavy),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
