import 'dart:math';
import 'package:flutter/material.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeIn;
  late Animation<double> _scaleIn;
  late Animation<double> _slideUp;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 2500),
      vsync: this,
    );
    _fadeIn = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.4, curve: Curves.easeIn)),
    );
    _scaleIn = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.5, curve: Curves.elasticOut)),
    );
    _slideUp = Tween<double>(begin: 60, end: 0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.3, 0.7, curve: Curves.easeOutCubic)),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFFF8F0),
              Color(0xFFFEF5EC),
              Color(0xFFF3E8FF),
              Color(0xFFFFF5F5),
            ],
          ),
        ),
        child: Stack(
          children: [
            const _WarmBubbleLayer(),
            const _WarmParticleLayer(),
            Center(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return Opacity(
                    opacity: _fadeIn.value,
                    child: Transform.scale(scale: _scaleIn.value, child: child),
                  );
                },
                child: const SizedBox(width: 260, height: 260, child: _WarmGlobeWithConnections()),
              ),
            ),
            Positioned(
              bottom: 100, left: 0, right: 0,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return Opacity(
                    opacity: _fadeIn.value,
                    child: Transform.translate(offset: Offset(0, _slideUp.value), child: child),
                  );
                },
                child: const _BrandSection(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ========== 品牌区域 ==========
class _BrandSection extends StatelessWidget {
  const _BrandSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Color(0xFF7B61FF), Color(0xFF9B7FFF), Color(0xFFFF7EB3)],
          ).createShader(bounds),
          child: const Text('GoTalk', textAlign: TextAlign.center,
            style: TextStyle(fontSize: 48, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 6),
          ),
        ),
        const SizedBox(height: 4),
        Container(width: 120, height: 3,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(2),
            gradient: const LinearGradient(colors: [Color(0xFF7B61FF), Color(0xFFFFB74D)]),
          ),
        ),
        const SizedBox(height: 20),
        const Text('🌍 连接世界 · 遇见年轻 · 即刻开播', textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, color: Color(0xFF777777), letterSpacing: 2, fontWeight: FontWeight.w400),
        ),
        const SizedBox(height: 10),
        const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          _TagChip('全球交友', Color(0xFF7B61FF)),
          SizedBox(width: 12),
          _TagChip('实时直播', Color(0xFFFF7043)),
          SizedBox(width: 12),
          _TagChip('AI 匹配', Color(0xFFFFB74D)),
        ]),
      ],
    );
  }
}

class _TagChip extends StatelessWidget {
  final String text;
  final Color color;
  const _TagChip(this.text, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: color.withValues(alpha: 0.1),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Text(text, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600, letterSpacing: 1)),
    );
  }
}

// ========== 柔和光斑背景 ==========
class _WarmBubbleLayer extends StatelessWidget {
  const _WarmBubbleLayer();

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(child: CustomPaint(painter: _WarmBubblePainter()));
  }
}

class _WarmBubblePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rng = Random(42);
    final bubbles = [
      (Offset(size.width * 0.2, size.height * 0.15), 140.0, const Color(0xFFFFB74D).withValues(alpha: 0.08)),
      (Offset(size.width * 0.8, size.height * 0.3), 120.0, const Color(0xFF7B61FF).withValues(alpha: 0.06)),
      (Offset(size.width * 0.5, size.height * 0.7), 160.0, const Color(0xFFE57373).withValues(alpha: 0.06)),
      (Offset(size.width * 0.1, size.height * 0.6), 100.0, const Color(0xFF81C784).withValues(alpha: 0.05)),
      (Offset(size.width * 0.85, size.height * 0.75), 90.0, const Color(0xFF4FC3F7).withValues(alpha: 0.06)),
    ];
    for (final b in bubbles) {
      canvas.drawCircle(b.$1, b.$2, Paint()..color = b.$3..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40));
    }
    for (int i = 0; i < 20; i++) {
      canvas.drawCircle(
        Offset(rng.nextDouble() * size.width, rng.nextDouble() * size.height),
        3 + rng.nextDouble() * 4,
        Paint()..color = const Color(0xFF7B61FF).withValues(alpha: 0.04 + rng.nextDouble() * 0.06),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ========== 暖色粒子 ==========
class _WarmParticleLayer extends StatefulWidget {
  const _WarmParticleLayer();

  @override
  State<_WarmParticleLayer> createState() => _WarmParticleLayerState();
}

class _WarmParticleLayerState extends State<_WarmParticleLayer> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(duration: const Duration(seconds: 5), vsync: this)..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, _) => CustomPaint(painter: _WarmParticlePainter(_ctrl.value)),
      ),
    );
  }
}

class _WarmParticlePainter extends CustomPainter {
  final double time;
  _WarmParticlePainter(this.time);

  @override
  void paint(Canvas canvas, Size size) {
    final rng = Random(7);
    const colors = [Color(0xFF7B61FF), Color(0xFFFFB74D), Color(0xFFE57373), Color(0xFF81C784), Color(0xFF4FC3F7), Color(0xFFFFD54F)];

    for (int i = 0; i < 40; i++) {
      final baseX = rng.nextDouble() * size.width;
      final baseY = rng.nextDouble() * size.height;
      final speed = 0.2 + rng.nextDouble() * 0.4;
      final radius = 1.5 + rng.nextDouble() * 2.5;
      final color = colors[i % colors.length].withValues(alpha: 0.2 + rng.nextDouble() * 0.35);
      final y = (baseY + time * speed * 50) % size.height;
      final x = baseX + sin(time * 2 + i) * 10;
      canvas.drawCircle(Offset(x, y), radius, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant _WarmParticlePainter oldDelegate) => oldDelegate.time != time;
}

// ========== 暖色地球核心 ==========
class _WarmGlobeWithConnections extends StatefulWidget {
  const _WarmGlobeWithConnections();

  @override
  State<_WarmGlobeWithConnections> createState() => _WarmGlobeWithConnectionsState();
}

class _WarmGlobeWithConnectionsState extends State<_WarmGlobeWithConnections> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(duration: const Duration(seconds: 3), vsync: this)..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) => CustomPaint(painter: _WarmGlobePainter(_ctrl.value), size: const Size(260, 260)),
    );
  }
}

class _WarmGlobePainter extends CustomPainter {
  final double time;
  _WarmGlobePainter(this.time);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2 - 20;

    // 光环
    _glow(canvas, center, radius + 24, 8, const Color(0xFF7B61FF).withValues(alpha: 0.12));
    _glow(canvas, center, radius + 14, 4, const Color(0xFFFFB74D).withValues(alpha: 0.15));
    _glow(canvas, center, radius + 5, 2, const Color(0xFF7B61FF).withValues(alpha: 0.3));

    // 地球主体 - 暖色
    final globePaint = Paint()
      ..shader = RadialGradient(colors: const [Color(0xFFF3E8FF), Color(0xFFEDE7F6), Color(0xFFE8E0F0)])
          .createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, globePaint);
    canvas.drawCircle(center, radius, Paint()..color = const Color(0xFF7B61FF).withValues(alpha: 0.2)..style = PaintingStyle.stroke..strokeWidth = 1.5);

    // 经纬线
    final linePaint = Paint()..color = const Color(0xFF7B61FF).withValues(alpha: 0.08)..style = PaintingStyle.stroke..strokeWidth = 0.5;
    for (int i = 1; i <= 4; i++) {
      final yOffset = radius * (i - 2) / 3;
      final halfWidth = sqrt(max(0, radius * radius - yOffset * yOffset));
      canvas.drawLine(Offset(center.dx - halfWidth, center.dy + yOffset), Offset(center.dx + halfWidth, center.dy + yOffset), linePaint);
    }
    for (int i = 0; i < 6; i++) {
      final a = i * pi / 3;
      canvas.drawLine(center, Offset(center.dx + radius * cos(a), center.dy + radius * sin(a)), linePaint);
    }

    // 大陆块
    final rng = Random(123);
    final contPaint = Paint()..color = const Color(0xFF7B61FF).withValues(alpha: 0.12)..style = PaintingStyle.fill..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
    for (int c = 0; c < 5; c++) {
      final path = Path();
      final cx = center.dx + (rng.nextDouble() - 0.5) * radius * 1.2;
      final cy = center.dy + (rng.nextDouble() - 0.5) * radius * 1.2;
      final n = 6 + rng.nextInt(5);
      for (int i = 0; i < n; i++) {
        final a = 2 * pi * i / n + rng.nextDouble() * 0.5;
        final r = radius * 0.15 * (0.5 + rng.nextDouble() * 0.5);
        final px = cx + r * cos(a), py = cy + r * sin(a);
        if (sqrt(pow(px - center.dx, 2) + pow(py - center.dy, 2)) < radius - 4) {
          if (i == 0) path.moveTo(px, py); else path.lineTo(px, py);
        }
      }
      path.close();
      canvas.drawPath(path, contPaint);
    }

    // 城市节点 + 连线
    const nodeColors = [Color(0xFF7B61FF), Color(0xFFFF7043), Color(0xFFE57373), Color(0xFFFFB74D), Color(0xFF4FC3F7)];
    final rng2 = Random(456);
    final nodes = <Offset>[];
    for (int i = 0; i < 10; i++) {
      final a = rng2.nextDouble() * 2 * pi;
      final r = radius * (0.25 + rng2.nextDouble() * 0.65);
      final pos = Offset(center.dx + r * cos(a), center.dy + r * sin(a));
      nodes.add(pos);
      final col = nodeColors[i % nodeColors.length];
      canvas.drawCircle(pos, 4, Paint()..color = col);
      canvas.drawCircle(pos, 8, Paint()..color = col.withValues(alpha: 0.25)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
      final pr = 4 + sin(time * 4 + i) * 3;
      canvas.drawCircle(pos, pr + 3, Paint()..color = col.withValues(alpha: 0.12)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3));
    }

    // 连接线
    final rng3 = Random(789);
    for (int i = 0; i < nodes.length; i++) {
      for (int j = i + 1; j < nodes.length; j++) {
        if (rng3.nextDouble() < 0.4) {
          final t = (sin(time * 2 + i + j) + 1) / 2;
          canvas.drawLine(nodes[i], nodes[j], Paint()..color = const Color(0xFF7B61FF).withValues(alpha: 0.08 + t * 0.12)..strokeWidth = 0.5 + t * 0.5);
        }
      }
    }

    // 直播脉冲
    for (int i = 0; i < 3; i++) {
      final ph = (time * 0.7 + i / 3) % 1.0;
      canvas.drawCircle(center, radius + ph * 40, Paint()..color = const Color(0xFFFF7043).withValues(alpha: (1 - ph) * 0.2)..style = PaintingStyle.stroke..strokeWidth = 2 * (1 - ph));
    }
    for (int i = 0; i < 2; i++) {
      final ph = ((time * 0.6 + 0.5 + i / 2) % 1.0);
      canvas.drawCircle(center, radius + ph * 50, Paint()..color = const Color(0xFF7B61FF).withValues(alpha: (1 - ph) * 0.15)..style = PaintingStyle.stroke..strokeWidth = 1.5 * (1 - ph));
    }

    // 播放按钮
    canvas.drawCircle(center, 18, Paint()..color = const Color(0xFF7B61FF).withValues(alpha: 0.12));
    canvas.drawCircle(center, 18, Paint()..color = const Color(0xFF7B61FF).withValues(alpha: 0.45)..style = PaintingStyle.stroke..strokeWidth = 1.5);
    final playPath = Path()..moveTo(center.dx - 6, center.dy - 9)..lineTo(center.dx - 6, center.dy + 9)..lineTo(center.dx + 9, center.dy)..close();
    canvas.drawPath(playPath, Paint()..color = const Color(0xFF7B61FF));

    // 轨道卫星
    for (int i = 0; i < 2; i++) {
      final orbitR = radius + 32 + i * 10;
      final speed = (i == 0) ? 1.2 : -0.8;
      final a = time * speed * 2 * pi + i * pi;
      final pos = Offset(center.dx + orbitR * cos(a), center.dy + orbitR * sin(a));
      // 虚线轨道
      final dashPaint = Paint()..color = const Color(0xFF7B61FF).withValues(alpha: 0.06)..style = PaintingStyle.stroke..strokeWidth = 1;
      for (int k = 0; k < 60; k++) {
        if (k % 2 == 0) {
          canvas.drawArc(Rect.fromCircle(center: center, radius: orbitR), k * 2 * pi / 60, 2 * pi / 60 * 0.6, false, dashPaint);
        }
      }
      canvas.drawCircle(pos, 5, Paint()..color = const Color(0xFFFFB74D));
      canvas.drawCircle(pos, 8, Paint()..color = const Color(0xFFFFB74D).withValues(alpha: 0.25)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
    }
  }

  void _glow(Canvas c, Offset o, double r, double w, Color color) {
    c.drawCircle(o, r, Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = w..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
  }

  @override
  bool shouldRepaint(covariant _WarmGlobePainter oldDelegate) => oldDelegate.time != time;
}
