import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme.dart';
import '../models/brand.dart';
import '../data/brands_data.dart';
import '../state/app_state_instance.dart';
import '../widgets/press_btn.dart';
import '../widgets/brand_logo.dart';
import '../widgets/wheel_painter.dart';
import 'spin_screen.dart';

// ─────────────────────────────────────────────────────────────────────────────
// PremiumWheelScreen
// ─────────────────────────────────────────────────────────────────────────────
class PremiumWheelScreen extends StatefulWidget {
  const PremiumWheelScreen({super.key});
  @override
  State<PremiumWheelScreen> createState() => _PremiumWheelScreenState();
}

class _PremiumWheelScreenState extends State<PremiumWheelScreen> {
  static const _features = [
    (Icons.tune_rounded,        'Custom prize slots — pick your brands'),
    (Icons.bolt_rounded,        '3× coin boost on every spin'),
    (Icons.lock_open_rounded,   'No 6-hour cooldown'),
    (Icons.workspace_premium_rounded, 'Exclusive premium-only rewards'),
  ];

  List<WheelSegment> get _segments {
    final slots = appState.premiumSlots;
    if (slots.isEmpty) return kFreeSegments;
    return slots.map((b) => WheelSegment(
      label: b.name, coins: (b.rating * 20).round(),
      color: _catColor(b.category), rewardKey: b.id,
    )).toList();
  }

  static Color _catColor(String cat) => const {
    'Fashion': Color(0xFFE8344E), 'Footwear': Color(0xFF9B2070),
    'Electronics': Color(0xFF5A1FAA), 'Food': Color(0xFFCC5500),
    'Beauty': Color(0xFF7B2FBE), 'Grocery': Color(0xFF2E7D32),
    'Entertainment': Color(0xFF0277BD),
  }[cat] ?? R.magenta;

  Future<void> _watchAd() async {
    HapticFeedback.lightImpact();
    await showDialog(context: context, barrierDismissible: false, builder: (_) => const AdCountdownDialog());
    appState.awardAdCoins();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('+50 coins awarded! 🎉'), backgroundColor: Color(0xFF221A3A)));
    }
  }

  void _unlockCoins() {
    HapticFeedback.mediumImpact();
    if (!appState.spendCoins(300)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Need 300 coins to unlock.'), backgroundColor: Color(0xFF221A3A)));
      return;
    }
    appState.unlockPremium();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('1 premium spin unlocked! 🎰'), backgroundColor: Color(0xFF221A3A)));
  }

  void _spinNow() {
    HapticFeedback.mediumImpact();
    if (appState.premiumSpins > 0) { _spin(); return; }
    if (!appState.spendCoins(300)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Need 300 coins to spin.'), backgroundColor: Color(0xFF221A3A)));
      return;
    }
    appState.unlockPremium();
    _spin();
  }

  void _unlockIAP() {
    showDialog(context: context, builder: (_) => AlertDialog(
      backgroundColor: R.cardBg,
      title: const Text('Pay ₹49', style: R.title),
      content: const Text('Simulated in-app purchase. Tap Confirm to unlock 1 premium spin.', style: R.body),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: R.subtle))),
        TextButton(onPressed: () {
          Navigator.pop(context);
          appState.unlockPremium();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('₹49 paid — 1 spin unlocked! 🎰'), backgroundColor: Color(0xFF221A3A)));
        }, child: const Text('Confirm ₹49', style: TextStyle(color: R.magenta, fontWeight: FontWeight.w700))),
      ],
    ));
  }

  void _spin() {
    final rng = Random();
    final segs = _segments;
    final seg = segs[rng.nextInt(segs.length)];
    appState.usePremiumSpin();
    if (seg.coins > 0) appState.addCoins(seg.coins);
    final brandId = seg.rewardKey != null &&
            seg.rewardKey != 'ten_pct' &&
            seg.rewardKey != 'twenty_pct'
        ? seg.rewardKey!
        : seg.label.toLowerCase().replaceAll(' ', '').replaceAll("'", '');
    final brand = kBrands.firstWhere((b) => b.id == brandId,
        orElse: () => kBrands[rng.nextInt(kBrands.length)]);
    appState.addReward(Reward(
      id: 'premium_${DateTime.now().millisecondsSinceEpoch}',
      brandId: brand.id,
      brandName: brand.name,
      title: seg.sublabel.isNotEmpty ? seg.sublabel : brand.name,
      description: 'Premium spin reward. Show code at checkout.',
      discountPercent: 0,
      expiresAt: DateTime.now().add(const Duration(days: 30)),
    ));
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.transparent,
      builder: (_) => SpinResultDialog(segment: seg),
    );
  }

  void _openSlotPicker() {
    final picked = List<Brand>.from(appState.premiumSlots);
    showModalBottomSheet(
      context: context, backgroundColor: R.cardBg, isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => StatefulBuilder(builder: (ctx, set) {
        final cats = picked.map((b) => b.category).toSet().length;
        final valid = picked.length >= 5 && picked.length <= 10 && cats >= 2;
        return DraggableScrollableSheet(
          initialChildSize: 0.75, maxChildSize: 0.92, minChildSize: 0.5, expand: false,
          builder: (_, sc) => Column(children: [
            Padding(padding: const EdgeInsets.fromLTRB(16, 16, 16, 4), child: Row(children: [
              Expanded(child: Text('Customise Slots (${picked.length}/10)', style: R.title)),
              if (valid) PressBtn(
                onTap: () {
                  appState.setPremiumSlots(picked);
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Slots saved!'), backgroundColor: Color(0xFF221A3A)));
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(gradient: R.brandGradient, borderRadius: BorderRadius.circular(20)),
                  child: const Text('Save', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)))),
            ])),
            Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 8), child: Text(
              'Min 5, max 10 slots · min 2 categories · $cats categor${cats == 1 ? "y" : "ies"} selected',
              style: R.caption.copyWith(color: valid ? R.magenta : R.subtle))),
            Expanded(child: ListView.builder(controller: sc, itemCount: kBrands.length, itemBuilder: (_, i) {
              final b = kBrands[i]; final on = picked.any((x) => x.id == b.id);
              return ListTile(
                leading: BrandLogo(brandId: b.id, size: 36),
                title: Text(b.name, style: R.body.copyWith(color: on ? R.onSurface : R.subtle)),
                subtitle: Text(b.category, style: R.caption),
                trailing: on
                  ? const Icon(Icons.check_circle_rounded, color: R.magenta)
                  : const Icon(Icons.add_circle_outline_rounded, color: R.subtle),
                onTap: () => set(() {
                  if (on) { picked.removeWhere((x) => x.id == b.id); }
                  else if (picked.length < 10) { picked.add(b); }
                }),
              );
            })),
          ]),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: R.surface,
    appBar: AppBar(
      backgroundColor: R.surface, elevation: 0,
      title: const Text('Premium Wheel', style: R.title),
      leading: PressBtn(
        onTap: () => Navigator.pop(context),
        child: const Icon(Icons.arrow_back_ios_new_rounded, color: R.onSurface, size: 20)),
    ),
    body: ListenableBuilder(
      listenable: appState,
      builder: (context, _) => appState.premiumEverUnlocked ? _activeBody() : _buyBody(),
    ),
  );

  Widget _activeBody() {
    final slots = appState.premiumSlots;
    final cats = slots.map((b) => b.category).toSet().length;
    final validSlots = slots.length >= 5 && cats >= 2;
    final hasSpins = appState.premiumSpins > 0;
    final canSpinCoins = !hasSpins && appState.coins >= 300;
    final canSpin = validSlots && (hasSpins || canSpinCoins);

    final String hint;
    if (!hasSpins && appState.coins < 300) {
      final need = 300 - appState.coins;
      hint = 'Need $need more coins or unlock below';
    } else if (!hasSpins && canSpinCoins) {
      hint = 'Tap Spin Now — 300 coins will be deducted';
    } else if (slots.length < 5) {
      hint = 'Add ${5 - slots.length} more slot${5 - slots.length == 1 ? "" : "s"} to spin';
    } else if (cats < 2) {
      hint = 'Add brands from at least 2 categories';
    } else {
      hint = '${appState.premiumSpins} spin${appState.premiumSpins > 1 ? "s" : ""} ready — tap Spin!';
    }

    final String badgeLabel;
    final bool badgeActive;
    if (hasSpins) {
      badgeLabel = '${appState.premiumSpins} PREMIUM SPIN${appState.premiumSpins > 1 ? "S" : ""} READY';
      badgeActive = true;
    } else if (canSpinCoins) {
      badgeLabel = 'SPIN NOW — COSTS 300 COINS';
      badgeActive = true;
    } else {
      badgeLabel = '${appState.coins}/300 COINS — UNLOCK BELOW';
      badgeActive = false;
    }

    final String spinLabel = canSpinCoins && !hasSpins ? 'SPIN NOW · 300 🪙' : 'SPIN';

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      child: Column(children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            gradient: badgeActive ? R.brandGradient : null,
            color: badgeActive ? null : R.cardBg,
            borderRadius: BorderRadius.circular(20),
            border: badgeActive ? null : Border.all(color: const Color(0xFF2E2450)),
          ),
          child: Text(badgeLabel,
            style: TextStyle(color: badgeActive ? Colors.white : R.subtle, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.2))),
        const SizedBox(height: 16),
        IdleWheel(size: 220),
        const SizedBox(height: 8),
        Text(hint, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: canSpin ? R.magenta : R.subtle), textAlign: TextAlign.center),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: PressBtn(onTap: _openSlotPicker, child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(color: R.cardBg, borderRadius: BorderRadius.circular(R.radiusMd), border: Border.all(color: const Color(0xFF2E2450))),
            alignment: Alignment.center,
            child: const Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.tune_rounded, color: R.subtle, size: 16), SizedBox(width: 6),
              Text('Customise Slots', style: TextStyle(color: R.onSurface, fontWeight: FontWeight.w700, fontSize: 13)),
            ]),
          ))),
          const SizedBox(width: 10),
          Expanded(child: PressBtn(onTap: canSpin ? _spinNow : null, child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              gradient: canSpin ? R.brandGradient : null,
              color: canSpin ? null : R.cardBg,
              borderRadius: BorderRadius.circular(R.radiusMd),
              border: canSpin ? null : Border.all(color: const Color(0xFF2E2450)),
            ),
            alignment: Alignment.center,
            child: Text(spinLabel, style: TextStyle(color: canSpin ? Colors.white : R.subtle, fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 1)),
          ))),
        ]),
        if (appState.premiumSlots.isNotEmpty) ...[
          const SizedBox(height: 16),
          Align(alignment: Alignment.centerLeft, child: Text('Your ${appState.premiumSlots.length} custom slots', style: R.caption)),
          const SizedBox(height: 8),
          Wrap(spacing: 6, runSpacing: 6, children: appState.premiumSlots.map((b) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: _catColor(b.category).withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _catColor(b.category).withValues(alpha: 0.4))),
            child: Text(b.name, style: TextStyle(color: _catColor(b.category), fontSize: 12, fontWeight: FontWeight.w600)),
          )).toList()),
        ],
      ]),
    );
  }

  Widget _buyBody() => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        decoration: R.cardDecoration,
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('What you get', style: R.bodyBold), const SizedBox(height: 14),
          for (final f in _features) ...[
            Row(children: [
              Container(width: 32, height: 32, decoration: const BoxDecoration(gradient: R.brandGradient, shape: BoxShape.circle),
                child: Icon(f.$1, color: Colors.white, size: 16)),
              const SizedBox(width: 12), Expanded(child: Text(f.$2, style: R.body)),
            ]),
            if (f != _features.last) const SizedBox(height: 12),
          ],
        ]),
      ),
      const SizedBox(height: 16),
      PressBtn(onTap: _watchAd, child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        decoration: BoxDecoration(color: R.cardBg, borderRadius: BorderRadius.circular(R.radiusMd), border: Border.all(color: const Color(0xFF2E2450))),
        child: const Row(children: [
          Icon(Icons.play_circle_rounded, color: Color(0xFFFFD700), size: 22), SizedBox(width: 10),
          Expanded(child: Text('Watch Ad — Free', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700))),
          Text('+50 coins', style: TextStyle(color: Color(0xFFFFD700), fontWeight: FontWeight.w700)),
        ]),
      )),
      const SizedBox(height: 10),
      PressBtn(onTap: _unlockCoins, child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(color: R.cardBg, borderRadius: BorderRadius.circular(R.radiusMd), border: Border.all(color: const Color(0xFF2E2450))),
        child: Row(children: [
          const Icon(Icons.casino_rounded, color: R.magenta, size: 26), const SizedBox(width: 14),
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Unlock with Coins', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800)),
            Text('1 spin · no cooldown', style: TextStyle(color: R.subtle, fontSize: 12)),
          ])),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(color: R.surface, borderRadius: BorderRadius.circular(R.radiusSm)),
            child: const Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.toll_rounded, color: Colors.white, size: 14),
              SizedBox(width: 4),
              Text('300', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14))])),
        ]),
      )),
      const SizedBox(height: 10),
      PressBtn(onTap: _unlockIAP, child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(gradient: R.brandGradient, borderRadius: BorderRadius.circular(R.radiusMd)),
        child: const Row(children: [
          Icon(Icons.currency_rupee_rounded, color: Colors.white, size: 26), SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Pay ₹49', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800)),
            Text('1 spin · instant unlock', style: TextStyle(color: Colors.white70, fontSize: 12)),
          ])),
          Text('₹49', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18)),
        ]),
      )),
    ]),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// PaidSpinCustomiseScreen — build a custom wheel before paying ₹22
// ─────────────────────────────────────────────────────────────────────────────
class PaidSpinCustomiseScreen extends StatefulWidget {
  const PaidSpinCustomiseScreen({super.key});
  @override
  State<PaidSpinCustomiseScreen> createState() => _PaidSpinCustomiseScreenState();
}

class _PaidSpinCustomiseScreenState extends State<PaidSpinCustomiseScreen> {
  String _cat = 'All';
  final Set<String> _selected = {};

  List<Brand> get _filtered =>
      _cat == 'All' ? kBrands : kBrands.where((b) => b.category == _cat).toList();

  int get _uniqueCats =>
      kBrands.where((b) => _selected.contains(b.id)).map((b) => b.category).toSet().length;

  bool get _valid => _selected.length >= 5 && _uniqueCats >= 2;

  static Color _catColor(String cat) => const {
    'Fashion':       Color(0xFFE8344E),
    'Footwear':      Color(0xFF9B2070),
    'Electronics':   Color(0xFF5A1FAA),
    'Food':          Color(0xFFCC5500),
    'Beauty':        Color(0xFF7B2FBE),
    'Grocery':       Color(0xFF2E7D32),
    'Entertainment': Color(0xFF0277BD),
  }[cat] ?? R.magenta;

  List<WheelSegment> _buildSegments() {
    return kBrands.where((b) => _selected.contains(b.id)).map((b) {
      final base = kBrandColors[b.id] ?? _catColor(b.category);
      return WheelSegment(
        label: b.name.length > 9 ? '${b.name.substring(0, 8)}…' : b.name,
        sublabel: '15% OFF',
        color: base,
        coins: 25,
        brandId: b.id,
      );
    }).toList();
  }

  Future<void> _goSpin() async {
    if (!_valid) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1A2E),
        title: const Text('Pay ₹20 for 1 custom spin?',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        content: Text(
          '${_selected.length} brands on your wheel.\n₹20 + ₹2 convenience fee = ₹22',
          style: const TextStyle(color: Colors.white70, fontSize: 13),
        ),
        actions: [
          OutlinedButton(
            style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.white54)),
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.white)),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFFFA000), Color(0xFFFFD700)]),
              borderRadius: BorderRadius.circular(8),
            ),
            child: TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Pay ₹22',
                  style: TextStyle(color: Colors.black, fontWeight: FontWeight.w800)),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    if (!appState.spendCoins(22)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Not enough coins.'), backgroundColor: Color(0xFF221A3A)));
      return;
    }
    final segs = _buildSegments();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => SpinScreen(isPaidSpin: true, segments: segs),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    final brandsOk = _selected.length >= 5;
    final catsOk = _uniqueCats >= 2;

    return Scaffold(
      backgroundColor: R.surface,
      appBar: AppBar(
        title: const Text('Build Your Wheel'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '${_selected.length} brand${_selected.length == 1 ? '' : 's'} · $_uniqueCats cat${_uniqueCats == 1 ? '' : 's'}',
                style: TextStyle(
                  color: _valid ? const Color(0xFF4CAF50) : R.subtle,
                  fontSize: 13, fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: kCategories.map((c) {
                final active = _cat == c;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(c, style: TextStyle(color: active ? Colors.white : R.subtle, fontSize: 12)),
                    selected: active,
                    selectedColor: R.magenta,
                    backgroundColor: R.cardBg,
                    onSelected: (_) => setState(() => _cat = c),
                  ),
                );
              }).toList(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(children: [
              _hint(brandsOk, 'Min 5 brands (${_selected.length}/5)'),
              const SizedBox(width: 20),
              _hint(catsOk, 'Min 2 categories ($_uniqueCats/2)'),
            ]),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
              itemCount: filtered.length,
              separatorBuilder: (_, _) => const SizedBox(height: 6),
              itemBuilder: (context, i) {
                final b = filtered[i];
                final sel = _selected.contains(b.id);
                final col = _catColor(b.category);
                return GestureDetector(
                  onTap: () => setState(() {
                    if (sel) { _selected.remove(b.id); } else { _selected.add(b.id); }
                  }),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: sel ? col.withValues(alpha: 0.15) : R.cardBg,
                      borderRadius: BorderRadius.circular(R.radiusSm),
                      border: Border.all(color: sel ? col : const Color(0xFF2E2450), width: sel ? 1.5 : 1),
                    ),
                    child: Row(children: [
                      BrandLogo(brandId: b.id, size: 40),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(b.name, style: const TextStyle(color: R.onSurface, fontWeight: FontWeight.w700, fontSize: 14)),
                        Text(b.category, style: const TextStyle(color: R.subtle, fontSize: 12)),
                      ])),
                      const SizedBox(width: 8),
                      if (sel)
                        Container(
                          width: 24, height: 24,
                          decoration: BoxDecoration(color: col, shape: BoxShape.circle),
                          child: const Icon(Icons.check_rounded, color: Colors.white, size: 16))
                      else
                        Container(
                          width: 24, height: 24,
                          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: R.subtle, width: 1.5))),
                    ]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: PressBtn(
            onTap: _valid ? _goSpin : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              height: 56,
              decoration: BoxDecoration(
                gradient: _valid ? const LinearGradient(colors: [Color(0xFFFFA000), Color(0xFFFFD700)]) : null,
                color: _valid ? null : R.cardBg,
                borderRadius: BorderRadius.circular(R.radiusMd),
                border: _valid ? null : Border.all(color: R.subtle),
              ),
              child: Center(
                child: Text(
                  _valid
                      ? 'Spin for ₹22  ·  ${_selected.length} brands'
                      : 'Select 5+ brands from 2+ categories',
                  style: TextStyle(
                    color: _valid ? Colors.black : R.subtle,
                    fontWeight: FontWeight.w800, fontSize: 15),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _hint(bool ok, String text) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(ok ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
        size: 16, color: ok ? const Color(0xFF4CAF50) : R.subtle),
      const SizedBox(width: 4),
      Text(text, style: TextStyle(color: ok ? const Color(0xFF4CAF50) : R.subtle, fontSize: 12)),
    ],
  );
}
