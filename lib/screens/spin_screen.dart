import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme.dart';
import '../models/brand.dart';
import '../data/brands_data.dart';
import '../state/app_state_instance.dart';
import '../widgets/press_btn.dart';
import '../widgets/wheel_painter.dart';

// ─────────────────────────────────────────────────────────────────────────────
// AdCountdownDialog — 3-second simulated ad countdown
// ─────────────────────────────────────────────────────────────────────────────
class AdCountdownDialog extends StatefulWidget {
  const AdCountdownDialog({super.key});
  @override
  State<AdCountdownDialog> createState() => _AdCountdownDialogState();
}

class _AdCountdownDialogState extends State<AdCountdownDialog> {
  int _n = 3;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_n <= 1) { _timer?.cancel(); Navigator.of(context).pop(); return; }
      setState(() => _n--);
    });
  }

  @override
  void dispose() { _timer?.cancel(); super.dispose(); }

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: R.cardBg,
    title: const Text('Watching Ad…', style: R.title),
    content: Column(mainAxisSize: MainAxisSize.min, children: [
      Text('$_n', style: const TextStyle(color: R.magenta, fontSize: 52, fontWeight: FontWeight.w900)),
      const SizedBox(height: 6),
      const Text('Ad playing (simulated)', style: R.caption),
    ]),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Confetti
// ─────────────────────────────────────────────────────────────────────────────
class _ConfettiPiece {
  const _ConfettiPiece({
    required this.x, required this.startY, required this.speed,
    required this.size, required this.color, required this.rotation,
    required this.rotSpeed, required this.shape,
    required this.wobble, required this.wobbleSpeed,
  });
  final double x, startY, speed, size, rotation, rotSpeed, wobble, wobbleSpeed;
  final Color color;
  final int shape; // 0=rect 1=circle 2=diamond 3=star
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter({required this.t, required this.pieces});
  final double t;
  final List<_ConfettiPiece> pieces;

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in pieces) {
      final x = (p.x + sin(p.wobble + t * p.wobbleSpeed) * 0.04) * size.width;
      final y = (p.startY + t * p.speed) * size.height;
      if (y > size.height + 20) continue;
      final fade = (1.0 - ((y / size.height - 0.65) / 0.35).clamp(0.0, 1.0));
      final paint = Paint()..color = p.color.withValues(alpha: fade.clamp(0.0, 1.0));
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.rotation + t * p.rotSpeed);
      switch (p.shape) {
        case 0:
          canvas.drawRect(Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 0.45), paint);
        case 1:
          canvas.drawCircle(Offset.zero, p.size * 0.45, paint);
        case 2:
          final d = p.size * 0.6;
          canvas.drawPath(Path()..moveTo(0, -d)..lineTo(d * 0.6, 0)..lineTo(0, d)..lineTo(-d * 0.6, 0)..close(), paint);
        default:
          final outer = p.size * 0.55;
          final inner = p.size * 0.22;
          final starPath = Path();
          for (int j = 0; j < 10; j++) {
            final a = j * pi / 5 - pi / 2;
            final r = j.isEven ? outer : inner;
            if (j == 0) { starPath.moveTo(r * cos(a), r * sin(a)); }
            else        { starPath.lineTo(r * cos(a), r * sin(a)); }
          }
          canvas.drawPath(starPath..close(), paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}

// ─────────────────────────────────────────────────────────────────────────────
// SpinResultDialog — full-screen win celebration with confetti
// ─────────────────────────────────────────────────────────────────────────────
class SpinResultDialog extends StatefulWidget {
  const SpinResultDialog({super.key, required this.segment, this.reward});
  final WheelSegment segment;
  final Reward? reward;

  @override
  State<SpinResultDialog> createState() => _SpinResultDialogState();
}

class _SpinResultDialogState extends State<SpinResultDialog>
    with TickerProviderStateMixin {
  late final AnimationController _confettiCtrl = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 3000),
  )..forward();
  late final AnimationController _scaleCtrl = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 800),
  )..forward();
  late final AnimationController _checkCtrl = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 500),
  );
  late final Animation<double> _scale = Tween<double>(begin: 0.3, end: 1.0)
      .animate(CurvedAnimation(parent: _scaleCtrl, curve: Curves.elasticOut));
  late final Animation<double> _check = Tween<double>(begin: 0.0, end: 1.0)
      .animate(CurvedAnimation(parent: _checkCtrl, curve: Curves.elasticOut));

  late final List<_ConfettiPiece> _pieces;

  static const _celebColors = [
    Color(0xFFFFD700), Color(0xFFFF4E8A), Color(0xFF7B2FBE),
    Color(0xFFCC2060), Color(0xFFFF6D00), Color(0xFFFFFFFF),
    Color(0xFF00E5FF), Color(0xFF69F0AE),
  ];

  @override
  void initState() {
    super.initState();
    HapticFeedback.heavyImpact();
    Future.delayed(const Duration(milliseconds: 200), () { if (mounted) HapticFeedback.mediumImpact(); });
    Future.delayed(const Duration(milliseconds: 400), () { if (mounted) HapticFeedback.lightImpact(); });
    final rng = Random();
    _pieces = List.generate(80, (_) => _ConfettiPiece(
      x: rng.nextDouble(),
      startY: -0.05 - rng.nextDouble() * 0.25,
      speed: 0.55 + rng.nextDouble() * 0.65,
      size: 5.0 + rng.nextDouble() * 7.0,
      color: _celebColors[rng.nextInt(_celebColors.length)],
      rotation: rng.nextDouble() * 2 * pi,
      rotSpeed: (rng.nextDouble() - 0.5) * 10,
      shape: rng.nextInt(4),
      wobble: rng.nextDouble() * 2 * pi,
      wobbleSpeed: 1.5 + rng.nextDouble() * 3.0,
    ));
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) _checkCtrl.forward();
    });
  }

  @override
  void dispose() {
    _confettiCtrl.dispose();
    _scaleCtrl.dispose();
    _checkCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final brandId = widget.segment.label.toLowerCase().replaceAll(' ', '').replaceAll("'", '');
    final bls = kBLS[brandId];
    final brandColor = bls?.bg ?? widget.segment.color;
    final rewardText = widget.segment.sublabel.isNotEmpty ? widget.segment.sublabel : widget.segment.label;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.zero,
      child: SizedBox.expand(
        child: Stack(
          children: [
            GestureDetector(child: Container(color: Colors.black.withValues(alpha: 0.75))),
            AnimatedBuilder(
              animation: _confettiCtrl,
              builder: (_, _) => CustomPaint(
                painter: _ConfettiPainter(t: _confettiCtrl.value, pieces: _pieces),
                size: Size.infinite,
              ),
            ),
            Center(
              child: ScaleTransition(
                scale: _scale,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 28),
                  decoration: BoxDecoration(
                    color: R.cardBg,
                    borderRadius: BorderRadius.circular(R.radiusLg),
                    boxShadow: [BoxShadow(color: brandColor.withValues(alpha: 0.45), blurRadius: 36, spreadRadius: 2)],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(R.radiusLg),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                        color: brandColor,
                        child: Column(children: [
                          bls != null
                              ? FittedBox(fit: BoxFit.scaleDown,
                                  child: Text(bls.label, style: bls.style, textAlign: TextAlign.center))
                              : Text(widget.segment.label.isNotEmpty ? widget.segment.label[0] : '?',
                                  style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w900)),
                          const SizedBox(height: 14),
                          Text(rewardText,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 28,
                              shadows: [Shadow(color: Colors.black38, blurRadius: 4)]),
                            textAlign: TextAlign.center),
                        ]),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                          ScaleTransition(
                            scale: _check,
                            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                              Container(
                                width: 28, height: 28,
                                decoration: const BoxDecoration(color: Color(0xFF4CAF50), shape: BoxShape.circle),
                                alignment: Alignment.center,
                                child: const Icon(Icons.check_rounded, color: Colors.white, size: 18),
                              ),
                              const SizedBox(width: 8),
                              const Text('Saved to Wallet', style: R.caption),
                            ]),
                          ),
                          if (widget.segment.coins > 0) ...[
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFD700).withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: const Color(0xFFFFD700)),
                              ),
                              child: Row(mainAxisSize: MainAxisSize.min, children: [
                                const Icon(Icons.toll_rounded, color: Color(0xFFFFD700), size: 16),
                                const SizedBox(width: 6),
                                Text('+${widget.segment.coins} Coins Earned',
                                  style: const TextStyle(color: Color(0xFFFFD700), fontWeight: FontWeight.w800, fontSize: 13)),
                              ]),
                            ),
                          ],
                          const SizedBox(height: 18),
                          Row(children: [
                            Expanded(
                              child: PressBtn(
                                onTap: () {
                                  final messenger = ScaffoldMessenger.of(context);
                                  Navigator.of(context).pop();
                                  messenger.showSnackBar(const SnackBar(content: Text('Redirecting to offer…'), backgroundColor: Color(0xFF221A3A)));
                                },
                                child: Container(
                                  height: 48,
                                  decoration: BoxDecoration(color: brandColor, borderRadius: BorderRadius.circular(R.radiusMd)),
                                  alignment: Alignment.center,
                                  child: const Text('Use Now', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: PressBtn(
                                onTap: () => Navigator.of(context).pop(),
                                child: Container(
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(R.radiusMd),
                                  ),
                                  alignment: Alignment.center,
                                  child: const Text('Save for Later', style: TextStyle(color: Color(0xFF7B2FBE), fontWeight: FontWeight.w700, fontSize: 14)),
                                ),
                              ),
                            ),
                          ]),
                        ]),
                      ),
                    ]),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _SixHourCountdown — ticking cooldown timer displayed on SpinScreen
// ─────────────────────────────────────────────────────────────────────────────
class _SixHourCountdown extends StatefulWidget {
  const _SixHourCountdown();
  @override
  State<_SixHourCountdown> createState() => _SixHourCountdownState();
}

class _SixHourCountdownState extends State<_SixHourCountdown> {
  late final Timer _timer = Timer.periodic(
    const Duration(seconds: 1),
    (_) { if (mounted) setState(() {}); },
  );

  @override
  void initState() {
    super.initState();
    _timer; // force lazy init
  }

  @override
  void dispose() { _timer.cancel(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const Text('Next spin in',
        style: TextStyle(color: Colors.white60, fontSize: 12, fontWeight: FontWeight.w400)),
      const SizedBox(height: 6),
      Text(appState.formattedTimeUntilSpin,
        style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: 3)),
      const SizedBox(height: 4),
      const Text('6-hour cooldown',
        style: TextStyle(color: Colors.white38, fontSize: 11)),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// SpinScreen
// ─────────────────────────────────────────────────────────────────────────────
class SpinScreen extends StatefulWidget {
  const SpinScreen({super.key, this.isPaidSpin = false, this.segments});
  final bool isPaidSpin;
  final List<WheelSegment>? segments;
  @override
  State<SpinScreen> createState() => _SpinScreenState();
}

class _SpinScreenState extends State<SpinScreen> with TickerProviderStateMixin {
  late final AnimationController _idleCtrl = AnimationController(
    vsync: this, duration: const Duration(seconds: 12),
  )..repeat();
  late final AnimationController _spinCtrl = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 3800),
  );
  late final AnimationController _ringCtrl = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 1400),
  )..repeat();

  Animation<double>? spinA;
  bool _spinning = false;
  double _baseAngle = 0.0;

  @override
  void initState() {
    super.initState();
    if (widget.isPaidSpin) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _spin(isPaid: true));
    }
  }

  @override
  void dispose() {
    _idleCtrl.dispose();
    _spinCtrl.dispose();
    _ringCtrl.dispose();
    super.dispose();
  }

  Future<void> _spin({bool isPaid = false}) async {
    if (_spinning) return;
    if (!isPaid && !appState.canSpin) return;
    final rng = Random();
    final segs = widget.segments ?? kFreeSegments;
    final hasJackpot = segs.any((s) => s.label == 'JACKPOT');
    final idx = (hasJackpot && rng.nextInt(20) == 0)
        ? segs.indexWhere((s) => s.label == 'JACKPOT')
        : rng.nextInt(segs.length);
    final seg = segs[idx];

    Reward? reward;
    if (seg.label != 'JACKPOT') {
      final brand = seg.brandId != null
          ? kBrands.firstWhere((b) => b.id == seg.brandId, orElse: () => kBrands[rng.nextInt(kBrands.length)])
          : kBrands.firstWhere(
              (b) => b.id == seg.label.toLowerCase().replaceAll(' ', '').replaceAll("'", ''),
              orElse: () => kBrands[rng.nextInt(kBrands.length)]);
      final pct = seg.rewardKey == 'twenty_pct' ? 20 : seg.rewardKey == 'ten_pct' ? 10 : 15;
      reward = Reward(
        id: 'paid_${DateTime.now().millisecondsSinceEpoch}',
        brandId: brand.id,
        brandName: brand.name,
        title: seg.sublabel.isNotEmpty ? seg.sublabel : '15% OFF at ${brand.name}',
        description: 'Custom wheel reward. Show code at checkout.',
        discountPercent: pct,
        expiresAt: DateTime.now().add(const Duration(days: 7)),
      );
    }

    final startAngle = _baseAngle + _idleCtrl.value * 2 * pi;
    final sweep = (2 * pi) / segs.length;
    final raw = -(idx * sweep + sweep / 2);
    final normalised = ((raw % (2 * pi)) + 2 * pi) % (2 * pi);
    final endAngle = startAngle + 6 * 2 * pi + normalised - (startAngle % (2 * pi));

    _idleCtrl.stop();
    _ringCtrl.stop();
    _ringCtrl.reset();
    setState(() => _spinning = true);

    _spinCtrl.reset();
    spinA = Tween<double>(begin: startAngle, end: endAngle)
        .animate(CurvedAnimation(parent: _spinCtrl, curve: Curves.decelerate));

    try {
      await _spinCtrl.forward();
    } catch (_) {
      return;
    }
    if (!mounted) return;

    _baseAngle = endAngle % (2 * pi);
    if (isPaid) {
      if (reward != null) appState.addReward(reward);
      appState.addCoins(50);
    } else {
      appState.recordSpin(seg.coins, reward: reward);
    }
    setState(() => _spinning = false);
    _idleCtrl.repeat();
    _ringCtrl.repeat();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => SpinResultDialog(segment: seg, reward: reward),
    ).then((_) { if (mounted && seg.label == 'JACKPOT') _handleLifeCoupon(); });
  }

  void _handleLifeCoupon() {
    final expired = appState.expiredRewards;
    if (expired.isEmpty) {
      appState.addLifeCoupon();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('No expired coupons — Life Coupon saved for later'),
        backgroundColor: Color(0xFF221A3A)));
      return;
    }
    final count = (Random().nextInt(3) == 0) ? expired.length.clamp(2, 3) : 1;
    _showLifeCouponPicker(expired, count);
  }

  void _showLifeCouponPicker(List<Reward> expired, int count) {
    final picks = <String>{};
    showModalBottomSheet(
      context: context, backgroundColor: R.cardBg, isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => StatefulBuilder(builder: (ctx, set) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: R.subtle, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 12),
          Text('⭐ Revive ${count == 1 ? "1 Coupon" : "$count Coupons"}', style: R.title, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          ...expired.take(8).map((r) => CheckboxListTile(
            dense: true, value: picks.contains(r.id), activeColor: const Color(0xFFFFD700),
            title: Text('${r.brandName} — ${r.title}', style: R.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
            onChanged: picks.length < count || picks.contains(r.id) ? (_) => set(() {
              picks.contains(r.id) ? picks.remove(r.id) : picks.add(r.id);
            }) : null,
          )),
          const SizedBox(height: 10),
          PressBtn(
            onTap: picks.isEmpty ? null : () {
              Navigator.pop(ctx);
              for (final id in picks) { appState.reviveRewardFor48h(id); }
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text('${picks.length} Coupon${picks.length > 1 ? "s" : ""} Revived! Valid for 48 hours'),
                backgroundColor: const Color(0xFF221A3A)));
            },
            child: Container(
              width: double.infinity, height: 48,
              decoration: BoxDecoration(
                color: picks.isEmpty ? Colors.grey : const Color(0xFFFFD700),
                borderRadius: BorderRadius.circular(R.radiusMd)),
              alignment: Alignment.center,
              child: Text('Revive (${picks.length}/$count)',
                style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w800, fontSize: 15)),
            ),
          ),
        ]),
      )),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: appState,
    builder: (context, _) {
      final canSpin = appState.canSpin && !_spinning;
      final wheelSz = (MediaQuery.sizeOf(context).width * 0.85).clamp(240.0, 360.0);
      return Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFCC2060), Color(0xFF5A1FAA)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Daily Spin', style: R.title),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 1),
                        ),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          const Icon(Icons.toll_rounded, color: Colors.white, size: 16),
                          const SizedBox(width: 4),
                          Text('${appState.coins}',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
                        ]),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Spin to win coins & rewards!',
                          style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w400)),
                        const SizedBox(height: 40),
                        SizedBox(
                          width: wheelSz + 20,
                          height: wheelSz + 20,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              AnimatedBuilder(
                                animation: _ringCtrl,
                                builder: (_, _) => Opacity(
                                  opacity: _spinning ? 0.0 : (1 - _ringCtrl.value).clamp(0.0, 1.0),
                                  child: Transform.scale(
                                    scale: 1.0 + _ringCtrl.value * 0.14,
                                    child: Container(
                                      width: wheelSz + 10, height: wheelSz + 10,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(color: Colors.white.withValues(alpha: 0.55), width: 3),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              AnimatedBuilder(
                                animation: _spinning ? _spinCtrl : _idleCtrl,
                                builder: (_, _) => Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(color: const Color(0xFFFFD700).withValues(alpha: 0.38), blurRadius: 48, spreadRadius: 10),
                                      BoxShadow(color: const Color(0xFFFFA000).withValues(alpha: 0.18), blurRadius: 90, spreadRadius: 24),
                                    ],
                                  ),
                                  child: CustomPaint(
                                    size: Size.square(wheelSz),
                                    painter: WheelPainter(
                                      segments: widget.segments ?? kFreeSegments,
                                      rotationAngle: _spinning
                                          ? (spinA?.value ?? 0.0)
                                          : _baseAngle + _idleCtrl.value * 2 * pi,
                                      showPointer: true,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 36),
                        if (_spinning)
                          const Text('Spinning…',
                            style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500))
                        else if (!appState.canSpin)
                          const _SixHourCountdown()
                        else
                          const Text('Good luck!',
                            style: TextStyle(color: Colors.white54, fontSize: 13)),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(32, 0, 32, 48),
                  child: PressBtn(
                    onTap: canSpin ? _spin : null,
                    child: Container(
                      width: double.infinity, height: 60,
                      decoration: BoxDecoration(
                        gradient: canSpin ? const LinearGradient(
                          colors: [Color(0xFFFFD700), Color(0xFFFFA000)],
                          begin: Alignment.topLeft, end: Alignment.bottomRight,
                        ) : null,
                        color: canSpin ? null : Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(R.radiusMd),
                        boxShadow: canSpin ? [BoxShadow(
                          color: const Color(0xFFFFD700).withValues(alpha: 0.45),
                          blurRadius: 18, offset: const Offset(0, 5),
                        )] : null,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        _spinning ? 'Spinning…' : canSpin ? 'SPIN NOW' : 'Come back later',
                        style: TextStyle(
                          color: canSpin ? Colors.black87 : Colors.white54,
                          fontWeight: FontWeight.w900, fontSize: 18, letterSpacing: 0.5),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
