import 'dart:math';
import 'package:flutter/material.dart';
import '../models/brand.dart';
import '../data/brands_data.dart';
import '../core/theme.dart';

String _abbrevSegment(WheelSegment seg) {
  if (seg.label.toUpperCase().contains('JACKPOT')) return '★ WIN';
  final raw = seg.sublabel.isNotEmpty ? seg.sublabel : seg.label;
  if (raw.contains('Life Spin')) return 'LIFE ★';
  if (raw.contains('Buy 1 Get 1')) return 'B1G1';
  if (raw.contains('1 Month Free')) return '1M FREE';
  if (raw.length > 8) return '${raw.substring(0, 7)}…';
  return raw;
}

class WheelPainter extends CustomPainter {
  const WheelPainter({
    required this.segments,
    required this.rotationAngle,
    this.showPointer = true,
  });
  final List<WheelSegment> segments;
  final double rotationAngle;
  final bool showPointer;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;
    final n = segments.length;
    final sweep = (2 * pi) / n;
    final hubR = r * 0.18;

    // ── 1. Wheel drop shadow ─────────────────────────────────────────────────
    canvas.drawShadow(
      Path()..addOval(Rect.fromCircle(center: c, radius: r)),
      Colors.black, 20, true,
    );

    // ── 2. Segments with radial gradient ────────────────────────────────────
    for (var i = 0; i < n; i++) {
      final start = rotationAngle - pi / 2 + i * sweep;
      final base  = segments[i].color;
      final light = Color.lerp(base, Colors.white, 0.30)!;
      final dark  = Color.lerp(base, Colors.black, 0.35)!;
      final rect  = Rect.fromCircle(center: c, radius: r);
      canvas.drawArc(
        rect, start, sweep, true,
        Paint()
          ..shader = RadialGradient(
            colors: [light, base, dark],
            stops: const [0.0, 0.52, 1.0],
          ).createShader(rect),
      );
    }

    // ── 3. Dividers ──────────────────────────────────────────────────────────
    for (var i = 0; i < n; i++) {
      final angle = rotationAngle - pi / 2 + i * sweep;
      final edge  = Offset(c.dx + r * cos(angle), c.dy + r * sin(angle));
      canvas.drawLine(c, edge,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.20)
          ..strokeWidth = 5
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
      canvas.drawLine(c, edge,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.60)
          ..strokeWidth = 1.2,
      );
    }

    // ── 4. 80 alternating gold/dark-gold teeth band ──────────────────────────
    const teethCount = 80;
    const teethSweep = (2 * pi) / teethCount;
    final toothOuter = r - 3;
    final toothInner = r - 12;
    const goldColor  = Color(0xFFFFD700);
    const darkGold   = Color(0xFFA07800);
    for (var i = 0; i < teethCount; i++) {
      final a = i * teethSweep;
      final toothPath = Path()
        ..moveTo(c.dx + toothInner * cos(a),               c.dy + toothInner * sin(a))
        ..lineTo(c.dx + toothOuter * cos(a),               c.dy + toothOuter * sin(a))
        ..arcTo(Rect.fromCircle(center: c, radius: toothOuter), a, teethSweep, false)
        ..lineTo(c.dx + toothInner * cos(a + teethSweep),  c.dy + toothInner * sin(a + teethSweep))
        ..arcTo(Rect.fromCircle(center: c, radius: toothInner), a + teethSweep, -teethSweep, false)
        ..close();
      canvas.drawPath(toothPath, Paint()..color = i.isEven ? goldColor : darkGold);
    }

    // ── 5. Gold gradient ring border ─────────────────────────────────────────
    final ringRect = Rect.fromCircle(center: c, radius: r);
    canvas.drawCircle(c, r - 1,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: const [Color(0xFFFFF9C4), Color(0xFFFFD700), Color(0xFF8B6914)],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(ringRect),
    );

    // ── 6. Segment content: single reward text at 65% radius ─────────────────
    const txShadow = [Shadow(color: Colors.black87, blurRadius: 3, offset: Offset(0, 1))];
    final maxW = r * 0.50;
    for (var i = 0; i < n; i++) {
      final mid      = rotationAngle - pi / 2 + i * sweep + sweep / 2;
      final contentR = r * 0.65;
      final pos      = Offset(c.dx + contentR * cos(mid), c.dy + contentR * sin(mid));

      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(mid + pi / 2);

      final tp = TextPainter(
        text: TextSpan(
          text: _abbrevSegment(segments[i]),
          style: const TextStyle(
            color: Colors.white, fontSize: 9.0, fontWeight: FontWeight.w900,
            shadows: txShadow,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: maxW);
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));

      canvas.restore();
    }

    // ── 7. Center hub ─────────────────────────────────────────────────────────
    canvas.drawCircle(c, hubR + 8,
      Paint()
        ..color = R.magenta.withValues(alpha: 0.40)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    canvas.drawCircle(c, hubR,
      Paint()
        ..shader = RadialGradient(
          colors: const [Color(0xFFFF6EA0), Color(0xFFCC2060), Color(0xFF5A1FAA)],
          stops: const [0.0, 0.50, 1.0],
        ).createShader(Rect.fromCircle(center: c, radius: hubR)),
    );
    canvas.drawCircle(c, hubR,
      Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = 2.5,
    );
    final spinP = TextPainter(
      text: const TextSpan(
        text: 'SPIN',
        style: TextStyle(
          color: Colors.white, fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 0.8,
          shadows: [Shadow(color: Colors.black54, blurRadius: 4, offset: Offset(0, 1))],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    spinP.paint(canvas, c - Offset(spinP.width / 2, spinP.height / 2));

    // ── 8. Pointer ────────────────────────────────────────────────────────────
    if (showPointer) {
      final px = c.dx;
      const hw = 14.0;
      const ph = 24.0;
      final pPath = Path()
        ..moveTo(px - hw, 0)
        ..lineTo(px + hw, 0)
        ..lineTo(px,      ph)
        ..close();
      canvas.drawShadow(pPath, Colors.black87, 6, false);
      canvas.drawPath(pPath,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFF9C4), Color(0xFFFFD700), Color(0xFFB8860B)],
          ).createShader(Rect.fromLTWH(px - hw, 0, hw * 2, ph)),
      );
      canvas.drawPath(pPath,
        Paint()
          ..color = const Color(0xFF8B6914)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );
    }
  }

  @override
  bool shouldRepaint(WheelPainter old) =>
      old.rotationAngle != rotationAngle ||
      old.segments != segments ||
      old.showPointer != showPointer;
}

// ─────────────────────────────────────────────────────────────────────────────
// IdleWheel — slow-rotating preview wheel used on splash & premium screens
// ─────────────────────────────────────────────────────────────────────────────
class IdleWheel extends StatefulWidget {
  const IdleWheel({super.key, this.size = 64});
  final double size;

  @override
  State<IdleWheel> createState() => _IdleWheelState();
}

class _IdleWheelState extends State<IdleWheel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 10),
  )..repeat();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _ctrl,
        builder: (_, _) => Transform.rotate(
          angle: _ctrl.value * 2 * pi,
          child: CustomPaint(
            size: Size.square(widget.size),
            painter: WheelPainter(
              segments: kFreeSegments,
              rotationAngle: 0,
              showPointer: false,
            ),
          ),
        ),
      );
}
