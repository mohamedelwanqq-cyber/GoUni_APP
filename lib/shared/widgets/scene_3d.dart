import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

/// Black background + perspective grid + floating isometric 3D shapes.
class Scene3DBackground extends StatefulWidget {
  final Widget child;
  final bool showScene;

  const Scene3DBackground({super.key, required this.child, this.showScene = true});

  @override
  State<Scene3DBackground> createState() => _Scene3DBackgroundState();
}

class _Scene3DBackgroundState extends State<Scene3DBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 18))
      ..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: kVoidBlack),
        if (widget.showScene)
          AnimatedBuilder(
            animation: _ctrl,
            builder: (_, __) => CustomPaint(
              painter: _Scene3DPainter(_ctrl.value),
              size: Size.infinite,
            ),
          ),
        widget.child,
      ],
    );
  }
}

/// Hero isometric model for splash / empty states.
class Hero3DModel extends StatefulWidget {
  final double width;
  final double height;

  const Hero3DModel({super.key, this.width = 220, this.height = 180});

  @override
  State<Hero3DModel> createState() => _Hero3DModelState();
}

class _Hero3DModelState extends State<Hero3DModel> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _float;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 5))
      ..repeat(reverse: true);
    _float = Tween<double>(begin: -8, end: 8).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _float,
      builder: (_, __) => Transform.translate(
        offset: Offset(0, _float.value),
        child: CustomPaint(
          size: Size(widget.width, widget.height),
          painter: _HeroModelPainter(),
        ),
      ),
    );
  }
}

/// Raised 3D card — neumorphic depth on pure black.
class Card3D extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final double elevation;

  const Card3D({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.elevation = 14,
  });

  @override
  State<Card3D> createState() => _Card3DState();
}

class _Card3DState extends State<Card3D> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final lift = _pressed ? widget.elevation * 0.35 : widget.elevation;
    final matrix = Matrix4.identity()
      ..setEntry(3, 2, 0.0012)
      ..rotateX(_pressed ? 0.03 : 0.015);

    Widget card = Transform(
      transform: matrix,
      alignment: Alignment.center,
      child: Container(
        padding: widget.padding ?? const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: kSurface3D,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: kHighlight.withValues(alpha: 0.12),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.85),
              blurRadius: lift,
              offset: Offset(0, lift * 0.55),
            ),
            BoxShadow(
              color: kHighlight.withValues(alpha: 0.06),
              blurRadius: 2,
              offset: const Offset(0, -1),
            ),
          ],
        ),
        child: widget.child,
      ),
    );

    if (widget.onTap == null) return card;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: card,
    );
  }
}

// ——— Painters ———

class _Scene3DPainter extends CustomPainter {
  final double t;
  _Scene3DPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    _drawGrid(canvas, size);
    // Keep background subtle — no large shapes over content.
  }

  void _drawGrid(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = kHighlight.withValues(alpha: 0.06)
      ..strokeWidth = 1;
    const horizon = 0.42;
    final baseY = size.height * horizon;
    for (var i = 0; i <= 14; i++) {
      final x = size.width * (i / 14);
      canvas.drawLine(Offset(x, baseY), Offset(x + size.width * 0.15, size.height), paint);
    }
    for (var j = 0; j <= 10; j++) {
      final y = baseY + (size.height - baseY) * (j / 10);
      final spread = 0.12 + (j / 10) * 0.35;
      canvas.drawLine(
        Offset(size.width * (0.5 - spread), y),
        Offset(size.width * (0.5 + spread), y),
        paint,
      );
    }
  }

  void _drawIsoStack(Canvas canvas, Offset center, double unit, double rot, double alpha) {
    final m = _isoMatrix(rot);
    void plate(double y, double w, double d, Color top, Color side) {
      final hw = w / 2;
      final hd = d / 2;
      final verts = [
        _iso(-hw, y, -hd, m, center, unit),
        _iso(hw, y, -hd, m, center, unit),
        _iso(hw, y, hd, m, center, unit),
        _iso(-hw, y, hd, m, center, unit),
      ];
      final path = Path()..addPolygon(verts, true);
      canvas.drawPath(
        path,
        Paint()
          ..color = top.withValues(alpha: alpha)
          ..style = PaintingStyle.fill,
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = kHighlight.withValues(alpha: 0.08 * alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
      // front edge thickness
      final front = Path()
        ..moveTo(verts[2].dx, verts[2].dy)
        ..lineTo(verts[2].dx, verts[2].dy + unit * 0.35)
        ..lineTo(verts[1].dx, verts[1].dy + unit * 0.35)
        ..lineTo(verts[1].dx, verts[1].dy)
        ..close();
      canvas.drawPath(front, Paint()..color = side.withValues(alpha: alpha * 0.9));
    }

    plate(0, 2.4, 1.6, kElevated, kSurface3D);
    plate(0.55, 2.0, 1.3, kSurface3D, const Color(0xFF0E0E0E));
    plate(1.05, 1.6, 1.0, const Color(0xFF222222), const Color(0xFF0A0A0A));
  }

  @override
  bool shouldRepaint(covariant _Scene3DPainter old) => old.t != t;
}

class _HeroModelPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.62);
    const unit = 28.0;
    final m = _isoMatrix(-0.45);

    void plate(double y, double w, double d, Color top, Color left, Color right) {
      final hw = w / 2;
      final hd = d / 2;
      final topVerts = [
        _iso(-hw, y, -hd, m, center, unit),
        _iso(hw, y, -hd, m, center, unit),
        _iso(hw, y, hd, m, center, unit),
        _iso(-hw, y, hd, m, center, unit),
      ];
      final depth = unit * 0.42;
      final pathTop = Path()..addPolygon(topVerts, true);
      canvas.drawPath(pathTop, Paint()..color = top);
      canvas.drawPath(
        pathTop,
        Paint()
          ..color = kHighlight.withValues(alpha: 0.15)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );

      final rightFace = Path()
        ..moveTo(topVerts[2].dx, topVerts[2].dy)
        ..lineTo(topVerts[2].dx + depth * 0.7, topVerts[2].dy + depth * 0.5)
        ..lineTo(topVerts[1].dx + depth * 0.7, topVerts[1].dy + depth * 0.5)
        ..lineTo(topVerts[1].dx, topVerts[1].dy)
        ..close();
      canvas.drawPath(rightFace, Paint()..color = right);

      final leftFace = Path()
        ..moveTo(topVerts[3].dx, topVerts[3].dy)
        ..lineTo(topVerts[3].dx - depth * 0.5, topVerts[3].dy + depth * 0.55)
        ..lineTo(topVerts[2].dx - depth * 0.2, topVerts[2].dy + depth * 0.55)
        ..lineTo(topVerts[2].dx, topVerts[2].dy)
        ..close();
      canvas.drawPath(leftFace, Paint()..color = left);
    }

    // Base platform
    plate(0, 3.2, 2.2, kElevated, const Color(0xFF101010), const Color(0xFF1A1A1A));
    // Middle — documents layer
    plate(0.7, 2.5, 1.6, kSurface3D, const Color(0xFF161616), const Color(0xFF222222));
    // Top — cap block
    plate(1.35, 1.4, 1.1, const Color(0xFF2A2A2A), const Color(0xFF1E1E1E), const Color(0xFF333333));

    // Graduation accent (small cube on top)
    final capCenter = _iso(0, 2.0, 0, m, center, unit);
    canvas.drawCircle(
      capCenter + const Offset(0, -unit * 0.55),
      unit * 0.22,
      Paint()..color = kHighlight.withValues(alpha: 0.9),
    );
    canvas.drawLine(
      capCenter + Offset(-unit * 0.5, -unit * 0.55),
      capCenter + Offset(unit * 0.5, -unit * 0.55),
      Paint()
        ..color = kHighlight
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );

    // Soft ground shadow
    final shadow = Paint()
      ..color = Colors.black.withValues(alpha: 0.5)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);
    canvas.drawOval(
      Rect.fromCenter(
        center: center + Offset(0, unit * 0.35),
        width: unit * 4.2,
        height: unit * 0.9,
      ),
      shadow,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

List<double> _isoMatrix(double rot) {
  final c = math.cos(rot);
  final s = math.sin(rot);
  return [c, s];
}

Offset _iso(double x, double y, double z, List<double> rot, Offset center, double unit) {
  final rx = x * rot[0] - z * rot[1];
  final rz = x * rot[1] + z * rot[0];
  const angle = 0.52; // ~30°
  final px = (rx - rz) * math.cos(angle);
  final py = y + (rx + rz) * math.sin(angle);
  return Offset(center.dx + px * unit, center.dy + py * unit);
}
