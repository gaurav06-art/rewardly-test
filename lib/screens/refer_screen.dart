import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme.dart';
import '../state/app_state_instance.dart';
import '../widgets/press_btn.dart';

class ReferEarnScreen extends StatelessWidget {
  const ReferEarnScreen({super.key});

  static const _code = 'REWARDLY2025';

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: R.surface,
    appBar: AppBar(
      backgroundColor: R.surface,
      elevation: 0,
      title: const Text('Refer & Earn', style: R.title),
      leading: PressBtn(
        onTap: () => Navigator.pop(context),
        child: const Icon(Icons.arrow_back_ios_new_rounded, color: R.onSurface, size: 20),
      ),
    ),
    body: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
      child: Column(
        children: [
          const SizedBox(height: 24),
          Container(
            height: 180,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: R.brandGradient,
              borderRadius: BorderRadius.circular(R.radiusLg),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  right: 24, top: 24,
                  child: Opacity(
                    opacity: 0.15,
                    child: Container(
                      width: 100, height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 20),
                      ),
                    ),
                  ),
                ),
                const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.card_giftcard_rounded, color: Colors.white, size: 56),
                    SizedBox(height: 12),
                    Text('Give ₹500, Get ₹500',
                      style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
                    SizedBox(height: 4),
                    Text('Invite friends & earn coins together',
                      style: TextStyle(color: Colors.white70, fontSize: 13)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Container(
            decoration: R.cardDecoration,
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Text('Your referral code', style: R.caption),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  decoration: BoxDecoration(
                    color: R.surface,
                    borderRadius: BorderRadius.circular(R.radiusSm),
                    border: Border.all(color: R.magenta, width: 1.5),
                  ),
                  child: const Text(_code,
                    style: TextStyle(color: R.magenta, fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 4)),
                ),
                const SizedBox(height: 16),
                PressBtn(
                  onTap: () {
                    Clipboard.setData(const ClipboardData(text: _code));
                    HapticFeedback.lightImpact();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Code Copied!'), backgroundColor: Color(0xFF221A3A)));
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(gradient: R.brandGradient, borderRadius: BorderRadius.circular(R.radiusMd)),
                    alignment: Alignment.center,
                    child: const Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.copy_rounded, color: Colors.white, size: 18),
                      SizedBox(width: 8),
                      Text('Copy & Share', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
                    ]),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Container(
            decoration: R.cardDecoration,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('How it works', style: R.bodyBold),
                const SizedBox(height: 16),
                _step('1', 'Share your referral code with friends'),
                const SizedBox(height: 14),
                _step('2', 'Friend installs Rewardly & signs up'),
                const SizedBox(height: 14),
                _step('3', 'Both of you get 500 coins instantly!'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          ListenableBuilder(
            listenable: appState,
            builder: (_, _) => Container(
              decoration: R.cardDecoration,
              padding: const EdgeInsets.all(20),
              child: Row(children: [
                _statCol('0', 'Referrals'),
                Container(width: 1, height: 40, color: const Color(0xFF2E2450)),
                _statCol('0', 'Coins Earned'),
              ]),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _step(String num, String text) => Row(
    children: [
      Container(
        width: 30, height: 30,
        decoration: const BoxDecoration(gradient: R.brandGradient, shape: BoxShape.circle),
        alignment: Alignment.center,
        child: Text(num, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13)),
      ),
      const SizedBox(width: 14),
      Expanded(child: Text(text, style: R.body)),
    ],
  );

  Widget _statCol(String v, String l) => Expanded(
    child: Column(
      children: [
        Text(v, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
        const SizedBox(height: 2),
        Text(l, style: R.caption),
      ],
    ),
  );
}
