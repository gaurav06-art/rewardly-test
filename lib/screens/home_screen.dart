import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme.dart';
import '../data/brands_data.dart';
import '../models/brand.dart';
import '../state/app_state_instance.dart';
import '../widgets/press_btn.dart';
import '../widgets/brand_logo.dart';
import '../widgets/wheel_painter.dart';
import 'offers_screen.dart';
import 'nearby_stores_screen.dart';
import 'refer_screen.dart';
import 'spin_screen.dart';
import 'premium_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Timer? _ticker;
  Timer? _bannerTimer;
  String _sortMode = 'Distance';
  final Set<String> _homeCategories = {};
  String _searchQuery = '';
  final TextEditingController _searchCtrl = TextEditingController();
  bool _spinBannerGone = false;
  bool _prevCanSpin = false;

  List<Brand> get _displayBrands {
    var list = _homeCategories.isEmpty
        ? List<Brand>.from(kBrands)
        : kBrands.where((b) => _homeCategories.contains(b.category)).toList();
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      list = list.where((b) => b.name.toLowerCase().contains(q) || b.category.toLowerCase().contains(q)).toList();
    }
    switch (_sortMode) {
      case 'Rating':
        list.sort((a, b) => b.rating.compareTo(a.rating));
      case 'Cashback High to Low':
        list.sort((a, b) => b.reviewCount.compareTo(a.reviewCount));
      default:
        list.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    }
    return list;
  }

  static const _catLabels = [
    'Fashion', 'Footwear', 'Electronics', 'Entertainment', 'Food', 'Grocery',
  ];
  static const _catIcons = [
    Icons.checkroom_rounded, Icons.directions_run_rounded, Icons.devices_rounded,
    Icons.live_tv_rounded, Icons.restaurant_rounded, Icons.local_grocery_store_rounded,
  ];
  static const _catColors = [
    Color(0xFFE8344E), Color(0xFFFF6D00), Color(0xFF1565C0),
    Color(0xFF0277BD), Color(0xFF2E7D32), Color(0xFF00838F),
  ];

  Future<void> _watchAd() async {
    HapticFeedback.lightImpact();
    await showDialog(context: context, barrierDismissible: false, builder: (_) => const AdCountdownDialog());
    appState.awardAdCoins();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('+50 coins awarded! 🎉'), backgroundColor: Color(0xFF221A3A)));
    }
  }

  Future<void> _paidSpin() async {
    if (appState.coins < 22) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Not enough coins. Watch ads to earn more.'), backgroundColor: Color(0xFF221A3A)));
      return;
    }
    Navigator.of(context).push(MaterialPageRoute(fullscreenDialog: true, builder: (_) => const PaidSpinCustomiseScreen()));
  }

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) { if (mounted) setState(() {}); });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _bannerTimer?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    if (appState.canSpin && !_prevCanSpin && !_spinBannerGone) {
      _spinBannerGone = false;
      _bannerTimer?.cancel();
      _bannerTimer = Timer(const Duration(seconds: 3), () { if (mounted) setState(() => _spinBannerGone = true); });
    }
    _prevCanSpin = appState.canSpin;
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) => Scaffold(
        backgroundColor: const Color(0xFFE8344E),
        body: Stack(
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFE8344E), Color(0xFF7B2FBE)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
            SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _topSection(context, mq.size.height),
                  _bottomSection(context),
                  SizedBox(height: mq.padding.bottom + 80),
                ],
              ),
            ),
            if (kDebugMode)
              Positioned(
                right: 16,
                bottom: mq.padding.bottom + 16,
                child: FloatingActionButton.small(
                  heroTag: 'dev_fab',
                  backgroundColor: Colors.red.shade700,
                  onPressed: () => _showDevMenu(context),
                  child: const Text('DEV', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.white)),
                ),
              ),
            if (appState.canSpin && !_spinBannerGone)
              Positioned(
                top: mq.padding.top + 8, left: 16, right: 16,
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(color: const Color(0xFF00C853), borderRadius: BorderRadius.circular(12),
                        boxShadow: const [BoxShadow(blurRadius: 8, color: Colors.black26, offset: Offset(0, 3))]),
                    child: Row(children: [
                      const Icon(Icons.casino_rounded, color: Colors.white, size: 18),
                      const SizedBox(width: 8),
                      const Expanded(child: Text('Your free spin is ready! 🎰',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13))),
                      GestureDetector(
                        onTap: () => setState(() => _spinBannerGone = true),
                        child: const Icon(Icons.close, color: Colors.white70, size: 16)),
                    ]),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showDevMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const ListTile(title: Text('Debug Menu', style: TextStyle(fontWeight: FontWeight.bold))),
          ListTile(leading: const Icon(Icons.refresh), title: const Text('Reset Free Spin Timer'),
            onTap: () { Navigator.pop(context); appState.debugResetSpinTimer(); }),
          ListTile(leading: const Icon(Icons.add_circle_outline), title: const Text('Add 500 Coins'),
            onTap: () { Navigator.pop(context); appState.debugAddCoins(500); }),
          ListTile(leading: const Icon(Icons.card_giftcard), title: const Text('Add Expired Coupon'),
            onTap: () { Navigator.pop(context); appState.debugAddExpiredCoupon(); }),
          ListTile(leading: const Icon(Icons.timelapse, color: Colors.red),
            title: const Text('Add Expiring Soon Coupon (2h) — tests red dot'),
            onTap: () { Navigator.pop(context); appState.debugAddExpiringSoonCoupon(); }),
          ListTile(leading: const Icon(Icons.star, color: Color(0xFFFFD700)),
            title: const Text('Trigger Life Coupon Win'),
            onTap: () {
              Navigator.pop(context);
              appState.debugAddExpiredCoupon();
              final expired = appState.expiredRewards;
              if (expired.isEmpty) {
                appState.addLifeCoupon();
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No expired coupons — Life Coupon banked')));
              } else {
                appState.reviveRewardFor48h(expired.first.id);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Revived: ${expired.first.brandName}')));
              }
            }),
        ]),
      ),
    );
  }

  Widget _topSection(BuildContext context, double sh) => SizedBox(
    height: sh * 0.52,
    child: SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  const Text('Good morning', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  Text(appState.userName,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18)),
                ]),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(20)),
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
            child: LayoutBuilder(builder: (_, c) {
              final sz = min(c.maxWidth - 40.0, c.maxHeight - 12.0);
              return Center(child: _wheelStack(context, sz));
            }),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 6, 0, 16),
            child: Text(
              appState.canSpin ? 'Ready to spin now!' : '${appState.formattedTimeUntilSpin} until free spin',
              style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _wheelStack(BuildContext context, double sz) => SizedBox(
    width: sz, height: sz,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: sz + 10, height: sz + 10,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.38), blurRadius: 28, offset: const Offset(0, 12), spreadRadius: 2),
              BoxShadow(color: const Color(0xFFE8344E).withValues(alpha: 0.45), blurRadius: 32, spreadRadius: 4),
              BoxShadow(color: const Color(0xFFFF8C00).withValues(alpha: 0.22), blurRadius: 56, spreadRadius: 10),
            ],
          ),
        ),
        CustomPaint(
          size: Size.square(sz),
          painter: WheelPainter(segments: kFreeSegments, rotationAngle: 0, showPointer: true),
        ),
        PressBtn(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(fullscreenDialog: true, builder: (_) => const SpinScreen())),
          child: Container(
            width: 60, height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(colors: [Color(0xFFE8344E), Color(0xFF7B2FBE)], begin: Alignment.topLeft, end: Alignment.bottomRight),
              border: Border.all(color: Colors.white, width: 2.5),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 10, offset: const Offset(0, 4))],
            ),
            alignment: Alignment.center,
            child: const Text('Spin', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15)),
          ),
        ),
      ],
    ),
  );

  Widget _bottomSection(BuildContext context) => Container(
    decoration: const BoxDecoration(color: Color(0xFF120A2E), borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    padding: const EdgeInsets.fromLTRB(0, 20, 0, 0),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        child: Row(children: [
          Expanded(child: _actionBtn(icon: Icons.redeem_rounded, label: 'My\nRewards',
            gradColors: const [Color(0xFFE8344E), Color(0xFFCC2060)],
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const OffersScreen())))),
          const SizedBox(width: 12),
          Expanded(child: _actionBtn(icon: Icons.people_alt_rounded, label: 'Refer\n& Earn',
            gradColors: const [Color(0xFF7B2FBE), Color(0xFF5A1FAA)],
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ReferEarnScreen())))),
          const SizedBox(width: 12),
          Expanded(child: _actionBtn(icon: Icons.location_on_rounded, label: 'Nearby\nStores',
            gradColors: const [Color(0xFFE65C00), Color(0xFFFF8C00)],
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NearbyBrandsScreen())))),
        ]),
      ),
      const Padding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, 10),
        child: Text('Browse by Category', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800))),
      SizedBox(
        height: 90,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          separatorBuilder: (_, _) => const SizedBox(width: 14),
          itemCount: _catLabels.length,
          itemBuilder: (_, i) => _catItem(i),
        ),
      ),
      const SizedBox(height: 16),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: PressBtn(
          onTap: _watchAd,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            decoration: BoxDecoration(color: R.cardBg, borderRadius: BorderRadius.circular(R.radiusMd), border: Border.all(color: const Color(0xFF2E2450))),
            child: Row(children: [
              const Icon(Icons.play_circle_rounded, color: Color(0xFFFFD700), size: 22),
              const SizedBox(width: 10),
              const Expanded(child: Text('Watch Ad · Free', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFFFFD700).withValues(alpha: 0.15), borderRadius: BorderRadius.circular(20)),
                child: const Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.toll_rounded, color: Color(0xFFFFD700), size: 13),
                  SizedBox(width: 4),
                  Text('+50 coins', style: TextStyle(color: Color(0xFFFFD700), fontSize: 12, fontWeight: FontWeight.w700)),
                ]),
              ),
            ]),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
        child: PressBtn(
          onTap: _paidSpin,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFFF6D00), Color(0xFFFFAB40)]),
              borderRadius: BorderRadius.circular(R.radiusMd),
            ),
            child: Row(children: [
              const Icon(Icons.casino_rounded, color: Colors.white, size: 22),
              const SizedBox(width: 10),
              const Expanded(child: Text('Spin for ₹20', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(20)),
                child: const Text('+50 coins', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
              ),
            ]),
          ),
        ),
      ),
      const Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 16, 12),
        child: Text('₹2 convenience fee applies', style: TextStyle(color: Colors.white54, fontSize: 11))),
      if (!appState.premiumOwned)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          child: PressBtn(
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PremiumWheelScreen())),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: BoxDecoration(gradient: R.brandGradient, borderRadius: BorderRadius.circular(R.radiusMd)),
              child: const Row(children: [
                Icon(Icons.workspace_premium_rounded, color: Colors.white, size: 22),
                SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Unlock Premium Wheel', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
                  Text('3× boost · custom slots · no cooldown', style: TextStyle(color: Colors.white70, fontSize: 11)),
                ])),
                Icon(Icons.arrow_forward_ios_rounded, color: Colors.white70, size: 16),
              ]),
            ),
          ),
        ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Best Offers Near You', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
          PressBtn(
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NearbyBrandsScreen())),
            child: const Text('See all', style: TextStyle(color: Color(0xFFE8344E), fontSize: 13, fontWeight: FontWeight.w700))),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: TextField(
          controller: _searchCtrl,
          style: const TextStyle(color: Colors.white, fontSize: 13),
          decoration: InputDecoration(
            hintText: 'Search brands...',
            hintStyle: const TextStyle(color: Colors.white54, fontSize: 13),
            prefixIcon: const Icon(Icons.search, color: Colors.white54, size: 18),
            suffixIcon: _searchQuery.isNotEmpty
                ? GestureDetector(
                    onTap: () { _searchCtrl.clear(); setState(() => _searchQuery = ''); },
                    child: const Icon(Icons.close, color: Colors.white54, size: 18))
                : null,
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(vertical: 10),
          ),
          onChanged: (q) => setState(() => _searchQuery = q),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Row(children: [
          _filterChip(Icons.sort_rounded, 'Sort', active: _sortMode != 'Distance', onTap: _showSortSheet),
          const SizedBox(width: 8),
          _filterChip(Icons.tune_rounded, _homeCategories.isEmpty ? 'Filter' : 'Filter (${_homeCategories.length})',
            active: _homeCategories.isNotEmpty, onTap: _showFilterSheet),
        ]),
      ),
      if (_displayBrands.isEmpty)
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 40),
          child: Center(child: Text('No brands found', style: TextStyle(color: Colors.white54, fontSize: 13))))
      else
        SizedBox(
          height: 232,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            itemCount: _displayBrands.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (_, i) => _hBrandCard(_displayBrands[i], i),
          ),
        ),
    ]),
  );

  Widget _actionBtn({required IconData icon, required String label, required List<Color> gradColors, required VoidCallback onTap}) =>
      PressBtn(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: gradColors, begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: gradColors[0].withValues(alpha: 0.38), blurRadius: 14, offset: const Offset(0, 5))],
          ),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, color: Colors.white, size: 22),
            const SizedBox(height: 6),
            Text(label, textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700, height: 1.2)),
          ]),
        ),
      );

  void _showSortSheet() {
    const options = ['Distance', 'Rating', 'Cashback High to Low'];
    showModalBottomSheet(
      context: context, backgroundColor: R.cardBg,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Column(mainAxisSize: MainAxisSize.min, children: [
        const SizedBox(height: 16),
        const Text('Sort by', style: R.title),
        const SizedBox(height: 8),
        for (final opt in options)
          ListTile(
            title: Text(opt, style: R.body.copyWith(
              color: _sortMode == opt ? R.magenta : R.onSurface,
              fontWeight: _sortMode == opt ? FontWeight.w700 : FontWeight.w400)),
            trailing: _sortMode == opt ? const Icon(Icons.check_rounded, color: R.magenta) : null,
            onTap: () { HapticFeedback.selectionClick(); setState(() => _sortMode = opt); Navigator.pop(context); },
          ),
        const SizedBox(height: 16),
      ]),
    );
  }

  void _showFilterSheet() {
    const cats = ['Fashion', 'Footwear', 'Electronics', 'Food', 'Beauty', 'Grocery', 'Entertainment'];
    final local = Set<String>.from(_homeCategories);
    showModalBottomSheet(
      context: context, backgroundColor: R.cardBg,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => StatefulBuilder(builder: (ctx, setLocal) => Column(mainAxisSize: MainAxisSize.min, children: [
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Filter by Category', style: R.title),
            if (local.isNotEmpty)
              TextButton(
                onPressed: () { setLocal(() => local.clear()); },
                child: const Text('Clear All', style: TextStyle(color: R.magenta, fontWeight: FontWeight.w600, fontSize: 13))),
          ]),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Wrap(spacing: 8, runSpacing: 8, children: [
            for (final cat in cats)
              GestureDetector(
                onTap: () { HapticFeedback.selectionClick(); setLocal(() { if (local.contains(cat)) { local.remove(cat); } else { local.add(cat); } }); },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: local.contains(cat) ? R.brandGradient : null,
                    color: local.contains(cat) ? null : R.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: local.contains(cat) ? Colors.transparent : const Color(0xFF2E2450)),
                  ),
                  child: Text(cat, style: TextStyle(
                    color: local.contains(cat) ? Colors.white : R.subtle,
                    fontSize: 13, fontWeight: local.contains(cat) ? FontWeight.w700 : FontWeight.w400)),
                ),
              ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
          child: PressBtn(
            onTap: () { setState(() { _homeCategories.clear(); _homeCategories.addAll(local); }); Navigator.pop(ctx); },
            child: Container(
              width: double.infinity, height: 50,
              decoration: BoxDecoration(gradient: R.brandGradient, borderRadius: BorderRadius.circular(25)),
              alignment: Alignment.center,
              child: Text(local.isEmpty ? 'Show All' : 'Apply (${local.length} selected)',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
            ),
          ),
        ),
      ])),
    );
  }

  Widget _filterChip(IconData icon, String label, {bool active = false, VoidCallback? onTap}) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: active ? Colors.white.withValues(alpha: 0.25) : Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: active ? Colors.white.withValues(alpha: 0.6) : Colors.white.withValues(alpha: 0.2), width: 1),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: active ? Colors.white : Colors.white70, size: 14),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(color: active ? Colors.white : Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
      ]),
    ));

  Widget _hBrandCard(Brand brand, int index) {
    final brandColor = kBrandColors[brand.id] ?? kBLS[brand.id]?.bg ?? const Color(0xFF6A00FF);
    final cashbackPct = (brand.rating * 2).toStringAsFixed(0);
    final distText = brand.distanceKm >= 99 ? 'Online' : '${brand.distanceKm.toStringAsFixed(1)} km';
    return SizedBox(
      width: 160, height: 220,
      child: PressBtn(
        onTap: () {},
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1A1628),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFF2E2450)),
            boxShadow: [BoxShadow(color: brandColor.withValues(alpha: 0.28), blurRadius: 18, offset: const Offset(0, 6))],
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              height: 100,
              decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
              alignment: Alignment.center,
              child: BrandLogo(brandId: brand.id, size: 64),
            ),
            Expanded(child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(brand.name, style: const TextStyle(color: R.onSurface, fontSize: 13, fontWeight: FontWeight.w800), maxLines: 1, overflow: TextOverflow.ellipsis),
                Text('$cashbackPct% Cashback', style: TextStyle(color: brandColor, fontSize: 15, fontWeight: FontWeight.w900), maxLines: 1, overflow: TextOverflow.ellipsis),
                Row(children: [
                  const Icon(Icons.star_rounded, size: 11, color: Color(0xFFFFD700)),
                  const SizedBox(width: 3),
                  Text('${brand.rating}', style: const TextStyle(color: R.onSurface, fontSize: 11, fontWeight: FontWeight.w700)),
                  const Spacer(),
                  const Icon(Icons.near_me_rounded, size: 11, color: R.subtle),
                  const SizedBox(width: 2),
                  Text(distText, style: const TextStyle(color: R.subtle, fontSize: 10, fontWeight: FontWeight.w600)),
                ]),
              ]),
            )),
          ]),
        ),
      ),
    );
  }

  Widget _catItem(int i) {
    final cat = _catLabels[i];
    final selected = _homeCategories.contains(cat);
    return PressBtn(
      onTap: () => setState(() { if (selected) { _homeCategories.remove(cat); } else { _homeCategories.add(cat); } }),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(
          width: 52, height: 52,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(colors: [_catColors[i], _catColors[i].withValues(alpha: 0.6)], begin: Alignment.topLeft, end: Alignment.bottomRight),
            border: selected ? Border.all(color: Colors.white, width: 2.5) : null,
            boxShadow: [BoxShadow(color: _catColors[i].withValues(alpha: selected ? 0.7 : 0.35), blurRadius: selected ? 16 : 8, offset: const Offset(0, 3))],
          ),
          child: Icon(_catIcons[i], color: Colors.white, size: 24),
        ),
        const SizedBox(height: 6),
        Text(_catLabels[i], style: TextStyle(
          color: selected ? Colors.white : Colors.white70,
          fontSize: 10, fontWeight: selected ? FontWeight.w800 : FontWeight.w600)),
      ]),
    );
  }
}
