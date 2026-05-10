import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../models/brand.dart';
import '../data/brands_data.dart';
import '../state/app_state_instance.dart';
import '../widgets/press_btn.dart';
import '../widgets/brand_logo.dart';

class NearbyBrandsScreen extends StatefulWidget {
  const NearbyBrandsScreen({super.key});
  @override
  State<NearbyBrandsScreen> createState() => _NearbyBrandsScreenState();
}

class _NearbyBrandsScreenState extends State<NearbyBrandsScreen> {
  String _selectedCategory = 'All';
  bool _showMap = true;

  static const _cats = ['All', 'Fashion', 'Footwear', 'Electronics', 'Food', 'Beauty', 'Grocery'];

  List<Brand> get _filtered {
    var nearby = List<Brand>.from(appState.nearbyBrands);
    if (appState.locationGranted) nearby.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    if (_selectedCategory == 'All') return nearby;
    return nearby.where((b) => b.category == _selectedCategory).toList();
  }

  void _openSheet(Brand b) {
    final hours = kStoreHours[b.id];
    final address = kStoreAddress[b.id];
    final offers = brandOffers(b);
    final reviewsText = b.reviewCount >= 1000
        ? '${(b.reviewCount / 1000).toStringAsFixed(b.reviewCount % 1000 == 0 ? 0 : 1)}k reviews'
        : '${b.reviewCount} reviews';
    final isOffline = kOfflineBrands.contains(b.id);

    bool isOpenNow = false;
    if (hours != null) {
      final now = TimeOfDay.now();
      final parts = hours.split('–').map((s) => s.trim()).toList();
      TimeOfDay? parse(String t) {
        final ispm = t.toLowerCase().contains('pm');
        final isam = t.toLowerCase().contains('am');
        final digits = t.replaceAll(RegExp(r'[^0-9:]'), '');
        final hm = digits.split(':');
        if (hm.isEmpty) return null;
        int h = int.tryParse(hm[0]) ?? 0;
        final m = hm.length > 1 ? (int.tryParse(hm[1]) ?? 0) : 0;
        if (ispm && h != 12) h += 12;
        if (isam && h == 12) h = 0;
        return TimeOfDay(hour: h, minute: m);
      }
      final open = parse(parts[0]);
      final close = parts.length > 1 ? parse(parts[1]) : null;
      if (open != null && close != null) {
        final nowMins = now.hour * 60 + now.minute;
        final openMins = open.hour * 60 + open.minute;
        final closeMins = close.hour * 60 + close.minute;
        isOpenNow = nowMins >= openMins && nowMins < closeMins;
      }
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: R.cardBg,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.65,
        maxChildSize: 0.92,
        minChildSize: 0.4,
        expand: false,
        builder: (ctx, sc) => Column(children: [
          Container(
            margin: const EdgeInsets.only(top: 10, bottom: 6),
            width: 36, height: 4,
            decoration: BoxDecoration(color: const Color(0xFF3A3050), borderRadius: BorderRadius.circular(2))),
          Expanded(child: ListView(controller: sc, padding: const EdgeInsets.fromLTRB(20, 4, 20, 24), children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              BrandLogo(brandId: b.id, size: 58),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(b.name, style: R.title),
                const SizedBox(height: 2),
                Text(b.category, style: R.caption),
                const SizedBox(height: 6),
                Row(children: [
                  const Icon(Icons.star_rounded, color: Color(0xFFFFD700), size: 15),
                  const SizedBox(width: 3),
                  Text('${b.rating}', style: R.bodyBold),
                  const SizedBox(width: 6),
                  Text('($reviewsText)', style: R.caption),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6A00FF).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: R.magenta.withValues(alpha: 0.4)),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.near_me_rounded, color: R.magenta, size: 12),
                      const SizedBox(width: 3),
                      Text('${b.distanceKm.toStringAsFixed(1)} km',
                        style: const TextStyle(color: R.magenta, fontSize: 11, fontWeight: FontWeight.w700)),
                    ]),
                  ),
                ]),
                if (b.tagline.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(b.tagline, style: const TextStyle(color: R.subtle, fontSize: 11, fontStyle: FontStyle.italic)),
                ],
              ])),
            ]),
            const SizedBox(height: 16),
            const Divider(color: Color(0xFF2E2450), height: 1),
            const SizedBox(height: 14),
            if (hours != null) ...[
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.access_time_rounded, color: R.subtle, size: 16),
                const SizedBox(width: 10),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Text(hours, style: R.body),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: isOpenNow ? const Color(0xFF00C853).withValues(alpha: 0.15) : const Color(0xFFE53935).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(isOpenNow ? 'Open Now' : 'Closed',
                        style: TextStyle(
                          color: isOpenNow ? const Color(0xFF00C853) : const Color(0xFFE53935),
                          fontSize: 11, fontWeight: FontWeight.w700)),
                    ),
                  ]),
                  const Text('Mon – Sun', style: R.caption),
                ])),
              ]),
              const SizedBox(height: 12),
            ],
            if (address != null) ...[
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.location_on_rounded, color: R.subtle, size: 16),
                const SizedBox(width: 10),
                Expanded(child: Text(address, style: R.body)),
              ]),
              const SizedBox(height: 14),
            ],
            if (hours == null && address == null)
              const Padding(
                padding: EdgeInsets.only(bottom: 14),
                child: Row(children: [
                  Icon(Icons.info_outline_rounded, color: R.subtle, size: 14),
                  SizedBox(width: 6),
                  Text('Store info not available', style: R.caption),
                ]),
              ),
            const Divider(color: Color(0xFF2E2450), height: 1),
            const SizedBox(height: 14),
            Row(children: [
              const Icon(Icons.local_offer_rounded, color: R.magenta, size: 15),
              const SizedBox(width: 6),
              Text('Available Offers (${offers.length})', style: R.bodyBold),
            ]),
            const SizedBox(height: 10),
            ...offers.map((offer) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(gradient: R.brandGradient, borderRadius: BorderRadius.circular(6)),
                  child: Text(offer.$2, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(offer.$1, style: R.body)),
              ]),
            )),
            const SizedBox(height: 16),
            const Divider(color: Color(0xFF2E2450), height: 1),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: PressBtn(
                onTap: () { Navigator.pop(ctx); launchMaps(b.id, b.name); },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  decoration: BoxDecoration(
                    color: R.surface,
                    borderRadius: BorderRadius.circular(R.radiusMd),
                    border: Border.all(color: R.magenta.withValues(alpha: 0.6)),
                  ),
                  alignment: Alignment.center,
                  child: const Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.directions_rounded, color: R.magenta, size: 18),
                    SizedBox(width: 6),
                    Text('Navigate', style: TextStyle(color: R.magenta, fontWeight: FontWeight.w700)),
                  ]),
                ),
              )),
              if (!isOffline) ...[
                const SizedBox(width: 10),
                Expanded(child: PressBtn(
                  onTap: () { Navigator.pop(ctx); launchWebsite(b.id, b.name); },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    decoration: BoxDecoration(gradient: R.brandGradient, borderRadius: BorderRadius.circular(R.radiusMd)),
                    alignment: Alignment.center,
                    child: const Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.language_rounded, color: Colors.white, size: 18),
                      SizedBox(width: 6),
                      Text('Visit Website', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                    ]),
                  ),
                )),
              ],
            ]),
          ])),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: appState,
    builder: (context, _) => Scaffold(
      backgroundColor: R.surface,
      appBar: AppBar(
        backgroundColor: R.surface, elevation: 0,
        title: const Text('Nearby Stores', style: R.title),
        leading: PressBtn(
          onTap: () => Navigator.pop(context),
          child: const Icon(Icons.arrow_back_ios_new_rounded, color: R.onSurface, size: 20)),
        actions: [
          PressBtn(
            onTap: () => setState(() => _showMap = !_showMap),
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Icon(_showMap ? Icons.list_rounded : Icons.map_rounded, color: R.onSurface)),
          ),
        ],
      ),
      body: Column(children: [
        SizedBox(height: 38, child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemCount: _cats.length,
          itemBuilder: (_, i) {
            final cat = _cats[i]; final active = cat == _selectedCategory;
            return PressBtn(
              onTap: () => setState(() => _selectedCategory = cat),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  gradient: active ? R.brandGradient : null,
                  color: active ? null : R.cardBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: active ? Colors.transparent : const Color(0xFF2E2450)),
                ),
                child: Text(cat, style: TextStyle(color: active ? Colors.white : R.subtle, fontSize: 12, fontWeight: active ? FontWeight.w700 : FontWeight.w400)),
              ),
            );
          },
        )),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(children: [
            Icon(appState.locationGranted ? Icons.near_me_rounded : Icons.location_off_rounded,
                color: appState.locationGranted ? R.magenta : R.subtle, size: 16),
            const SizedBox(width: 6),
            Text(appState.locationGranted
                ? 'Showing stores near your location · ${_filtered.length} found'
                : '${_filtered.length} stores nearby',
              style: R.caption),
          ]),
        ),
        const SizedBox(height: 8),
        Expanded(child: !appState.locationGranted
          ? Center(child: Padding(padding: const EdgeInsets.all(32), child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.location_off_rounded, color: R.subtle, size: 56),
              const SizedBox(height: 16),
              const Text('Enable location to see stores near you', style: R.caption, textAlign: TextAlign.center),
              const SizedBox(height: 20),
              PressBtn(
                onTap: () => appState.setLocationGranted(true),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(gradient: R.brandGradient, borderRadius: BorderRadius.circular(R.radiusMd)),
                  child: const Text('Enable Location', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                )),
            ])))
          : _filtered.isEmpty
            ? const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.store_rounded, color: R.subtle, size: 48),
                SizedBox(height: 12),
                Text('No stores in this category', style: R.caption),
              ]))
            : _showMap
              ? _MapView(brands: _filtered, onPin: _openSheet, showLocationDot: appState.locationGranted)
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemCount: _filtered.length,
                  itemBuilder: (_, i) => _NearbyBrandTile(brand: _filtered[i], onTap: () => _openSheet(_filtered[i])),
                ),
        ),
      ]),
    ),
  );
}

class _MapView extends StatelessWidget {
  const _MapView({required this.brands, required this.onPin, this.showLocationDot = false});
  final List<Brand> brands;
  final void Function(Brand) onPin;
  final bool showLocationDot;

  static Offset _norm(Brand b) {
    final h = b.id.hashCode;
    final x = ((h & 0xFF) / 255.0) * 0.76 + 0.12;
    final y = (((h >> 8) & 0xFF) / 255.0) * 0.68 + 0.14;
    return Offset(x, y);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (_, c) {
    final sz = Size(c.maxWidth, c.maxHeight);
    return Stack(children: [
      GestureDetector(
        onTapDown: (d) {
          Brand? hit;
          double best = 32;
          for (final b in brands) {
            final p = _norm(b).scale(sz.width, sz.height);
            final dist = (p - d.localPosition).distance;
            if (dist < best) { best = dist; hit = b; }
          }
          if (hit != null) onPin(hit);
        },
        child: CustomPaint(size: sz, painter: _MapPainter(brands: brands, normOf: _norm)),
      ),
      if (showLocationDot)
        Positioned(
          left: sz.width * 0.5 - 10,
          top: sz.height * 0.5 - 10,
          child: Container(
            width: 20, height: 20,
            decoration: BoxDecoration(
              color: const Color(0xFF2196F3),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2.5),
              boxShadow: [BoxShadow(color: const Color(0xFF2196F3).withValues(alpha: 0.5), blurRadius: 8, spreadRadius: 2)],
            ),
          ),
        ),
      Positioned(right: 14, bottom: 14, child: PressBtn(
        onTap: () {},
        child: Container(
          width: 44, height: 44,
          decoration: BoxDecoration(
            color: const Color(0xFFFFD700),
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: const Color(0xFFFFD700).withValues(alpha: 0.4), blurRadius: 10, spreadRadius: 1)]),
          child: const Icon(Icons.my_location_rounded, color: Colors.white, size: 22),
        ),
      )),
    ]);
  });
}

class _MapPainter extends CustomPainter {
  const _MapPainter({required this.brands, required this.normOf});
  final List<Brand> brands;
  final Offset Function(Brand) normOf;

  static const _catColors = {
    'Fashion': Color(0xFFE8344E), 'Footwear': Color(0xFF9B2070),
    'Electronics': Color(0xFF5A1FAA), 'Food': Color(0xFFCC5500),
    'Beauty': Color(0xFF7B2FBE), 'Grocery': Color(0xFF2E7D32),
    'Entertainment': Color(0xFF0277BD),
  };

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height),
        Paint()..color = const Color(0xFF0E0C16));
    final road = Paint()..color = const Color(0xFF2E2450)..strokeWidth = 6..strokeCap = StrokeCap.round;
    final roadLight = Paint()..color = const Color(0xFF1A1628)..strokeWidth = 2;
    for (var i = 1; i <= 3; i++) {
      canvas.drawLine(Offset(0, size.height * i / 4), Offset(size.width, size.height * i / 4), road);
      canvas.drawLine(Offset(size.width * i / 4, 0), Offset(size.width * i / 4, size.height), road);
      canvas.drawLine(Offset(0, size.height * i / 4), Offset(size.width, size.height * i / 4), roadLight);
      canvas.drawLine(Offset(size.width * i / 4, 0), Offset(size.width * i / 4, size.height), roadLight);
    }
    final tp = TextPainter(textDirection: TextDirection.ltr);
    for (final b in brands) {
      final n = normOf(b);
      final p = Offset(n.dx * size.width, n.dy * size.height);
      final col = _catColors[b.category] ?? R.magenta;
      canvas.drawCircle(p, 14, Paint()..color = col.withValues(alpha: 0.25));
      canvas.drawCircle(p, 10, Paint()..color = col);
      canvas.drawCircle(p, 10, Paint()..color = Colors.white.withValues(alpha: 0.15)..style = PaintingStyle.stroke..strokeWidth = 1.5);
      tp.text = TextSpan(text: b.name[0], style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w900));
      tp.layout();
      tp.paint(canvas, p - Offset(tp.width / 2, tp.height / 2));
      final label = b.name.length > 9 ? '${b.name.substring(0, 8)}…' : b.name;
      tp.text = TextSpan(text: label, style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w700,
          shadows: [Shadow(color: Color(0xFF000000), blurRadius: 3)]));
      tp.layout(maxWidth: 64);
      tp.paint(canvas, Offset(p.dx - tp.width / 2, p.dy + 13));
    }
  }

  @override
  bool shouldRepaint(_MapPainter old) => old.brands != brands;
}

class _NearbyBrandTile extends StatelessWidget {
  const _NearbyBrandTile({required this.brand, required this.onTap});
  final Brand brand;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => PressBtn(
    onTap: onTap,
    child: Container(
      decoration: R.cardDecoration,
      padding: const EdgeInsets.all(14),
      child: Row(children: [
        BrandLogo(brandId: brand.id, size: 48),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(brand.name, style: R.bodyBold),
          Text(brand.category, style: R.caption),
          const SizedBox(height: 4),
          Row(children: [
            const Icon(Icons.star_rounded, color: Color(0xFFFFD700), size: 13),
            const SizedBox(width: 3),
            Text('${brand.rating}', style: const TextStyle(color: R.onSurface, fontSize: 12, fontWeight: FontWeight.w700)),
            const SizedBox(width: 8),
            Text('${(brand.rating * 2).toStringAsFixed(0)}% Cashback',
              style: R.caption.copyWith(color: R.magenta, fontWeight: FontWeight.w600)),
          ]),
        ])),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(gradient: R.brandGradient, borderRadius: BorderRadius.circular(8)),
            child: Text('${brand.distanceKm.toStringAsFixed(1)} km',
              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(color: R.surface, borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFF2E2450))),
            child: const Text('View', style: TextStyle(color: R.onSurface, fontSize: 11, fontWeight: FontWeight.w700)),
          ),
        ]),
      ]),
    ),
  );
}
