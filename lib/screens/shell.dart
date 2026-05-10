import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../state/app_state_instance.dart';
import '../widgets/press_btn.dart';
import 'home_screen.dart';
import 'offers_screen.dart';
import 'profile_screen.dart';
import 'spin_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _idx = 0;

  static const _pages = <Widget>[
    HomeScreen(),
    OffersScreen(),
    SizedBox.shrink(), // Spin opens as full-screen push
    ProfileScreen(),
  ];

  void _onTap(BuildContext context, int i) {
    if (i == 2) {
      Navigator.of(context).push(
        MaterialPageRoute(fullscreenDialog: true, builder: (_) => const SpinScreen()),
      );
      return;
    }
    setState(() => _idx = i);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: R.surface,
    body: IndexedStack(index: _idx, children: _pages),
    bottomNavigationBar: ListenableBuilder(
      listenable: appState,
      builder: (context, _) => BottomNav(
        currentIndex: _idx,
        onTap: (i) => _onTap(context, i),
        hasExpiringReward: appState.activeRewards.any(
            (r) => r.timeLeft.inHours < 24 && r.timeLeft.inSeconds > 0),
        spinReady: appState.canSpin,
      ),
    ),
  );
}

class BottomNav extends StatelessWidget {
  const BottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.hasExpiringReward = false,
    this.spinReady = false,
  });
  final int currentIndex;
  final void Function(int) onTap;
  final bool hasExpiringReward;
  final bool spinReady;

  static const _activeIcons = [
    Icons.home_rounded,
    Icons.local_offer_rounded,
    Icons.casino_rounded,
    Icons.person_rounded,
  ];
  static const _idleIcons = [
    Icons.home_outlined,
    Icons.local_offer_outlined,
    Icons.casino_outlined,
    Icons.person_outline_rounded,
  ];
  static const _labels = ['Home', 'Offers', 'Spin', 'Profile'];

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    return Container(
      height: 64 + bottom,
      padding: EdgeInsets.only(bottom: bottom),
      decoration: const BoxDecoration(
        color: Color(0xFF1A0A2E),
        border: Border(top: BorderSide(color: Color(0xFF2E1A4E), width: 1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(
          _labels.length,
          (i) => _NI(
            icon: currentIndex == i ? _activeIcons[i] : _idleIcons[i],
            label: _labels[i],
            active: currentIndex == i,
            onTap: () => onTap(i),
            dotColor: i == 1 && hasExpiringReward
                ? const Color(0xFFFF4444)
                : (i == 2 && spinReady ? const Color(0xFFFFD700) : null),
          ),
        ),
      ),
    );
  }
}

class _NI extends StatelessWidget {
  const _NI({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
    this.dotColor,
  });
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  final Color? dotColor;

  @override
  Widget build(BuildContext context) => PressBtn(
    onTap: onTap,
    child: SizedBox(
      width: 72,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(clipBehavior: Clip.none, children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                gradient: active ? R.brandGradient : null,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(icon, color: Colors.white, size: 22),
            ),
            if (dotColor != null)
              Positioned(top: 2, right: 2, child: Container(
                width: 8, height: 8,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFF1A0A2E), width: 1.5)),
              )),
          ]),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: active ? FontWeight.w700 : FontWeight.w400,
              color: active ? Colors.white : R.subtle,
            ),
          ),
        ],
      ),
    ),
  );
}
