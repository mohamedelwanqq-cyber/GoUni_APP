import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/constants/app_colors.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/navigation/app_page_route.dart';
import '../../shared/widgets/cyber_ui.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingStep> _steps = [
    OnboardingStep(
      icon: Icons.school_rounded,
      title: app.t('اختر الجامعة', 'Choose University'),
      description: app.t(
        'تصفح دليل الجامعات واختر الجامعة والتخصص المناسب لك من بين خيارات خاصة، أهلية، ودولية',
        'Browse the university guide and choose the university and major that suits you from private, national, and international options',
      ),
    ),
    OnboardingStep(
      icon: Icons.send_rounded,
      title: app.t('قدّم على الجامعة', 'Apply to University'),
      description: app.t(
        'اضغط على "تقديم" واملأ بياناتك الأساسية. سيتم إرسال طلبك للمكتب للمراجعة',
        'Tap "Apply" and fill in your basic information. Your application will be sent to the office for review',
      ),
    ),
    OnboardingStep(
      icon: Icons.description_rounded,
      title: app.t('ارفع المستندات', 'Upload Documents'),
      description: app.t(
        'ارفع صور المستندات المطلوبة (شهادة الثانوية، بطاقة الرقم القومي، صورة شخصية)',
        'Upload required document photos (high school certificate, national ID, personal photo)',
      ),
    ),
    OnboardingStep(
      icon: Icons.payments_rounded,
      title: app.t('ادفع رسوم الخدمة', 'Pay Service Fee'),
      description: app.t(
        'ادفع رسوم الخدمة عبر فودافون كاش، إنستاباي، أو فوري. سيتم مراجعة الدفع من المكتب',
        'Pay the service fee via Vodafone Cash, InstaPay, or Fawry. The payment will be reviewed by the office',
      ),
    ),
    OnboardingStep(
      icon: Icons.check_circle_rounded,
      title: app.t('تتبع حالتك', 'Track Your Status'),
      description: app.t(
        'تابع حالة تقديمك في تبويب "تقديماتي". ستحصل على إشعارات عند تحديث الحالة',
        'Track your application status in the "My Applications" tab. You will receive notifications when the status updates',
      ),
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _steps.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  void _skipOnboarding() {
    _completeOnboarding();
  }

  Future<void> _completeOnboarding() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      // Mark onboarding as completed in Firestore
      // This would require adding an onboardingCompleted flag to user profile
    }
    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kDarkBg,
      body: SafeArea(
        child: Column(
          children: [
            // Skip button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _skipOnboarding,
                    child: Text(
                      app.t('تخطي', 'Skip'),
                      style: GoogleFonts.cairo(
                        color: kTextSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Page content
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                itemCount: _steps.length,
                itemBuilder: (context, index) {
                  return _buildStep(_steps[index]);
                },
              ),
            ),
            // Page indicators
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _steps.length,
                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    height: 8,
                    width: _currentPage == index ? 24 : 8,
                    decoration: BoxDecoration(
                      color: _currentPage == index ? kGold : kTextSecondary.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            ),
            // Next button
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _nextPage,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kGold,
                    foregroundColor: kNavy,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    _currentPage == _steps.length - 1
                        ? app.t('ابدأ الآن', 'Get Started')
                        : app.t('التالي', 'Next'),
                    style: GoogleFonts.cairo(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep(OnboardingStep step) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [kGold.withValues(alpha: 0.3), kNavy.withValues(alpha: 0.3)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: kGold.withValues(alpha: 0.5), width: 2),
            ),
            child: Icon(
              step.icon,
              size: 56,
              color: kGold,
            ),
          ),
          const SizedBox(height: 32),
          Text(
            step.title,
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: kTextPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            step.description,
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(
              fontSize: 15,
              color: kTextSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class OnboardingStep {
  final IconData icon;
  final String title;
  final String description;

  OnboardingStep({
    required this.icon,
    required this.title,
    required this.description,
  });
}
