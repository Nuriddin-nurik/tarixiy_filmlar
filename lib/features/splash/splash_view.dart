import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:media_kit/media_kit.dart';

import '../../core/network/connectivity_watcher.dart';
import '../../core/theme/app_colors.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  static String nextRoute = '/auth';

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> with SingleTickerProviderStateMixin {
  static const _emblemW = 326.0;
  static const _dividerW = 32.0;
  static const _titleW = 738.0;
  static const _partH = 302.0;

  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 3300));
  Player? _player;
  bool _leaving = false;

  late final Animation<double> _emblemIn = CurvedAnimation(parent: _c, curve: const Interval(0.0, 0.2, curve: Curves.easeOutBack));
  late final Animation<double> _emblemFade = CurvedAnimation(parent: _c, curve: const Interval(0.0, 0.1, curve: Curves.easeOut));
  late final Animation<double> _burst = CurvedAnimation(parent: _c, curve: const Interval(0.0, 0.35, curve: Curves.easeOutCubic));
  late final Animation<double> _divider = CurvedAnimation(parent: _c, curve: const Interval(0.13, 0.27, curve: Curves.easeOutCubic));
  late final Animation<double> _title = CurvedAnimation(parent: _c, curve: const Interval(0.17, 0.44, curve: Curves.easeInOutCubic));
  late final Animation<double> _shine = CurvedAnimation(parent: _c, curve: const Interval(0.41, 0.62, curve: Curves.easeInOut));
  late final Animation<double> _sparkle = CurvedAnimation(parent: _c, curve: const Interval(0.41, 0.8, curve: Curves.linear));
  late final Animation<double> _out = CurvedAnimation(parent: _c, curve: const Interval(0.86, 1.0, curve: Curves.easeIn));

  @override
  void initState() {
    super.initState();
    _c.addStatusListener((s) {
      if (s == AnimationStatus.completed) _finish();
    });
    _start();
  }

  Future<void> _start() async {
    try {
      final p = Player();
      _player = p;
      await p.setVolume(100);
      await p.open(Media('asset:///assets/sounds/intro.wav'), play: false).timeout(const Duration(milliseconds: 700));
      if (!mounted) return;
      unawaited(p.play());
    } catch (_) {}
    if (mounted) _c.forward();
  }

  Future<void> _finish() async {
    if (_leaving) return;
    _leaving = true;
    Get.offAllNamed(SplashView.nextRoute);
    if (await ConnectivityWatcher.checkOffline()) ConnectivityWatcher.openDownloads();
  }

  void _skip() {
    if (_c.value < 0.86) _c.forward(from: 0.86);
  }

  @override
  void dispose() {
    _c.dispose();
    final p = _player;
    if (p != null) {
      Future.delayed(const Duration(milliseconds: 600), p.dispose);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final logoW = math.min(size.width * 0.86, 520.0);
    final s = logoW / (_emblemW + _dividerW + _titleW);
    final logoH = _partH * s;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _skip,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final out = _out.value;
            return Opacity(
              opacity: 1 - out,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CustomPaint(painter: _DustPainter(_c.value)),
                  Center(
                    child: Transform.scale(
                      scale: 1 + 0.05 * out,
                      child: SizedBox(
                        width: logoW,
                        height: logoH,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Positioned(
                              left: _emblemW * s / 2 - logoH * 1.4,
                              top: logoH / 2 - logoH * 1.4,
                              width: logoH * 2.8,
                              height: logoH * 2.8,
                              child: _glow(),
                            ),
                            _shineMask(
                              Row(
                                children: [
                                  _emblem(_emblemW * s, logoH),
                                  _dividerPart(_dividerW * s, logoH),
                                  _titlePart(_titleW * s, logoH),
                                ],
                              ),
                            ),
                            Positioned.fill(child: CustomPaint(painter: _SparklePainter(_sparkle.value))),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _glow() {
    final b = _burst.value;
    final pulse = 0.5 + 0.5 * math.sin(_c.value * math.pi * 4);
    final intensity = (b < 1 ? (1 - b) * 0.9 : 0.0) + 0.22 + 0.08 * pulse * b;
    return Transform.scale(
      scale: 0.3 + 0.7 * b,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              AppColors.gold.withValues(alpha: (intensity * 0.55).clamp(0.0, 1.0)),
              AppColors.gold.withValues(alpha: (intensity * 0.18).clamp(0.0, 1.0)),
              AppColors.gold.withValues(alpha: 0),
            ],
            stops: const [0.0, 0.35, 1.0],
          ),
        ),
      ),
    );
  }

  Widget _emblem(double w, double h) {
    return Opacity(
      opacity: _emblemFade.value,
      child: Transform.scale(
        scale: 0.55 + 0.45 * _emblemIn.value,
        child: Image.asset('assets/splash/emblem.png', width: w, height: h, fit: BoxFit.fill),
      ),
    );
  }

  Widget _dividerPart(double w, double h) {
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.diagonal3Values(1, _divider.value, 1),
      child: Opacity(
        opacity: _divider.value,
        child: Image.asset('assets/splash/divider.png', width: w, height: h, fit: BoxFit.fill),
      ),
    );
  }

  Widget _titlePart(double w, double h) {
    final t = _title.value;
    return Transform.translate(
      offset: Offset(-w * 0.04 * (1 - t), 0),
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (rect) {
          final edge = -0.15 + 1.3 * t;
          return LinearGradient(
            colors: const [Colors.white, Colors.white, Colors.transparent],
            stops: [0.0, edge.clamp(0.0, 1.0), (edge + 0.15).clamp(0.0, 1.0)],
          ).createShader(rect);
        },
        child: Image.asset('assets/splash/title.png', width: w, height: h, fit: BoxFit.fill),
      ),
    );
  }

  Widget _shineMask(Widget child) {
    final v = _shine.value;
    if (v <= 0 || v >= 1) return child;
    return ShaderMask(
      blendMode: BlendMode.srcATop,
      shaderCallback: (rect) {
        final x = -0.4 + 1.8 * v;
        return LinearGradient(
          begin: const Alignment(-1, -0.6),
          end: const Alignment(1, 0.6),
          colors: [
            Colors.white.withValues(alpha: 0),
            const Color(0xFFFFF4D2).withValues(alpha: 0.85),
            Colors.white.withValues(alpha: 0),
          ],
          stops: [(x - 0.12).clamp(0.0, 1.0), x.clamp(0.0, 1.0), (x + 0.12).clamp(0.0, 1.0)],
        ).createShader(rect);
      },
      child: child,
    );
  }
}

class _DustPainter extends CustomPainter {
  _DustPainter(this.t);

  final double t;
  static final _seeds = List.generate(46, (i) {
    final r = math.Random(i * 7919 + 13);
    return [r.nextDouble(), r.nextDouble(), r.nextDouble(), r.nextDouble()];
  });

  @override
  void paint(Canvas canvas, Size size) {
    final fadeIn = (t / 0.25).clamp(0.0, 1.0);
    final paint = Paint();
    for (final s in _seeds) {
      final speed = 0.08 + 0.14 * s[2];
      final y = ((s[1] - t * speed) % 1.0) * size.height;
      final x = s[0] * size.width + math.sin((t * 2 + s[3]) * math.pi * 2) * 8;
      final r = 0.6 + 1.8 * s[3];
      final a = (0.12 + 0.35 * s[2]) * fadeIn * (0.6 + 0.4 * math.sin((t * 3 + s[0]) * math.pi * 2));
      paint
        ..color = AppColors.gold.withValues(alpha: a.clamp(0.0, 1.0))
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r);
      canvas.drawCircle(Offset(x, y), r, paint);
    }
  }

  @override
  bool shouldRepaint(_DustPainter old) => old.t != t;
}

class _SparklePainter extends CustomPainter {
  _SparklePainter(this.t);

  final double t;
  static final _stars = List.generate(14, (i) {
    final r = math.Random(i * 104729 + 3);
    return [r.nextDouble(), r.nextDouble(), r.nextDouble() * 0.6, 0.5 + r.nextDouble() * 0.5];
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final paint = Paint()..color = const Color(0xFFFFF1C4);
    for (final s in _stars) {
      final local = ((t - s[2]) / 0.4).clamp(0.0, 1.0);
      if (local <= 0 || local >= 1) continue;
      final a = math.sin(local * math.pi);
      final len = size.height * 0.09 * s[3] * a;
      final c = Offset(s[0] * size.width, s[1] * size.height);
      paint.color = const Color(0xFFFFF1C4).withValues(alpha: a);
      final path = Path()
        ..moveTo(c.dx, c.dy - len)
        ..quadraticBezierTo(c.dx, c.dy, c.dx + len, c.dy)
        ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + len)
        ..quadraticBezierTo(c.dx, c.dy, c.dx - len, c.dy)
        ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - len)
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_SparklePainter old) => old.t != t;
}
