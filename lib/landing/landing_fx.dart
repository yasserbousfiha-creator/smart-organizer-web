import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/site_colors.dart';

/// True when the visitor asked the OS/browser to reduce motion.
bool reduceMotion(BuildContext context) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false;

/// Repeating controller that pauses itself while reduce-motion is on.
mixin _LoopingController<T extends StatefulWidget>
    on State<T>, SingleTickerProviderStateMixin<T> {
  late final AnimationController loop;
  Duration get loopDuration;
  bool get loopReverse => false;

  @override
  void initState() {
    super.initState();
    loop = AnimationController(vsync: this, duration: loopDuration);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotion(context)) {
      loop.stop();
    } else if (!loop.isAnimating) {
      loop.repeat(reverse: loopReverse);
    }
  }

  @override
  void dispose() {
    loop.dispose();
    super.dispose();
  }
}

// ── Soft colour blobs drifting over a dot grid ─────────────────
class DriftingBackground extends StatefulWidget {
  const DriftingBackground({super.key});

  @override
  State<DriftingBackground> createState() => _DriftingBackgroundState();
}

class _DriftingBackgroundState extends State<DriftingBackground>
    with SingleTickerProviderStateMixin, _LoopingController {
  @override
  Duration get loopDuration => const Duration(seconds: 16);
  @override
  bool get loopReverse => true;

  Widget _blob(Color c, double size, double alpha) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [c.withValues(alpha: alpha), c.withValues(alpha: 0)],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: Stack(
          children: [
            const Positioned.fill(
              child: RepaintBoundary(
                child: CustomPaint(painter: _DotGridPainter()),
              ),
            ),
            AnimatedBuilder(
              animation: loop,
              builder: (context, _) {
                final t = Curves.easeInOut.transform(loop.value);
                return Stack(
                  children: [
                    Positioned(
                      top: -220 + 30 * t,
                      right: -160 + 50 * t,
                      child: _blob(SiteColors.blobTeal, 720, 0.55),
                    ),
                    Positioned(
                      top: 360 - 40 * t,
                      left: -220 + 60 * t,
                      child: _blob(SiteColors.blobViolet, 620, 0.45),
                    ),
                    Positioned(
                      top: 1500 + 50 * t,
                      right: 80 - 60 * t,
                      child: _blob(SiteColors.blobPeach, 560, 0.5),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _DotGridPainter extends CustomPainter {
  const _DotGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = SiteColors.ink.withValues(alpha: 0.08);
    const step = 26.0;
    for (double y = step / 2; y < size.height; y += step) {
      for (double x = step / 2; x < size.width; x += step) {
        canvas.drawCircle(Offset(x, y), 1, p);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ── Headline word that rotates (مهامك ← صلاتك ← …) ──────────────
class RotatingWords extends StatefulWidget {
  final List<String> words;
  final List<Color> colors;
  final TextStyle style;
  const RotatingWords({
    super.key,
    required this.words,
    required this.colors,
    required this.style,
  });

  @override
  State<RotatingWords> createState() => _RotatingWordsState();
}

class _RotatingWordsState extends State<RotatingWords> {
  int _i = 0;
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _timer?.cancel();
    if (!reduceMotion(context)) {
      _timer = Timer.periodic(const Duration(milliseconds: 2400), (_) {
        if (mounted) setState(() => _i = (_i + 1) % widget.words.length);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final i = _i % widget.words.length;
    return ClipRect(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 550),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        layoutBuilder: (current, previous) => Stack(
          alignment: AlignmentDirectional.centerStart,
          children: [...previous, ?current],
        ),
        transitionBuilder: (child, anim) {
          final incoming = child.key == ValueKey(i);
          final offset = Tween<Offset>(
            begin: Offset(0, incoming ? 1 : -1),
            end: Offset.zero,
          ).animate(anim);
          return SlideTransition(
            position: offset,
            child: FadeTransition(opacity: anim, child: child),
          );
        },
        child: Text(
          widget.words[i],
          key: ValueKey(i),
          style: widget.style.copyWith(
            color: widget.colors[i % widget.colors.length],
          ),
        ),
      ),
    );
  }
}

// ── Terminal line that types itself ─────────────────────────────
class TypingTerminal extends StatefulWidget {
  final String command;
  const TypingTerminal({super.key, required this.command});

  @override
  State<TypingTerminal> createState() => _TypingTerminalState();
}

class _TypingTerminalState extends State<TypingTerminal> {
  int _shown = 0;
  bool _caret = true;
  Timer? _typer;
  Timer? _blink;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _typer?.cancel();
    _blink?.cancel();
    if (reduceMotion(context)) {
      _shown = widget.command.length;
      return;
    }
    _typer = Timer.periodic(const Duration(milliseconds: 70), (t) {
      if (!mounted) return;
      if (_shown >= widget.command.length) {
        // Pause on the full line, then type it again.
        if (t.tick % 60 == 0) setState(() => _shown = 0);
        return;
      }
      setState(() => _shown++);
    });
    _blink = Timer.periodic(const Duration(milliseconds: 450), (_) {
      if (mounted) setState(() => _caret = !_caret);
    });
  }

  @override
  void dispose() {
    _typer?.cancel();
    _blink?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: SiteColors.ink,
          borderRadius: BorderRadius.circular(14),
          boxShadow: SiteColors.cardShadow(0.18),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('\$ ',
                style: TextStyle(
                    color: Color(0xFF7DD3FC),
                    fontWeight: FontWeight.w700,
                    fontSize: 14)),
            Flexible(
              child: Text(
                widget.command.substring(0, _shown),
                maxLines: 1,
                overflow: TextOverflow.clip,
                style: const TextStyle(
                  color: Color(0xFFA5F3FC),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.3,
                ),
              ),
            ),
            Container(
              width: 2,
              height: 17,
              margin: const EdgeInsets.only(left: 2),
              color: _caret ? const Color(0xFFA5F3FC) : Colors.transparent,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Gentle up/down float ────────────────────────────────────────
class Floating extends StatefulWidget {
  final Widget child;
  final double amplitude;
  final Duration period;
  final double phase; // 0..1
  const Floating({
    super.key,
    required this.child,
    this.amplitude = 12,
    this.period = const Duration(seconds: 6),
    this.phase = 0,
  });

  @override
  State<Floating> createState() => _FloatingState();
}

class _FloatingState extends State<Floating>
    with SingleTickerProviderStateMixin, _LoopingController {
  @override
  Duration get loopDuration => widget.period;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: loop,
      builder: (context, child) {
        final v = math.sin((loop.value + widget.phase) * 2 * math.pi);
        return Transform.translate(
          offset: Offset(0, -widget.amplitude * (v + 1) / 2),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

// ── Slowly spinning child (dashed ring, gradient border…) ──────
class Spinning extends StatefulWidget {
  final Widget child;
  final Duration period;
  const Spinning({super.key, required this.child, required this.period});

  @override
  State<Spinning> createState() => _SpinningState();
}

class _SpinningState extends State<Spinning>
    with SingleTickerProviderStateMixin, _LoopingController {
  @override
  Duration get loopDuration => widget.period;

  @override
  Widget build(BuildContext context) =>
      RotationTransition(turns: loop, child: widget.child);
}

class DashedRingPainter extends CustomPainter {
  final Color color;
  const DashedRingPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final r = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: size.shortestSide / 2 - 1,
    );
    const n = 48;
    const step = 2 * math.pi / n;
    for (var i = 0; i < n; i++) {
      canvas.drawArc(r, i * step, step * 0.5, false, paint);
    }
  }

  @override
  bool shouldRepaint(DashedRingPainter old) => old.color != color;
}

/// Rounded card whose border is a rotating colour wheel.
class SpinningGradientFrame extends StatelessWidget {
  final double size;
  final double radius;
  final double border;
  final Widget child;
  const SpinningGradientFrame({
    super.key,
    required this.size,
    required this.child,
    this.radius = 34,
    this.border = 8,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Stack(
          alignment: Alignment.center,
          children: [
            OverflowBox(
              maxWidth: size * 1.5,
              maxHeight: size * 1.5,
              child: Spinning(
                period: const Duration(seconds: 6),
                child: Container(
                  width: size * 1.5,
                  height: size * 1.5,
                  decoration: const BoxDecoration(
                    gradient: SweepGradient(colors: [
                      SiteColors.teal,
                      SiteColors.violet,
                      Color(0xFFFF8A65),
                      SiteColors.live,
                      SiteColors.teal,
                    ]),
                  ),
                ),
              ),
            ),
            Container(
              width: size - border * 2,
              height: size - border * 2,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(radius - border / 1.5),
              ),
              alignment: Alignment.center,
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Live green dot with an expanding ring ──────────────────────
class PulseDot extends StatefulWidget {
  final Color color;
  const PulseDot({super.key, this.color = SiteColors.live});

  @override
  State<PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<PulseDot>
    with SingleTickerProviderStateMixin, _LoopingController {
  @override
  Duration get loopDuration => const Duration(milliseconds: 1600);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: loop,
      builder: (context, _) => Container(
        width: 9,
        height: 9,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: widget.color,
          boxShadow: [
            BoxShadow(
              color: widget.color.withValues(alpha: 0.5 * (1 - loop.value)),
              spreadRadius: 10 * loop.value,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Endless horizontal ticker ──────────────────────────────────
class Marquee extends StatefulWidget {
  final List<Widget> children;
  final double gap;
  final double speed; // logical px per second
  const Marquee({
    super.key,
    required this.children,
    this.gap = 48,
    this.speed = 60,
  });

  @override
  State<Marquee> createState() => _MarqueeState();
}

class _MarqueeState extends State<Marquee>
    with SingleTickerProviderStateMixin, _LoopingController {
  final _rowKey = GlobalKey();
  double _rowWidth = 0;

  @override
  Duration get loopDuration => const Duration(seconds: 1);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  void _measure() {
    final box = _rowKey.currentContext?.findRenderObject() as RenderBox?;
    if (box != null && mounted) setState(() => _rowWidth = box.size.width);
  }

  Widget _row({Key? key}) => Row(
        key: key,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final c in widget.children) ...[
            c,
            SizedBox(width: widget.gap),
          ],
        ],
      );

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: AnimatedBuilder(
        animation: loop,
        builder: (context, child) {
          final ms = loop.lastElapsedDuration?.inMilliseconds ?? 0;
          final shift = _rowWidth == 0
              ? 0.0
              : (ms / 1000 * widget.speed) % _rowWidth;
          return OverflowBox(
            alignment: AlignmentDirectional.centerStart,
            maxWidth: double.infinity,
            child: Transform.translate(
              offset: Offset(
                Directionality.of(context) == TextDirection.rtl ? shift : -shift,
                0,
              ),
              child: child,
            ),
          );
        },
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [_row(key: _rowKey), _row(), _row()],
        ),
      ),
    );
  }
}

// ── Cards rise and glow on mouse hover ─────────────────────────
class HoverLift extends StatefulWidget {
  final Widget Function(bool hover) builder;
  final VoidCallback? onTap;
  const HoverLift({super.key, required this.builder, this.onTap});

  @override
  State<HoverLift> createState() => _HoverLiftState();
}

class _HoverLiftState extends State<HoverLift> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor:
          widget.onTap != null ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          transform: Matrix4.translationValues(0, _hover ? -6 : 0, 0),
          child: widget.builder(_hover),
        ),
      ),
    );
  }
}

// ── Fade + rise the first time a section scrolls into view ─────
class RevealOnScroll extends StatefulWidget {
  final Widget child;
  final double triggerOffset;
  final Duration delay;
  const RevealOnScroll({
    super.key,
    required this.child,
    this.triggerOffset = 80,
    this.delay = Duration.zero,
  });

  @override
  State<RevealOnScroll> createState() => _RevealOnScrollState();
}

class _RevealOnScrollState extends State<RevealOnScroll> {
  bool _visible = false;
  ScrollPosition? _position;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotion(context)) {
      _visible = true;
      return;
    }
    final p = Scrollable.maybeOf(context)?.position;
    if (p != _position) {
      _position?.removeListener(_check);
      _position = p;
      _position?.addListener(_check);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  void _check() {
    if (_visible || !mounted) return;
    final ro = context.findRenderObject();
    if (ro is! RenderBox || !ro.attached) return;
    final dy = ro.localToGlobal(Offset.zero).dy;
    if (dy < MediaQuery.of(context).size.height - widget.triggerOffset) {
      _position?.removeListener(_check);
      Future.delayed(widget.delay, () {
        if (mounted) setState(() => _visible = true);
      });
    }
  }

  @override
  void dispose() {
    _position?.removeListener(_check);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: _visible ? 1 : 0,
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOut,
      child: AnimatedSlide(
        offset: _visible ? Offset.zero : const Offset(0, 0.06),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}
