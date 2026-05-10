import 'dart:math';
import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../services/firebase_service.dart';
import '../state/app_state_instance.dart';
import '../widgets/press_btn.dart';
import '../widgets/wheel_painter.dart';
import 'shell.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _logoCtrl = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 1100),
  );
  late final Animation<double> _fade =
      CurvedAnimation(parent: _logoCtrl, curve: Curves.easeOut);
  late final Animation<double> _scale = Tween<double>(begin: 0.55, end: 1.0)
      .animate(CurvedAnimation(parent: _logoCtrl, curve: Curves.elasticOut));
  late final Animation<Offset> _slide =
      Tween<Offset>(begin: const Offset(0, 0.4), end: Offset.zero)
          .animate(CurvedAnimation(parent: _logoCtrl, curve: Curves.easeOutCubic));
  int _step = 0;
  bool _signingIn = false;

  @override
  void initState() {
    super.initState();
    _logoCtrl.forward().then((_) {
      Future.delayed(const Duration(milliseconds: 900), () {
        if (!mounted) return;
        if (appState.uid != null) {
          Navigator.of(context).pushReplacement(PageRouteBuilder(
            pageBuilder: (_, _, _) => const MainShell(),
            transitionsBuilder: (_, anim, _, child) => FadeTransition(opacity: anim, child: child),
            transitionDuration: const Duration(milliseconds: 400),
          ));
        } else {
          setState(() => _step = 1);
        }
      });
    });
  }

  @override
  void dispose() { _logoCtrl.dispose(); super.dispose(); }

  Future<void> _signInGoogle() async {
    if (_signingIn) return;
    setState(() => _signingIn = true);
    try {
      final result = await FirebaseService.instance.signInWithGoogle();
      if (!mounted) return;
      if (result != null) {
        final rewards = await FirebaseService.instance.loadRewards(result.uid);
        if (!mounted) return;
        appState.setFirebaseUser(
          uid: result.uid,
          name: result.name,
          email: result.email,
          photoUrl: result.photoUrl,
          coins: result.coins,
          lastSpinTime: result.lastSpinTime,
          rewards: rewards,
        );
        appState.setUserName(result.name ?? result.email?.split('@')[0] ?? 'User');
        appState.setUserEmail(result.email ?? '');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Sign-in cancelled or failed. Continuing as guest.'),
          backgroundColor: Color(0xFF221A3A),
        ));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('No internet — continuing as guest.'),
          backgroundColor: Color(0xFF221A3A),
        ));
      }
    }
    if (!mounted) return;
    setState(() => _signingIn = false);
    await _enter();
  }

  Future<void> _enter() async {
    final granted = await showDialog<bool>(
      context: context, barrierDismissible: false,
      builder: (_) => const _LocationPermissionDialog(),
    );
    if (!mounted) return;
    appState.setLocationGranted(granted ?? false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(granted == true
          ? 'Finding stores near you'
          : 'You can enable location later in Settings'),
      backgroundColor: const Color(0xFF221A3A),
    ));
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      pageBuilder: (_, _, _) => const MainShell(),
      transitionsBuilder: (_, anim, _, child) => FadeTransition(opacity: anim, child: child),
      transitionDuration: const Duration(milliseconds: 400),
    ));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFE8344E), Color(0xFF5A1FAA)],
          begin: Alignment.topCenter, end: Alignment.bottomCenter,
        ),
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 480),
        transitionBuilder: (child, anim) => FadeTransition(opacity: anim, child: child),
        child: switch (_step) {
          0 => _logoStep(),
          1 => _onboardPage1(),
          _ => _onboardPage2(),
        },
      ),
    ),
  );

  Widget _logoStep() => Center(
    key: const ValueKey('logo'),
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Stack(alignment: Alignment.center, children: [
        const _SplashRing(size: 168),
        FadeTransition(
          opacity: _fade,
          child: ScaleTransition(
            scale: _scale,
            child: Container(
              width: 100, height: 100,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [Color(0xFFFFD700), Color(0xFFFFA000)],
                    begin: Alignment.topLeft, end: Alignment.bottomRight),
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(
                    color: const Color(0xFFFFD700).withValues(alpha: 0.5),
                    blurRadius: 24, spreadRadius: 2)],
              ),
              alignment: Alignment.center,
              child: const Text('R',
                  style: TextStyle(color: Colors.white, fontSize: 54, fontWeight: FontWeight.w900)),
            ),
          ),
        ),
      ]),
      const SizedBox(height: 28),
      SlideTransition(
        position: _slide,
        child: FadeTransition(opacity: _fade, child: const Text('Rewardly', style: R.headline)),
      ),
      const SizedBox(height: 8),
      FadeTransition(
        opacity: _fade,
        child: const Text('Spin. Win. Repeat.',
            style: TextStyle(color: Colors.white70, fontSize: 14, letterSpacing: 0.5)),
      ),
    ]),
  );

  Widget _onboardPage1() => SafeArea(
    key: const ValueKey('ob1'),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const IdleWheel(size: 220),
        const SizedBox(height: 32),
        const Text('Spin & Win Daily',
            style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        const Text(
          'Spin the free wheel every 6 hours to win coins, discounts and exclusive rewards from 30+ brands.',
          style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.5),
          textAlign: TextAlign.center),
        const SizedBox(height: 40),
        PressBtn(
          onTap: () => setState(() => _step = 2),
          child: Container(
            width: double.infinity, height: 52,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFFFD700), Color(0xFFFFA000)]),
              borderRadius: BorderRadius.circular(R.radiusMd),
            ),
            alignment: Alignment.center,
            child: const Text('Next',
                style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w800, fontSize: 16)),
          ),
        ),
      ]),
    ),
  );

  Widget _onboardPage2() => SafeArea(
    key: const ValueKey('ob2'),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Stack(alignment: Alignment.center, children: [
          const IdleWheel(size: 220),
          Container(
            width: 220, height: 220,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [
                Colors.transparent,
                const Color(0xFF5A1FAA).withValues(alpha: 0.55),
              ]),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFFFD700), Color(0xFFFFA000)]),
              borderRadius: BorderRadius.circular(20)),
            child: const Text('PREMIUM',
                style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 1.5)),
          ),
        ]),
        const SizedBox(height: 32),
        const Text('Boost Your Wins',
            style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        const Text(
          'Unlock the Premium Wheel to build a custom reward board, spin anytime, and earn 3× coins on every spin.',
          style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.5),
          textAlign: TextAlign.center),
        const SizedBox(height: 40),
        PressBtn(
          onTap: _signingIn ? null : _signInGoogle,
          child: Container(
            width: double.infinity, height: 52,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(R.radiusMd),
              boxShadow: [BoxShadow(
                  color: Colors.black.withValues(alpha: 0.18),
                  blurRadius: 8, offset: const Offset(0, 2))],
            ),
            child: _signingIn
                ? const Center(child: SizedBox(width: 22, height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.5, color: Color(0xFF4285F4))))
                : Row(mainAxisAlignment: MainAxisAlignment.center, children: const [
                    Text('G', style: TextStyle(color: Color(0xFF4285F4), fontSize: 22, fontWeight: FontWeight.w700, fontFamily: 'serif')),
                    SizedBox(width: 10),
                    Text('Sign in with Google', style: TextStyle(color: Color(0xFF333333), fontWeight: FontWeight.w700, fontSize: 15)),
                  ]),
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: TextButton(
            onPressed: _signingIn ? null : _enter,
            child: const Text('Continue as Guest',
                style: TextStyle(color: Colors.white54, fontSize: 13)),
          ),
        ),
      ]),
    ),
  );
}

class _SplashRing extends StatefulWidget {
  const _SplashRing({this.size = 168});
  final double size;
  @override
  State<_SplashRing> createState() => _SplashRingState();
}

class _SplashRingState extends State<_SplashRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this, duration: const Duration(seconds: 3),
  )..repeat();

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _ctrl,
    builder: (_, _) => CustomPaint(
      size: Size.square(widget.size),
      painter: _RingPainter(_ctrl.value),
    ),
  );
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final center = Offset(r, r);
    const gradient = SweepGradient(
      colors: [R.darkPink, R.magenta, R.deepPurple, Colors.transparent],
      stops: [0.0, 0.38, 0.72, 1.0],
    );
    final paint = Paint()
      ..shader = gradient.createShader(Rect.fromCircle(center: center, radius: r))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(t * 2 * pi);
    canvas.translate(-center.dx, -center.dy);
    canvas.drawCircle(center, r - 4, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.t != t;
}

class _LocationPermissionDialog extends StatelessWidget {
  const _LocationPermissionDialog();
  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: Colors.transparent,
    child: Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            colors: [Color(0xFF1A1628), Color(0xFF2A1A3E)],
            begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF3D2B5E)),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 64, height: 64,
          decoration: BoxDecoration(gradient: R.brandGradient, shape: BoxShape.circle),
          child: const Icon(Icons.location_on_rounded, color: Colors.white, size: 30),
        ),
        const SizedBox(height: 16),
        const Text('Find Stores Near You', style: R.title, textAlign: TextAlign.center),
        const SizedBox(height: 10),
        const Text('Allow Rewardly to use your location to show nearby deals',
            style: R.caption, textAlign: TextAlign.center),
        const SizedBox(height: 24),
        PressBtn(
          onTap: () => Navigator.of(context).pop(true),
          child: Container(
            width: double.infinity, height: 48,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFFFD700), Color(0xFFFFA000)]),
              borderRadius: BorderRadius.circular(R.radiusMd)),
            alignment: Alignment.center,
            child: const Text('Allow',
                style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w800, fontSize: 15)),
          ),
        ),
        const SizedBox(height: 10),
        PressBtn(
          onTap: () => Navigator.of(context).pop(false),
          child: Container(
            width: double.infinity, height: 48,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white38, width: 1.5),
              borderRadius: BorderRadius.circular(R.radiusMd)),
            alignment: Alignment.center,
            child: const Text('Maybe Later',
                style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600, fontSize: 14)),
          ),
        ),
      ]),
    ),
  );
}
