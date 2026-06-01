import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/theme/app_design.dart';
import 'cyber_ui.dart';

class AppGoldButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;

  const AppGoldButton({
    super.key,
    required this.label,
    this.onPressed,
    this.loading = false,
    this.icon,
  });

  @override
  State<AppGoldButton> createState() => _AppGoldButtonState();
}

class _AppGoldButtonState extends State<AppGoldButton> {
  @override
  Widget build(BuildContext context) {
    return GlowButton(
      label: widget.label,
      loading: widget.loading,
      onPressed: widget.onPressed,
      icon: widget.icon,
    );
  }
}

class AppLoading extends StatelessWidget {
  const AppLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return const CyberLoading();
  }
}

class AppEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 56, color: kTextSecondary),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: kTextPrimary,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(fontSize: 13, color: kTextSecondary),
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 20),
              AppGoldButton(label: actionLabel!, onPressed: onAction),
            ],
          ],
        ),
      ),
    );
  }
}

class AppErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const AppErrorBanner({super.key, required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: kRed.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppDesign.radiusButton),
        border: Border.all(color: kRed.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          if (onRetry != null)
            TextButton(
              onPressed: onRetry,
              child: Text(
                app.t('إعادة المحاولة', 'Retry'),
                style: GoogleFonts.cairo(color: kRed, fontWeight: FontWeight.w700),
              ),
            ),
          Expanded(
            child: Text(
              message,
              textAlign: TextAlign.start,
              style: GoogleFonts.cairo(color: const Color(0xFFFF8A80), fontSize: 13),
            ),
          ),
          const Icon(Icons.error_outline, color: kRed, size: 20),
        ],
      ),
    );
  }
}

class AppStatusBadge extends StatelessWidget {
  final String label;
  final Color color;

  const AppStatusBadge({super.key, required this.label, required this.color});

  factory AppStatusBadge.fromStatus(String status) {
    String label;
    Color color;
    switch (status) {
      case 'accepted':
        label = app.t('مقبول', 'Accepted');
        color = kGreen;
        break;
      case 'rejected':
        label = app.t('مرفوض', 'Rejected');
        color = kRed;
        break;
      case 'reviewing':
        label = app.t('مراجعة', 'Reviewing');
        color = kOrange;
        break;
      default:
        label = app.t('انتظار', 'Pending');
        color = kGold;
    }
    return AppStatusBadge(label: label, color: color);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppDesign.radiusBadge),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        style: GoogleFonts.cairo(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class AppAnimatedProgress extends StatefulWidget {
  final double value;
  final double height;

  const AppAnimatedProgress({super.key, required this.value, this.height = 10});

  @override
  State<AppAnimatedProgress> createState() => _AppAnimatedProgressState();
}

class _AppAnimatedProgressState extends State<AppAnimatedProgress> {
  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: widget.value.clamp(0, 1)),
      duration: AppDesign.duration,
      curve: AppDesign.curve,
      builder: (_, v, __) => ClipRRect(
        borderRadius: BorderRadius.circular(widget.height),
        child: ShaderMask(
          shaderCallback: (bounds) => kCyberGradient.createShader(bounds),
          blendMode: BlendMode.srcIn,
          child: LinearProgressIndicator(
            value: v,
            minHeight: widget.height,
            backgroundColor: kDarkBorder,
            valueColor: const AlwaysStoppedAnimation(Colors.white),
          ),
        ),
      ),
    );
  }
}

/// Staggered fade + slide — animates once per mount (safe inside StreamBuilder).
class StaggerItem extends StatefulWidget {
  final int index;
  final Widget child;

  const StaggerItem({super.key, required this.index, required this.child});

  @override
  State<StaggerItem> createState() => _StaggerItemState();
}

class _StaggerItemState extends State<StaggerItem> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppDesign.duration + Duration(milliseconds: widget.index * 50),
    );
    _fade = CurvedAnimation(parent: _controller, curve: AppDesign.curve);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _fade,
      builder: (context, child) {
        final v = _fade.value;
        return Opacity(
          opacity: v,
          child: Transform.translate(
            offset: Offset(0, (1 - v) * 16),
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}

class AppDarkField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscure;
  final Widget? suffix;
  final TextInputType? keyboard;
  final ValueChanged<String>? onSubmitted;

  const AppDarkField({
    super.key,
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscure = false,
    this.suffix,
    this.keyboard,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboard,
      textAlign: TextAlign.start,
      style: GoogleFonts.cairo(color: kTextPrimary),
      onSubmitted: onSubmitted,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.cairo(color: kTextSecondary),
        prefixIcon: Icon(icon, color: kGold, size: 20),
        suffixIcon: suffix,
        filled: true,
        fillColor: kDarkCard.withValues(alpha: 0.85),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDesign.radiusButton),
          borderSide: BorderSide(color: kCyanGlow.withValues(alpha: 0.15)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDesign.radiusButton),
          borderSide: BorderSide(color: kDarkBorder.withValues(alpha: 0.9)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDesign.radiusButton),
          borderSide: const BorderSide(color: kCyanGlow, width: 1.4),
        ),
      ),
    );
  }
}
