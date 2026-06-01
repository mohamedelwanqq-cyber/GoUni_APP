import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/theme/app_design.dart';
import 'go_uni_app_bar.dart';
import 'scene_3d.dart';

/// Black 3D scene background (grid + isometric shapes).
class CyberBackground extends StatelessWidget {
  final Widget child;
  final bool showOrbs;

  const CyberBackground({super.key, required this.child, this.showOrbs = true});

  @override
  Widget build(BuildContext context) {
    return Scene3DBackground(showScene: showOrbs, child: child);
  }
}

/// Glass panel with optional 3D tilt on press.
class GlassCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final double depth;
  final Color? accent;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.depth = 8,
    this.accent,
  });

  @override
  State<GlassCard> createState() => _GlassCardState();
}

class _GlassCardState extends State<GlassCard> {
  @override
  Widget build(BuildContext context) {
    return Card3D(
      padding: widget.padding,
      onTap: widget.onTap,
      child: widget.child,
    );
  }
}

/// Gradient glow CTA button.
class GlowButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;

  const GlowButton({
    super.key,
    required this.label,
    this.onPressed,
    this.loading = false,
    this.icon,
  });

  @override
  State<GlowButton> createState() => _GlowButtonState();
}

class _GlowButtonState extends State<GlowButton> {
  double _scale = 1;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: widget.onPressed == null ? null : (_) => setState(() => _scale = 0.96),
      onTapUp: (_) => setState(() => _scale = 1),
      onTapCancel: () => setState(() => _scale = 1),
      onTap: widget.loading ? null : widget.onPressed,
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 120),
        child: Container(
          height: 54,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppDesign.radiusButton),
            color: widget.onPressed == null && !widget.loading
                ? kElevated
                : kHighlight,
            border: Border.all(
              color: kHighlight.withValues(
                alpha: widget.onPressed == null ? 0.15 : 0.35,
              ),
            ),
            boxShadow: AppDesign.depthShadow(
              lift: widget.onPressed == null ? 4 : 14,
            ),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.loading ? null : widget.onPressed,
              borderRadius: BorderRadius.circular(AppDesign.radiusButton),
              child: Center(
                child: widget.loading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: kVoidBlack,
                          strokeWidth: 2,
                        ),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (widget.icon != null) ...[
                            Icon(widget.icon, color: Colors.white, size: 20),
                            const SizedBox(width: 8),
                          ],
                          Text(
                            widget.label,
                            style: GoogleFonts.cairo(
                              fontWeight: FontWeight.w800,
                              color: widget.onPressed == null && !widget.loading
                                  ? kTextSecondary
                                  : kVoidBlack,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Floating glass bottom navigation.
class CyberFloatingNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<CyberNavItem> items;

  const CyberFloatingNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppDesign.radiusNav),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            height: 72,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              color: kSurface3D.withValues(alpha: 0.95),
              borderRadius: BorderRadius.circular(AppDesign.radiusNav),
              border: Border.all(color: kHighlight.withValues(alpha: 0.12)),
              boxShadow: AppDesign.depthShadow(lift: 20),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(items.length, (i) {
                final selected = i == currentIndex;
                final item = items[i];
                return Expanded(
                  child: GestureDetector(
                    onTap: () => onTap(i),
                    behavior: HitTestBehavior.opaque,
                    child: AnimatedContainer(
                      duration: AppDesign.duration,
                      curve: AppDesign.curve,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: selected
                          ? BoxDecoration(
                              borderRadius: BorderRadius.circular(18),
                              color: kHighlight,
                              boxShadow: AppDesign.depthShadow(lift: 8),
                            )
                          : null,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            item.icon,
                            color: selected ? kVoidBlack : kTextSecondary,
                            size: selected ? 24 : 22,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.cairo(
                              fontSize: 10,
                              fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                              color: selected ? kVoidBlack : kTextSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class CyberNavItem {
  final IconData icon;
  final String label;
  const CyberNavItem({required this.icon, required this.label});
}

/// Glass app bar for inner screens.
class CyberAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final VoidCallback? onMenu;
  final Widget? trailing;

  const CyberAppBar({super.key, required this.title, this.onMenu, this.trailing});

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: AppBar(
          backgroundColor: kDarkCard.withValues(alpha: 0.55),
          elevation: 0,
          centerTitle: true,
          leading: GoUniAppBar.backLeading(context, color: kTextPrimary) ??
              (onMenu != null
                  ? IconButton(
                      icon: const Icon(Icons.menu_rounded, color: kTextPrimary),
                      onPressed: onMenu,
                    )
                  : null),
          automaticallyImplyLeading: false,
          title: Text(
            title,
            style: GoogleFonts.cairo(
              fontWeight: FontWeight.w800,
              fontSize: 17,
              color: kTextPrimary,
            ),
          ),
          actions: trailing != null ? [trailing!] : null,
        ),
      ),
    );
  }
}

/// Cinematic loading indicator.
class CyberLoading extends StatefulWidget {
  final String? message;

  const CyberLoading({super.key, this.message});

  @override
  State<CyberLoading> createState() => _CyberLoadingState();
}

class _CyberLoadingState extends State<CyberLoading> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))
      ..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _ctrl,
            builder: (_, __) => SizedBox(
              width: 56,
              height: 56,
              child: CustomPaint(
                painter: _RingPainter(_ctrl.value),
              ),
            ),
          ),
          if (widget.message != null) ...[
            const SizedBox(height: 20),
            Text(
              widget.message!,
              style: GoogleFonts.cairo(color: kTextSecondary, fontSize: 14),
            ),
          ],
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double t;
  _RingPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2 - 4;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        colors: const [kHighlight, kAccentSilver, kHighlight, kAccentSilver],
        transform: GradientRotation(t * math.pi * 2),
      ).createShader(Rect.fromCircle(center: center, radius: r));
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: r),
      t * math.pi * 2,
      math.pi * 1.4,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.t != t;
}

/// Main shell: background + body + optional floating nav.
class CyberScaffold extends StatelessWidget {
  final Widget body;
  final Widget? drawer;
  final PreferredSizeWidget? appBar;
  final int? navIndex;
  final ValueChanged<int>? onNavTap;
  final List<CyberNavItem>? navItems;
  final GlobalKey<ScaffoldState>? scaffoldKey;

  const CyberScaffold({
    super.key,
    required this.body,
    this.drawer,
    this.appBar,
    this.navIndex,
    this.onNavTap,
    this.navItems,
    this.scaffoldKey,
  });

  @override
  Widget build(BuildContext context) {
    final hasNav = navIndex != null && onNavTap != null && navItems != null;

    return Scaffold(
      key: scaffoldKey,
      backgroundColor: Colors.transparent,
      extendBody: hasNav,
      drawer: drawer,
      appBar: appBar,
      body: CyberBackground(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              bottom: hasNav ? 88 : 0,
              child: body,
            ),
            if (hasNav)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: CyberFloatingNav(
                  currentIndex: navIndex!,
                  onTap: onNavTap!,
                  items: navItems!,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Stat chip with glow for dashboards.
class CyberStatChip extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color? glow;

  const CyberStatChip({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    this.glow,
  });

  @override
  Widget build(BuildContext context) {
    final c = glow ?? kCyanGlow;
    return GlassCard(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      accent: c,
      child: Column(
        children: [
          Icon(icon, color: c, size: 22),
          const SizedBox(height: 6),
          Text(
            value,
            style: GoogleFonts.cairo(
              fontWeight: FontWeight.w800,
              color: kTextPrimary,
              fontSize: 18,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.cairo(fontSize: 11, color: kTextSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Section title with gradient line.
class CyberSectionTitle extends StatelessWidget {
  final String title;
  final String? subtitle;

  const CyberSectionTitle({super.key, required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.cairo(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: kTextPrimary,
          ),
          textAlign: TextAlign.start,
        ),
        if (subtitle != null)
          Text(
            subtitle!,
            style: GoogleFonts.cairo(fontSize: 12, color: kTextSecondary),
            textAlign: TextAlign.start,
          ),
        const SizedBox(height: 8),
        Container(
          height: 2,
          width: 48,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(2),
            color: kHighlight.withValues(alpha: 0.5),
          ),
        ),
      ],
    );
  }
}
