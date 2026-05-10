import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme.dart';
import '../models/brand.dart';
import '../data/brands_data.dart';
import '../state/app_state_instance.dart';
import '../widgets/press_btn.dart';

class OffersScreen extends StatefulWidget {
  const OffersScreen({super.key});
  @override
  State<OffersScreen> createState() => _OffersScreenState();
}

class _OffersScreenState extends State<OffersScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab = TabController(length: 3, vsync: this);

  @override
  void dispose() { _tab.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: appState,
    builder: (context, _) => Scaffold(
      backgroundColor: R.surface,
      appBar: AppBar(
        backgroundColor: R.surface, elevation: 0,
        title: const Text('My Offers', style: R.title),
        bottom: TabBar(
          controller: _tab, indicatorColor: const Color(0xFFFFD700), indicatorWeight: 2.5,
          labelColor: R.onSurface, unselectedLabelColor: R.subtle,
          labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          tabs: const [Tab(text: 'Active'), Tab(text: 'Expired'), Tab(text: 'Used')],
        ),
      ),
      body: TabBarView(controller: _tab, children: [_tab0(), _tab1(), _tab2()]),
    ),
  );

  Widget _empty(String emoji, String msg) => Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
    Text(emoji, style: const TextStyle(fontSize: 48)),
    const SizedBox(height: 12),
    Text(msg, style: R.caption, textAlign: TextAlign.center),
  ]));

  Widget _tab0() {
    final list = appState.activeRewards;
    if (list.isEmpty) return _empty('🎁', 'No active offers yet.\nSpin the wheel to win!');
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemCount: list.length, itemBuilder: (_, i) => _activeCard(list[i]),
    );
  }

  Color _brandColor(String id) => kBLS[id]?.bg ?? kBrandColors[id] ?? R.magenta;

  bool _isOfflineBrand(String id) {
    try { return kBrands.firstWhere((b) => b.id == id).isNearby; } catch (_) { return false; }
  }

  void _showReplayDialog(Reward r) => showDialog(
    context: context,
    builder: (_) => AlertDialog(
      backgroundColor: R.cardBg,
      title: const Text('Replay Coupon?', style: R.title),
      content: Text('Pay ₹20 to reuse ${r.brandName} coupon for 48 hours?', style: R.body),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: R.subtle))),
        TextButton(onPressed: () {
          Navigator.pop(context);
          if (!appState.spendCoins(20)) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Not enough coins.'), backgroundColor: Color(0xFF221A3A)));
            return;
          }
          appState.reviveRewardFor48h(r.id);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Coupon Revived! Valid for 48 hours'), backgroundColor: Color(0xFF221A3A)));
        }, child: const Text('Pay ₹20', style: TextStyle(color: Color(0xFFFFD700), fontWeight: FontWeight.w700))),
      ],
    ),
  );

  void _showRedeemSheet(Reward r, Color strip) {
    final bls = kBLS[r.brandId];
    final code = 'RWD${r.id.substring(r.id.length - 6)}';
    final isOffline = kOfflineBrands.contains(r.brandId.toLowerCase());
    final isNc1 = r.brandId == 'nc1';
    showModalBottomSheet(
      context: context,
      backgroundColor: R.cardBg,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 36),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: R.subtle, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: double.infinity, height: 72,
              child: Stack(fit: StackFit.expand, children: [
                if (isNc1)
                  Image.network('https://i.postimg.cc/4mMVfBS8/Whats-App-Image-2024-07-19-at-15-55-30-(1).jpg',
                      fit: BoxFit.cover, width: double.infinity, height: 72,
                      headers: const {'User-Agent': 'Mozilla/5.0', 'Referer': 'https://postimg.cc'},
                      errorBuilder: (ctx, e, s) => Container(color: const Color(0xFFFFFDE7)))
                else
                  Container(color: strip),
                Center(child: bls != null
                    ? Text(bls.label, style: bls.style, textAlign: TextAlign.center)
                    : Text(r.brandName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18))),
              ]),
            ),
          ),
          const SizedBox(height: 14),
          const Text('Show this code at checkout', style: TextStyle(color: R.subtle, fontSize: 12, letterSpacing: 0.5)),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: strip.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: strip.withValues(alpha: 0.30))),
            child: Column(children: [
              Text(code, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, fontFamily: 'monospace', letterSpacing: 4, color: strip)),
              const SizedBox(height: 4),
              Text(r.title, style: R.caption),
            ]),
          ),
          const SizedBox(height: 12),
          PressBtn(
            onTap: () {
              Clipboard.setData(ClipboardData(text: code));
              HapticFeedback.lightImpact();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('$code copied!'), backgroundColor: const Color(0xFF221A3A)));
            },
            child: Container(
              width: double.infinity, height: 44,
              decoration: BoxDecoration(color: strip, borderRadius: BorderRadius.circular(10)),
              alignment: Alignment.center,
              child: const Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.copy_rounded, color: Colors.white, size: 16),
                SizedBox(width: 8),
                Text('Copy Code', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
              ]),
            ),
          ),
          const SizedBox(height: 8),
          if (isOffline)
            PressBtn(
              onTap: () => launchMaps(r.brandId, r.brandName),
              child: Container(
                width: double.infinity, height: 44,
                decoration: BoxDecoration(color: strip, borderRadius: BorderRadius.circular(10)),
                alignment: Alignment.center,
                child: const Text('🗺 Navigate to Store', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
              ),
            )
          else
            Row(children: [
              Expanded(child: PressBtn(
                onTap: () => launchWebsite(r.brandId, r.brandName),
                child: Container(
                  height: 44,
                  decoration: BoxDecoration(color: strip, borderRadius: BorderRadius.circular(10)),
                  alignment: Alignment.center,
                  child: const Text('🌐 Visit Website', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
                ),
              )),
              const SizedBox(width: 10),
              Expanded(child: PressBtn(
                onTap: () => launchMaps(r.brandId, r.brandName),
                child: Container(
                  height: 44,
                  decoration: BoxDecoration(border: Border.all(color: strip, width: 1.5), borderRadius: BorderRadius.circular(10)),
                  alignment: Alignment.center,
                  child: Text('🗺 Navigate', style: TextStyle(color: strip, fontWeight: FontWeight.w700, fontSize: 13)),
                ),
              )),
            ]),
        ]),
      ),
    );
  }

  Widget _activeCard(Reward r) {
    final bls = kBLS[r.brandId];
    final strip = bls?.bg ?? _brandColor(r.brandId);
    final hoursLeft = r.expiresAt.difference(DateTime.now()).inHours;
    final daysLeft = r.expiresAt.difference(DateTime.now()).inDays;
    final expiryText = hoursLeft < 24 ? 'Expires today!' : '${daysLeft}d ${hoursLeft % 24}h left';
    final expiryColor = hoursLeft < 24 ? const Color(0xFFE53935) : (daysLeft < 3 ? const Color(0xFFFF9800) : const Color(0xFF4CAF50));
    final code = 'RWD${r.id.substring(r.id.length - 6)}';
    final redeemEnd = Color.lerp(strip, Colors.black, 0.18)!;
    final isNc1 = r.brandId == 'nc1';

    return PressBtn(
      onTap: () {
        Clipboard.setData(ClipboardData(text: code));
        HapticFeedback.lightImpact();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$code copied!'), backgroundColor: const Color(0xFF221A3A)));
      },
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(blurRadius: 8, offset: const Offset(0, 4), color: strip.withValues(alpha: 0.20))],
        ),
        child: CustomPaint(
          foregroundPainter: _DashedRectPainter(color: strip.withValues(alpha: 0.55)),
          child: Container(
            decoration: BoxDecoration(color: const Color(0xFFFFFDF5), borderRadius: BorderRadius.circular(12)),
            clipBehavior: Clip.hardEdge,
            child: IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Container(width: 6, color: strip),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                SizedBox(
                  height: 100,
                  child: Stack(fit: StackFit.expand, children: [
                    if (isNc1)
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                        child: Image.network(
                          'https://i.postimg.cc/4mMVfBS8/Whats-App-Image-2024-07-19-at-15-55-30-(1).jpg',
                          fit: BoxFit.cover, width: double.infinity, height: 100,
                          headers: const {'User-Agent': 'Mozilla/5.0', 'Referer': 'https://postimg.cc'},
                          errorBuilder: (context, e, s) => Container(color: const Color(0xFFFFFDE7)),
                        ),
                      )
                    else
                      Container(color: strip),
                    Center(child: bls != null
                        ? Text(bls.label, style: bls.style, textAlign: TextAlign.center)
                        : Text(r.brandName, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700), textAlign: TextAlign.center)),
                  ]),
                ),
                SizedBox(
                  height: 26,
                  child: Stack(clipBehavior: Clip.none, children: [
                    Positioned.fill(child: Container(color: const Color(0xFFFFFDF5))),
                    Center(child: Row(children: [
                      const SizedBox(width: 14),
                      Icon(Icons.content_cut, size: 14, color: strip.withValues(alpha: 0.55)),
                      Expanded(child: LayoutBuilder(builder: (_, bc) => Row(
                        children: List.generate((bc.maxWidth / 8).floor(), (i) =>
                          Container(width: 5, height: 1.5, color: strip.withValues(alpha: i.isEven ? 0.30 : 0.0), margin: const EdgeInsets.symmetric(horizontal: 1.0))),
                      ))),
                      const SizedBox(width: 6),
                    ])),
                  ]),
                ),
                Container(
                  color: const Color(0xFFFFFDF5),
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Text(r.title,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF1A1628)),
                        maxLines: 1, overflow: TextOverflow.ellipsis)),
                      const SizedBox(width: 8),
                      hoursLeft < 24
                          ? _PulsingText(text: expiryText, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: expiryColor))
                          : Text(expiryText, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: expiryColor)),
                    ]),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(10, 7, 10, 5),
                      decoration: BoxDecoration(color: strip.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(6)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(code, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, fontFamily: 'monospace', letterSpacing: 3.0, color: strip)),
                        Text('TAP TO COPY', style: TextStyle(fontSize: 8, letterSpacing: 1.5, color: strip.withValues(alpha: 0.6), fontWeight: FontWeight.w600)),
                      ]),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 22, width: double.infinity,
                      child: CustomPaint(painter: _BarcodePainter(r.id.hashCode.abs(), color: strip.withValues(alpha: 0.15))),
                    ),
                    const SizedBox(height: 10),
                    PressBtn(
                      onTap: () { HapticFeedback.mediumImpact(); _showRedeemSheet(r, strip); },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: [strip, redeemEnd], begin: Alignment.centerLeft, end: Alignment.centerRight),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        alignment: Alignment.center,
                        child: const Text('Redeem Now', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
                      ),
                    ),
                  ]),
                ),
              ])),
            ])),
          ),
        ),
      ),
    );
  }

  Widget _tab1() {
    final list = appState.expiredRewards;
    if (list.isEmpty) return _empty('⌛', 'No expired offers.\nKeep spinning!');
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemCount: list.length, itemBuilder: (_, i) => _expiredCard(list[i]),
    );
  }

  Widget _expiredCard(Reward r) {
    final bls = kBLS[r.brandId];
    final strip = bls?.bg ?? _brandColor(r.brandId);
    return Opacity(
      opacity: 0.72,
      child: Stack(children: [
        Container(
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
          clipBehavior: Clip.hardEdge,
          child: IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Container(width: 5, color: strip.withValues(alpha: 0.45)),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Container(
                height: 56, color: strip.withValues(alpha: 0.38), alignment: Alignment.center,
                child: bls != null
                    ? Text(bls.label, style: bls.style.copyWith(color: Colors.white60), textAlign: TextAlign.center)
                    : Text(r.brandName, style: const TextStyle(color: Colors.white60, fontSize: 16, fontWeight: FontWeight.w700)),
              ),
              Container(
                color: R.cardBg,
                padding: const EdgeInsets.all(12),
                child: Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(r.title, style: R.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text(r.brandName, style: R.caption.copyWith(fontSize: 11)),
                    const SizedBox(height: 3),
                    const Text('Expired', style: TextStyle(fontSize: 11, color: Color(0xFF888888), fontWeight: FontWeight.w600)),
                  ])),
                  PressBtn(
                    onTap: () => showDialog(context: context, builder: (_) => AlertDialog(
                      backgroundColor: R.cardBg,
                      title: const Text('Revive Offer?', style: R.title),
                      content: const Text('Spend 99 coins to restore this offer for 7 more days.', style: R.body),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: R.subtle))),
                        TextButton(onPressed: () {
                          Navigator.pop(context);
                          if (!appState.spendCoins(99)) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Not enough coins.'), backgroundColor: Color(0xFF221A3A)));
                            return;
                          }
                          appState.reviveReward(r.id);
                        }, child: const Text('Revive · 99 🪙', style: TextStyle(color: R.magenta, fontWeight: FontWeight.w700))),
                      ],
                    )),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(border: Border.all(color: R.magenta), borderRadius: BorderRadius.circular(R.radiusSm)),
                      child: const Text('Revive\n99 🪙', style: TextStyle(color: R.magenta, fontSize: 11, fontWeight: FontWeight.w700), textAlign: TextAlign.center),
                    ),
                  ),
                ]),
              ),
            ])),
          ])),
        ),
        Positioned.fill(child: IgnorePointer(child: CustomPaint(
          painter: _DiagonalStampPainter(text: 'EXPIRED', color: const Color(0xFF888888))))),
      ]),
    );
  }

  Widget _tab2() {
    final list = appState.redeemedRewards;
    if (list.isEmpty) return _empty('✅', 'No used offers yet.\nRedeem an active offer!');
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemCount: list.length, itemBuilder: (_, i) => _usedCard(list[i]),
    );
  }

  Widget _usedCard(Reward r) {
    final bls = kBLS[r.brandId];
    final strip = bls?.bg ?? _brandColor(r.brandId);
    return Stack(children: [
      Container(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
        clipBehavior: Clip.hardEdge,
        child: IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(width: 5, color: strip.withValues(alpha: 0.55)),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Container(
              height: 56, color: strip.withValues(alpha: 0.55), alignment: Alignment.center,
              child: bls != null
                  ? Text(bls.label, style: bls.style.copyWith(color: Colors.white70), textAlign: TextAlign.center)
                  : Text(r.brandName, style: const TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.w700)),
            ),
            Container(
              color: R.cardBg,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(children: [
                const Icon(Icons.check_circle_rounded, color: Color(0xFF4CAF50), size: 22),
                const SizedBox(width: 10),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(r.title, style: R.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(r.brandName, style: R.caption.copyWith(fontSize: 11)),
                ])),
                const Text('Used', style: TextStyle(color: Color(0xFF4CAF50), fontSize: 12, fontWeight: FontWeight.w700)),
              ]),
            ),
            if (_isOfflineBrand(r.brandId))
              PressBtn(
                onTap: () => _showReplayDialog(r),
                child: Container(
                  margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                  height: 34,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFFFFD700), Color(0xFFFFA000)]),
                    borderRadius: BorderRadius.circular(8)),
                  alignment: Alignment.center,
                  child: const Text('Replay  ₹20', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w800, fontSize: 13)),
                ),
              ),
          ])),
        ])),
      ),
      Positioned.fill(child: IgnorePointer(child: Center(child: Transform.rotate(
        angle: -0.4,
        child: Text('REDEEMED', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: 2,
            color: const Color(0xFF00C853).withValues(alpha: 0.50))),
      )))),
    ]);
  }
}

class _PulsingText extends StatefulWidget {
  const _PulsingText({required this.text, required this.style});
  final String text;
  final TextStyle style;
  @override State<_PulsingText> createState() => _PulsingTextState();
}
class _PulsingTextState extends State<_PulsingText> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 800))..repeat(reverse: true);
  @override void dispose() { _c.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => FadeTransition(opacity: Tween(begin: 0.45, end: 1.0).animate(_c), child: Text(widget.text, style: widget.style));
}

class _DashedRectPainter extends CustomPainter {
  const _DashedRectPainter({this.color = const Color(0xFFCCBB99)});
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color..strokeWidth = 1.3..style = PaintingStyle.stroke;
    final path = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, size.width, size.height), const Radius.circular(12)));
    for (final m in path.computeMetrics()) {
      double d = 0;
      while (d < m.length) { canvas.drawPath(m.extractPath(d, d + 5), p); d += 9; }
    }
  }
  @override bool shouldRepaint(_DashedRectPainter old) => old.color != color;
}

class _BarcodePainter extends CustomPainter {
  final int seed;
  final Color color;
  const _BarcodePainter(this.seed, {this.color = const Color(0xFF444444)});
  @override
  void paint(Canvas canvas, Size size) {
    final rng = Random(seed);
    final p = Paint()..color = color;
    double x = 0;
    while (x < size.width) {
      final w = rng.nextDouble() * 2.5 + 0.8;
      canvas.drawRect(Rect.fromLTWH(x, 0, w, size.height), p);
      x += w + rng.nextDouble() * 2.5 + 0.8;
    }
  }
  @override bool shouldRepaint(_BarcodePainter old) => old.seed != seed || old.color != color;
}

class _DiagonalStampPainter extends CustomPainter {
  const _DiagonalStampPainter({required this.text, required this.color});
  final String text;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(-pi / 7);
    final rect = Rect.fromCenter(center: Offset.zero, width: size.width * 0.65, height: 34);
    canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(4)),
      Paint()..color = color.withValues(alpha: 0.12));
    canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(4)),
      Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = 2.2);
    final tp = TextPainter(
      text: TextSpan(text: text, style: TextStyle(color: color, fontSize: 15, fontWeight: FontWeight.w900, letterSpacing: 3)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
    canvas.restore();
  }
  @override bool shouldRepaint(_) => false;
}
