import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../data/brands_data.dart';

class BrandLogo extends StatefulWidget {
  const BrandLogo({super.key, required this.brandId, this.size = 48});
  final String brandId;
  final double size;
  @override State<BrandLogo> createState() => _BrandLogoState();
}

class _BrandLogoState extends State<BrandLogo> with SingleTickerProviderStateMixin {
  late final AnimationController _shimmer = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() { _shimmer.dispose(); super.dispose(); }

  Widget _brandShimmer(Color? brandColor) => AnimatedBuilder(
    animation: _shimmer,
    builder: (_, _) => Container(
      width: widget.size, height: widget.size,
      decoration: BoxDecoration(
        color: Color.lerp(
          (brandColor ?? const Color(0xFFB400FF)).withValues(alpha: 0.15),
          (brandColor ?? const Color(0xFF6A00FF)).withValues(alpha: 0.40),
          _shimmer.value,
        ),
        borderRadius: BorderRadius.circular(R.radiusSm),
      ),
    ),
  );

  Widget _styledFallback(BLS bls) {
    return Container(
      width: widget.size, height: widget.size,
      decoration: BoxDecoration(color: bls.bg, borderRadius: BorderRadius.circular(R.radiusSm)),
      alignment: Alignment.center,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Text(bls.label, style: bls.style),
        ),
      ),
    );
  }

  Widget _fallback() {
    final initial = widget.brandId.isNotEmpty ? widget.brandId[0].toUpperCase() : '?';
    return Container(
      width: widget.size, height: widget.size,
      decoration: BoxDecoration(gradient: R.brandGradient, borderRadius: BorderRadius.circular(R.radiusSm)),
      alignment: Alignment.center,
      child: Text(initial,
        style: TextStyle(color: Colors.white, fontSize: widget.size * 0.42, fontWeight: FontWeight.w900)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final url = kLogoUrls[widget.brandId];
    final bls = kBLS[widget.brandId];
    if (url == null) return bls != null ? _styledFallback(bls) : _fallback();
    return Container(
      width: widget.size, height: widget.size,
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
      padding: const EdgeInsets.all(4),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          url,
          width: widget.size, height: widget.size,
          fit: BoxFit.contain,
          headers: const {
            'User-Agent': 'Mozilla/5.0 (Linux; Android 10) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36',
            'Accept': 'image/png,image/webp,image/*,*/*;q=0.8',
          },
          errorBuilder: (context, error, stack) => bls != null ? _styledFallback(bls) : _fallback(),
          loadingBuilder: (_, child, prog) => prog == null ? child : _brandShimmer(bls?.bg),
        ),
      ),
    );
  }
}
