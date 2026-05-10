import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme.dart';
import '../data/brands_data.dart';
import '../state/app_state_instance.dart';
import '../widgets/brand_logo.dart';
import '../widgets/press_btn.dart';
import 'premium_screen.dart';
import 'refer_screen.dart';
import 'splash_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Widget _stat(String v, String l) => Expanded(child: Container(
    padding: const EdgeInsets.symmetric(vertical: 14), decoration: R.cardDecoration,
    child: Column(children: [
      Text(v, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
      const SizedBox(height: 2), Text(l, style: R.caption),
    ]),
  ));

  Widget _banner(BuildContext ctx, String title, String sub, IconData icon, {required VoidCallback onTap}) =>
    Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: PressBtn(onTap: () { HapticFeedback.lightImpact(); onTap(); },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(gradient: R.brandGradient, borderRadius: BorderRadius.circular(R.radiusMd)),
          child: Row(children: [
            Icon(icon, color: Colors.white, size: 22),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
              Text(sub, style: const TextStyle(color: Colors.white70, fontSize: 12)),
            ])),
            const Icon(Icons.chevron_right_rounded, color: Colors.white70, size: 20),
          ]),
        ),
      ),
    );

  Widget _section(String title, List<Widget> items) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.only(left: 4, bottom: 8),
        child: Text(title.toUpperCase(), style: const TextStyle(color: R.subtle, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.2))),
      Container(decoration: R.cardDecoration, child: Column(children: [
        for (var i = 0; i < items.length; i++) ...[
          items[i],
          if (i < items.length - 1) const Divider(height: 1, thickness: 1, color: Color(0xFF2E2450), indent: 50),
        ],
      ])),
    ]),
  );

  Widget _item(BuildContext context, IconData icon, String label,
      {String? sub, Color? col, Widget? trailing, VoidCallback? onTap}) =>
    PressBtn(
      onTap: onTap != null ? () { HapticFeedback.lightImpact(); onTap(); } : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(children: [
          Icon(icon, color: col ?? R.subtle, size: 20), const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text(label, style: R.body.copyWith(color: col ?? R.onSurface, fontWeight: FontWeight.w600)),
            if (sub != null) Text(sub, style: R.caption),
          ])),
          trailing ?? (onTap != null ? Icon(Icons.chevron_right_rounded, color: col ?? R.subtle, size: 20) : const SizedBox.shrink()),
        ]),
      ),
    );

  void _showPrivacy(BuildContext context) => showModalBottomSheet(
    context: context, backgroundColor: R.cardBg, isScrollControlled: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (_) => StatefulBuilder(builder: (ctx, set) {
      bool analytics = true, personalisation = true, locationHistory = false;
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Privacy', style: R.title),
          const SizedBox(height: 4),
          const Text('Control how your data is used', style: R.caption),
          const SizedBox(height: 12),
          for (final e in [
            ('Analytics & crash reports', analytics,       (bool v) => set(() => analytics = v)),
            ('Personalised offers',       personalisation, (bool v) => set(() => personalisation = v)),
            ('Save location history',     locationHistory, (bool v) => set(() => locationHistory = v)),
          ]) SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(e.$1, style: R.body),
            value: e.$2,
            activeThumbColor: R.magenta,
            onChanged: (v) { HapticFeedback.lightImpact(); e.$3(v); },
          ),
          const Divider(color: Color(0xFF2E2450)),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Delete my data', style: TextStyle(color: R.darkPink, fontWeight: FontWeight.w600, fontSize: 14)),
            trailing: const Icon(Icons.chevron_right_rounded, color: R.subtle),
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Data deletion request submitted (demo)'), backgroundColor: Color(0xFF221A3A))),
          ),
        ]),
      );
    }),
  );

  void _showSavedBrands(BuildContext context) => showModalBottomSheet(
    context: context, backgroundColor: R.cardBg, isScrollControlled: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (_) => StatefulBuilder(builder: (ctx, set) {
      final saved = <String>{'nike', 'zara', 'starbucks', 'netflix'};
      return DraggableScrollableSheet(
        initialChildSize: 0.6, maxChildSize: 0.9, minChildSize: 0.4, expand: false,
        builder: (_, sc) => Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(children: [
              const Expanded(child: Text('Saved Brands', style: R.title)),
              Text('${saved.length} saved', style: R.caption),
            ]),
          ),
          Expanded(child: ListView.separated(
            controller: sc,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            separatorBuilder: (c, i) => const Divider(height: 1, color: Color(0xFF2E2450)),
            itemCount: kBrands.length,
            itemBuilder: (c, i) {
              final b = kBrands[i];
              final isSaved = saved.contains(b.id);
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: BrandLogo(brandId: b.id, size: 36),
                title: Text(b.name, style: R.body),
                subtitle: Text(b.category, style: R.caption),
                trailing: IconButton(
                  icon: Icon(
                    isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                    color: isSaved ? R.magenta : R.subtle,
                  ),
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    set(() => isSaved ? saved.remove(b.id) : saved.add(b.id));
                  },
                ),
              );
            },
          )),
        ]),
      );
    }),
  );

  void _showRateApp(BuildContext context) => showModalBottomSheet(
    context: context, backgroundColor: R.cardBg, isScrollControlled: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (_) => StatefulBuilder(builder: (ctx, set) {
      int stars = 0;
      final feedCtrl = TextEditingController();
      return Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 32),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Rate Rewardly', style: R.title),
          const SizedBox(height: 4),
          const Text('Tell us what you think', style: R.caption),
          const SizedBox(height: 20),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(5, (i) => GestureDetector(
            onTap: () { HapticFeedback.lightImpact(); set(() => stars = i + 1); },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Icon(i < stars ? Icons.star_rounded : Icons.star_border_rounded,
                  color: const Color(0xFFFFD700), size: 40),
            ),
          ))),
          const SizedBox(height: 20),
          TextField(
            controller: feedCtrl,
            style: R.body,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Tell us more (optional)',
              hintStyle: R.caption,
              filled: true, fillColor: R.surface,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(R.radiusSm), borderSide: const BorderSide(color: Color(0xFF2E2450))),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: R.magenta, padding: const EdgeInsets.symmetric(vertical: 14)),
              onPressed: stars == 0 ? null : () {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text('Thanks for the $stars-star rating!'),
                  backgroundColor: const Color(0xFF221A3A),
                ));
              },
              child: const Text('Submit Review', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
            ),
          ),
        ]),
      );
    }),
  );

  void _showHelpCenter(BuildContext context) => showModalBottomSheet(
    context: context, backgroundColor: R.cardBg, isScrollControlled: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (_) => StatefulBuilder(builder: (ctx, set) {
      int? open;
      const faqs = [
        ('How do I earn coins?', 'Spin the free wheel every 6 hours, watch ads for +50 coins each, or win coins directly on the wheel.'),
        ('What is a Life Coupon?', 'A Life Coupon revives one expired reward for 48 hours. Win them by landing on JACKPOT on the free wheel.'),
        ('How do Paid Spins work?', 'Tap "Paid Spin" on the home screen, build a custom wheel with 5+ brands from 2+ categories, then pay ₹22 to spin.'),
        ('When do coupons expire?', 'Free-spin coupons last 7 days. Premium coupons last 30 days. Expiry timers are shown on each coupon card.'),
        ('Can I get a refund?', 'Coins spent on paid spins are non-refundable as per our Terms of Service. Contact support for other issues.'),
        ('How do I redeem a coupon?', 'Open the coupon from your Offers tab, tap "Redeem", then show the barcode or visit the website.'),
      ];
      return DraggableScrollableSheet(
        initialChildSize: 0.65, maxChildSize: 0.92, minChildSize: 0.4, expand: false,
        builder: (_, sc) => Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(children: [
              const Expanded(child: Text('Help Center', style: R.title)),
              TextButton(
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Opening support chat (demo)'), backgroundColor: Color(0xFF221A3A))),
                child: const Text('Contact Us', style: TextStyle(color: R.magenta, fontWeight: FontWeight.w700)),
              ),
            ]),
          ),
          Expanded(child: ListView.builder(
            controller: sc,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            itemCount: faqs.length,
            itemBuilder: (c, i) {
              final isOpen = open == i;
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: isOpen ? const Color(0xFF221A3A) : R.surface,
                  borderRadius: BorderRadius.circular(R.radiusSm),
                  border: Border.all(color: isOpen ? R.magenta : const Color(0xFF2E2450)),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(R.radiusSm),
                  onTap: () { HapticFeedback.lightImpact(); set(() => open = isOpen ? null : i); },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Expanded(child: Text(faqs[i].$1, style: R.bodyBold)),
                        Icon(isOpen ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                            color: R.subtle, size: 20),
                      ]),
                      if (isOpen) ...[
                        const SizedBox(height: 8),
                        Text(faqs[i].$2, style: R.body),
                      ],
                    ]),
                  ),
                ),
              );
            },
          )),
        ]),
      );
    }),
  );

  void _showEditProfile(BuildContext context) => showModalBottomSheet(
    context: context, backgroundColor: R.cardBg, isScrollControlled: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (_) => Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 32),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Edit Profile', style: R.title), const SizedBox(height: 16),
        _EditNameDialog(),
      ]),
    ),
  );

  void _showNotifications(BuildContext context) => showModalBottomSheet(
    context: context, backgroundColor: R.cardBg, isScrollControlled: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (_) => StatefulBuilder(builder: (ctx, set) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Align(alignment: Alignment.centerLeft, child: Text('Notifications', style: R.title)),
        const SizedBox(height: 12),
        for (final e in [
          ('Push Notifications', appState.notificationsEnabled),
          ('Offer Alerts',       appState.notificationsEnabled),
          ('Spin Reminders',     appState.notificationsEnabled),
        ]) ListTile(contentPadding: EdgeInsets.zero,
          title: Text(e.$1, style: R.body),
          trailing: Switch(
            value: e.$2, activeThumbColor: R.magenta,
            onChanged: (_) { HapticFeedback.lightImpact(); appState.toggleNotifications(); set(() {}); },
          )),
      ]),
    )),
  );

  void _showSpinHistory(BuildContext context) => showModalBottomSheet(
    context: context, backgroundColor: R.cardBg, isScrollControlled: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (_) {
      final spins = appState.myRewards
          .where((r) => r.id.startsWith('spin_') || r.id.startsWith('paid_'))
          .toList();
      return DraggableScrollableSheet(initialChildSize: 0.5, maxChildSize: 0.85, minChildSize: 0.3, expand: false,
        builder: (_, sc) => Column(children: [
          Padding(padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Row(children: [
              const Expanded(child: Text('Spin History', style: R.title)),
              Text('${spins.length} spins', style: R.caption),
            ])),
          Expanded(child: spins.isEmpty
            ? const Center(child: Text('No spins yet — spin the wheel to start!', style: R.caption))
            : ListView.separated(
                controller: sc, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                separatorBuilder: (_, _) => const Divider(height: 1, color: Color(0xFF2E2450)),
                itemCount: spins.length,
                itemBuilder: (_, i) {
                  final r = spins[i];
                  final ts = int.tryParse(r.id.split('_').last) ?? 0;
                  final dt = DateTime.fromMillisecondsSinceEpoch(ts);
                  final isPaid = r.id.startsWith('paid_');
                  return ListTile(contentPadding: EdgeInsets.zero,
                    leading: Container(width: 36, height: 36,
                      decoration: BoxDecoration(
                        gradient: isPaid
                            ? const LinearGradient(colors: [Color(0xFFFF6D00), Color(0xFFFFAB40)])
                            : R.brandGradient,
                        shape: BoxShape.circle),
                      child: const Icon(Icons.casino_rounded, color: Colors.white, size: 18)),
                    title: Text('${r.brandName} — ${r.title}', style: R.body),
                    subtitle: Text(
                      '${isPaid ? "Paid" : "Free"} spin · ${dt.day}/${dt.month}/${dt.year} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}',
                      style: R.caption),
                    trailing: r.discountPercent > 0
                        ? Text('${r.discountPercent}% off',
                            style: const TextStyle(color: R.magenta, fontWeight: FontWeight.w700, fontSize: 12))
                        : null,
                  );
                },
              )),
        ]),
      );
    },
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: appState,
    builder: (context, _) => Scaffold(
      backgroundColor: R.surface,
      body: ListView(children: [
        // ── Header ──────────────────────────────────────────────────────────
        Container(
          padding: const EdgeInsets.fromLTRB(0, 56, 0, 24),
          decoration: const BoxDecoration(gradient: R.brandGradient),
          child: Column(children: [
            Stack(clipBehavior: Clip.none, children: [
              Container(
                width: 80, height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(colors: [Color(0xFFFFD700), Color(0xFFFFA000)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                  boxShadow: [BoxShadow(color: const Color(0xFFFFD700).withValues(alpha: 0.5), blurRadius: 16, offset: const Offset(0, 4))],
                ),
                alignment: Alignment.center,
                child: appState.userPhotoUrl != null
                    ? ClipOval(child: Image.network(
                        appState.userPhotoUrl!, width: 80, height: 80, fit: BoxFit.cover,
                        errorBuilder: (context, error, stack) => Text(
                          (FirebaseAuth.instance.currentUser?.displayName ?? appState.userName).isNotEmpty
                              ? (FirebaseAuth.instance.currentUser?.displayName ?? appState.userName)[0].toUpperCase()
                              : 'R',
                          style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w900))))
                    : Text(
                        (FirebaseAuth.instance.currentUser?.displayName ?? appState.userName).isNotEmpty
                            ? (FirebaseAuth.instance.currentUser?.displayName ?? appState.userName)[0].toUpperCase()
                            : 'R',
                        style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w900)),
              ),
              Positioned(right: 2, bottom: 2, child: Container(
                width: 20, height: 20,
                decoration: BoxDecoration(color: const Color(0xFF00C853), shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2.5)),
              )),
            ]),
            const SizedBox(height: 12),
            Text(
              appState.userName == 'Rewardly User'
                  ? FirebaseAuth.instance.currentUser?.displayName ?? 'User'
                  : appState.userName,
              style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
            if (appState.userEmail.isNotEmpty || FirebaseAuth.instance.currentUser?.email != null) ...[
              const SizedBox(height: 2),
              Text(
                appState.userEmail.isEmpty
                    ? FirebaseAuth.instance.currentUser?.email ?? ''
                    : appState.userEmail,
                style: const TextStyle(color: Colors.white60, fontSize: 12)),
            ],
            const SizedBox(height: 4),
            const Text('Level 3 · 2,340 XP total', style: TextStyle(color: Colors.white70, fontSize: 12)),
          ]),
        ),
        // ── Stats ───────────────────────────────────────────────────────────
        Padding(padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Row(children: [
            _stat('${appState.coins}', 'Coins'),
            const SizedBox(width: 10),
            _stat('${appState.activeRewards.length}', 'Rewards'),
            const SizedBox(width: 10),
            _stat('${appState.redeemedRewards.length}', 'Redeemed'),
          ])),
        // ── XP bar ──────────────────────────────────────────────────────────
        Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Container(padding: const EdgeInsets.all(16), decoration: R.cardDecoration,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Level 3', style: R.bodyBold), Text('68% to Level 4', style: R.caption),
              ]),
              const SizedBox(height: 10),
              ClipRRect(borderRadius: BorderRadius.circular(4),
                child: const LinearProgressIndicator(value: 0.68, minHeight: 8,
                  backgroundColor: Color(0xFF2E2450),
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFFD700)))),
            ]))),
        // ── Banners ─────────────────────────────────────────────────────────
        _banner(context, 'Premium Wheel', 'Custom slots · 3× coin boost', Icons.casino_rounded,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PremiumWheelScreen()))),
        _banner(context, 'Refer & Earn', 'Give ₹50 · Get ₹100 per referral', Icons.people_alt_rounded,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReferEarnScreen()))),
        // ── Menu ────────────────────────────────────────────────────────────
        _section('Account', [
          _item(context, Icons.edit_rounded, 'Edit Profile', onTap: () => _showEditProfile(context)),
          _item(context, Icons.notifications_rounded, 'Notifications', onTap: () => _showNotifications(context)),
          _item(context, Icons.lock_rounded, 'Privacy', onTap: () => _showPrivacy(context)),
        ]),
        _section('Rewards', [
          _item(context, Icons.history_rounded, 'Spin History', sub: '${appState.spinsCount} spins total',
              onTap: () => _showSpinHistory(context)),
          _item(context, Icons.bookmark_rounded, 'Saved Brands', onTap: () => _showSavedBrands(context)),
        ]),
        _section('Support', [
          _item(context, Icons.help_rounded, 'Help Center', onTap: () => _showHelpCenter(context)),
          _item(context, Icons.star_rounded, 'Rate App', onTap: () => _showRateApp(context)),
          _item(context, Icons.logout_rounded, 'Sign Out', col: R.darkPink,
              onTap: () => showDialog(context: context, builder: (_) => AlertDialog(
                backgroundColor: R.cardBg,
                title: const Text('Sign out?', style: R.title),
                content: const Text('You will be returned to the welcome screen.', style: R.body),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel', style: TextStyle(color: R.subtle))),
                  TextButton(
                    onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (_) => const SplashScreen()), (_) => false),
                    child: const Text('Sign Out', style: TextStyle(color: R.darkPink, fontWeight: FontWeight.w700))),
                ],
              ))),
        ]),
        const SizedBox(height: 100),
      ]),
    ),
  );
}

class _EditNameDialog extends StatefulWidget {
  @override
  State<_EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends State<_EditNameDialog> {
  late final _ctrl = TextEditingController(text: appState.userName);
  @override void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: R.cardBg,
    title: const Text('Edit Profile', style: R.title),
    content: TextField(controller: _ctrl, style: R.body,
        decoration: const InputDecoration(hintText: 'Your name', hintStyle: R.caption)),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context),
          child: const Text('Cancel', style: TextStyle(color: R.subtle))),
      TextButton(
        onPressed: () {
          if (_ctrl.text.trim().isNotEmpty) appState.setUserName(_ctrl.text.trim());
          Navigator.pop(context);
        },
        child: const Text('Save', style: TextStyle(color: R.magenta, fontWeight: FontWeight.w700))),
    ],
  );
}
