import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PressBtn extends StatefulWidget {
  const PressBtn({
    super.key,
    required this.child,
    this.onTap,
    this.scaleTo = 0.94,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scaleTo;

  @override
  State<PressBtn> createState() => _PressBtnState();
}

class _PressBtnState extends State<PressBtn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 110),
  );
  late final Animation<double> _scale = Tween<double>(
    begin: 1.0,
    end: widget.scaleTo,
  ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _down(TapDownDetails _) {
    if (widget.onTap == null) return;
    _ctrl.forward();
    HapticFeedback.lightImpact();
  }

  void _up(TapUpDetails _) {
    _ctrl.reverse();
    widget.onTap?.call();
  }

  void _cancel() => _ctrl.reverse();

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTapDown: _down,
        onTapUp: _up,
        onTapCancel: _cancel,
        child: AnimatedBuilder(
          animation: _scale,
          builder: (_, child) =>
              Transform.scale(scale: _scale.value, child: child),
          child: widget.child,
        ),
      );
}
