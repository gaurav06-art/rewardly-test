import 'package:flutter/material.dart';
import 'dart:math';

class SpinScreen extends StatefulWidget {
  const SpinScreen({super.key});
  @override
  State<SpinScreen> createState() => _SpinScreenState();
}

class _SpinScreenState extends State<SpinScreen> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  double _rotation = 0;
  bool _spinning = false;
  final Random _rnd = Random();

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200));
    _ctrl.addListener(() {
      setState(() {
        _rotation = _ctrl.value * 2 * pi;
      });
    });
    _ctrl.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _onSpinComplete();
      }
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _startSpin() {
    if (_spinning) return;
    setState(() => _spinning = true);
    final turns = 2 + _rnd.nextInt(5);
    // use staged rotation for nicer feel
    _performFancySpin(turns);
  }

  Future<void> _performFancySpin(int turns) async {
    final stages = [
      700, // fast
      700, // medium
      800, // slow
    ];
    double accumulated = 0.0;
    for (var i = 0; i < stages.length; i++) {
      final stageTurns = (turns / stages.length) + (i == 0 ? 1.0 : 0.0);
      final ms = stages[i];
      final target = accumulated + stageTurns * 2 * pi + (_rnd.nextDouble() * 0.8 - 0.4);
      final controller = AnimationController(vsync: this, duration: Duration(milliseconds: ms));
      final animation = Tween<double>(begin: accumulated, end: target).animate(CurvedAnimation(parent: controller, curve: Curves.decelerate));
      animation.addListener(() {
        setState(() {
          _rotation = animation.value;
        });
      });
      await controller.forward();
      accumulated = target;
      controller.dispose();
    }
    setState(() {
      _rotation = accumulated % (2 * pi);
      _spinning = false;
    });
    _onSpinComplete();
  }

  void _onSpinComplete() {
    final sector = ((_rotation % (2 * pi)) / (2 * pi) * 8).floor();
    final rewards = [
      "5% OFF",
      "Free Coffee",
      "₹50 OFF",
      "10% OFF",
      "Free Dessert",
      "₹100 OFF",
      "Buy 1 Get 1",
      "Try Again"
    ];
    final result = rewards[sector % rewards.length];
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("You Won!"),
        content: Text(result),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text("Close")),
          TextButton(onPressed: () {
            Navigator.of(context).pop();
            Navigator.pushNamed(context, "/rewards");
          }, child: const Text("View Rewards")),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wheel = Container(
      width: 300,
      height: 300,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const SweepGradient(
          colors: [
            Color(0xFFFFC107),
            Color(0xFF4CAF50),
            Color(0xFF2196F3),
            Color(0xFFE91E63),
            Color(0xFF9C27B0),
            Color(0xFFFF9800),
          ],
        ),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.18), blurRadius: 12, offset: const Offset(0, 6))],
      ),
      child: Center(
        child: Container(
          width: 140,
          height: 140,
          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
          child: const Center(child: Text("SPIN", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: const Text("Spin & Win")),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
                  Center(
            child: Transform.rotate(
              angle: _rotation,
              alignment: Alignment.center,
              child: wheel,
            ),
          ),

          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _spinning ? null : _startSpin,
            child: Text(_spinning ? "Spinning..." : "Spin"),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Back"),
          ),
        ],
      ),
    );
  }
}