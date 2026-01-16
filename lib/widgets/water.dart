import 'dart:math' as math;

import 'package:aquatrack/widgets/app_colors.dart';
import 'package:flutter/material.dart';

/// Builds the content of a [WaterScene]. It is called twice: once for the
/// part above the water ([wet] is false) and once for the part under it,
/// which is clipped to the water so text can change colour as the level
/// passes over it.
typedef WaterLayerBuilder = Widget Function(BuildContext context, bool wet);

/// A body of water that fills its box from the bottom up to [level]
/// (0 is empty, 1 is full), with a gently moving surface.
class WaterScene extends StatefulWidget {
  const WaterScene({
    super.key,
    required this.level,
    this.builder,
    this.colors,
    this.amplitude = 9,
    this.animate = true,
    this.background,
  });

  final double level;
  final WaterLayerBuilder? builder;

  /// Water colours from the surface down. Defaults to the theme's water.
  final List<Color>? colors;
  final double amplitude;
  final bool animate;
  final Color? background;

  @override
  State<WaterScene> createState() => _WaterSceneState();
}

class _WaterSceneState extends State<WaterScene> with TickerProviderStateMixin {
  late final AnimationController _wave = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 5),
  );

  // The level eases to its new value when a drink is added or removed.
  late double _from = widget.level;
  late final AnimationController _rise = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    value: 1,
  );

  @override
  void initState() {
    super.initState();
    if (widget.animate) _wave.repeat();
  }

  @override
  void didUpdateWidget(covariant WaterScene oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.level != widget.level) {
      _from = _currentLevel(oldWidget.level);
      _rise.forward(from: 0);
    }
    if (widget.animate && !_wave.isAnimating) _wave.repeat();
    if (!widget.animate && _wave.isAnimating) _wave.stop();
  }

  double _currentLevel(double target) {
    final t = Curves.easeOutCubic.transform(_rise.value);
    return _from + (target - _from) * t;
  }

  @override
  void dispose() {
    _wave.dispose();
    _rise.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors =
        widget.colors ?? AppColors.water(Theme.of(context).brightness);
    return AnimatedBuilder(
      animation: Listenable.merge([_wave, _rise]),
      builder: (context, _) {
        final surface = WaveSurface(
          level: _currentLevel(widget.level).clamp(0.0, 1.0),
          phase: _wave.value * 2 * math.pi,
          amplitude: widget.amplitude,
        );
        return Stack(
          fit: StackFit.expand,
          children: [
            if (widget.background != null)
              ColoredBox(color: widget.background!),
            CustomPaint(painter: _WaterPainter(surface, colors)),
            if (widget.builder != null) ...[
              widget.builder!(context, false),
              ClipPath(
                clipper: _WaterClipper(surface),
                child: ExcludeSemantics(child: widget.builder!(context, true)),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// The shape of the water's surface at one moment.
class WaveSurface {
  const WaveSurface(
      {required this.level, required this.phase, this.amplitude = 9});

  final double level;
  final double phase;
  final double amplitude;

  /// Closed path of the water from its surface to the bottom of [size].
  Path path(Size size, {double shift = 0, double scale = 1}) {
    final path = Path();
    if (level <= 0) return path;
    final base = size.height * (1 - level);
    // Flatten the wave as the glass gets full or empty, so it never spills
    // over the top or shows below the bottom.
    final room = math.min(base, size.height - base);
    final amp = math.min(amplitude * scale, room);
    path.moveTo(0, size.height);
    const steps = 48;
    for (var i = 0; i <= steps; i++) {
      final x = size.width * i / steps;
      final y = base +
          amp * math.sin(2 * math.pi * (x / size.width) * 1.2 + phase + shift);
      path.lineTo(x, y);
    }
    path.lineTo(size.width, size.height);
    path.close();
    return path;
  }
}

class _WaterPainter extends CustomPainter {
  _WaterPainter(this.surface, this.colors);

  final WaveSurface surface;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    if (surface.level <= 0) return;
    final top = size.height * (1 - surface.level);
    final shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: colors,
    ).createShader(Rect.fromLTRB(0, top - 20, size.width, size.height));
    // A paler wave behind the main one gives the surface some depth.
    canvas.drawPath(
      surface.path(size, shift: 2.1, scale: 0.6),
      Paint()..color = colors.first.withValues(alpha: 0.22),
    );
    canvas.drawPath(surface.path(size), Paint()..shader = shader);
    // A few rising bubbles, fixed so the frame is stable.
    final bubble = Paint()..color = Colors.white.withValues(alpha: 0.18);
    for (final (x, y, r) in const [
      (0.18, 0.86, 5.0),
      (0.24, 0.72, 3.0),
      (0.71, 0.9, 6.0),
      (0.83, 0.78, 3.5),
      (0.55, 0.95, 4.0),
    ]) {
      final dy = size.height * y;
      if (dy > top + 24) {
        canvas.drawCircle(Offset(size.width * x, dy), r, bubble);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _WaterPainter old) =>
      old.surface.level != surface.level ||
      old.surface.phase != surface.phase ||
      old.colors != colors;
}

class _WaterClipper extends CustomClipper<Path> {
  _WaterClipper(this.surface);

  final WaveSurface surface;

  @override
  Path getClip(Size size) => surface.path(size);

  @override
  bool shouldReclip(covariant _WaterClipper old) =>
      old.surface.level != surface.level || old.surface.phase != surface.phase;
}

/// Millilitre markings up the side of a glass: a short tick every [minorMl],
/// a long labelled one every [majorMl], and a marked line at [goalMl].
class GraduationScale extends StatelessWidget {
  const GraduationScale({
    super.key,
    required this.topMl,
    this.goalMl,
    this.minorMl = 100,
    this.majorMl = 500,
    required this.color,
    this.goalColor,
    this.label,
    this.alignRight = false,
    this.drawGoal = true,
  });

  /// Draw the dashed goal line. Turn off to only keep the goal's number
  /// out of the way of a line drawn elsewhere.
  final bool drawGoal;

  /// The amount at the very top of the box.
  final double topMl;
  final double? goalMl;
  final double minorMl;
  final double majorMl;
  final Color color;
  final Color? goalColor;
  final String Function(double ml)? label;
  final bool alignRight;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelSmall!;
    return CustomPaint(
      painter: _ScalePainter(
        topMl: topMl,
        goalMl: goalMl,
        minorMl: minorMl,
        majorMl: majorMl,
        color: color,
        goalColor: goalColor ?? color,
        style: style,
        label: label ?? (ml) => ml.round().toString(),
        alignRight: alignRight,
        drawGoal: drawGoal,
      ),
    );
  }
}

class _ScalePainter extends CustomPainter {
  _ScalePainter({
    required this.topMl,
    required this.goalMl,
    required this.minorMl,
    required this.majorMl,
    required this.color,
    required this.goalColor,
    required this.style,
    required this.label,
    required this.alignRight,
    required this.drawGoal,
  });

  final bool drawGoal;
  final double topMl;
  final double? goalMl;
  final double minorMl;
  final double majorMl;
  final Color color;
  final Color goalColor;
  final TextStyle style;
  final String Function(double ml) label;
  final bool alignRight;

  double _y(Size size, double ml) => size.height * (1 - ml / topMl);

  void _text(Canvas canvas, String s, Offset at, TextStyle style) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    final dx = alignRight ? at.dx - tp.width : at.dx;
    tp.paint(canvas, Offset(dx, at.dy - tp.height / 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (topMl <= 0) return;
    final tick = Paint()
      ..color = color
      ..strokeWidth = 1.2;
    final x0 = alignRight ? size.width : 0.0;
    final dir = alignRight ? -1 : 1;
    for (var ml = minorMl; ml < topMl; ml += minorMl) {
      final y = _y(size, ml);
      final major = (ml % majorMl).abs() < 0.5;
      final len = major ? 22.0 : 10.0;
      canvas.drawLine(Offset(x0, y), Offset(x0 + dir * len, y), tick);
      final nearGoal = goalMl != null && (ml - goalMl!).abs() < minorMl * 1.5;
      if (major && !nearGoal) {
        _text(canvas, label(ml), Offset(x0 + dir * 28, y),
            style.copyWith(color: color));
      }
    }
    final goal = goalMl;
    if (drawGoal && goal != null && goal > 0 && goal < topMl) {
      final y = _y(size, goal);
      final paint = Paint()
        ..color = goalColor
        ..strokeWidth = 2;
      // Dashed line across the glass at the goal.
      for (var x = 0.0; x < size.width; x += 12) {
        canvas.drawLine(
            Offset(x, y), Offset(math.min(x + 6, size.width), y), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ScalePainter old) =>
      old.topMl != topMl ||
      old.goalMl != goalMl ||
      old.color != color ||
      old.goalColor != goalColor;
}

/// The shapes of the containers drinks are poured from.
enum Vessel { drop, glass, bottle, jar, bigBottle, jug, cup }

/// A container drawn as an outline, optionally part filled with water.
class VesselGlyph extends StatelessWidget {
  const VesselGlyph(
    this.vessel, {
    super.key,
    this.width = 32,
    this.height = 44,
    this.fill = 0.6,
    required this.color,
    this.waterColor,
    this.strokeWidth = 2,
  });

  final Vessel vessel;
  final double width;
  final double height;
  final double fill;
  final Color color;
  final Color? waterColor;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _VesselPainter(
          vessel: vessel,
          fill: fill,
          color: color,
          water: waterColor ?? AppColors.turquoise,
          strokeWidth: strokeWidth,
        ),
      ),
    );
  }
}

class _VesselPainter extends CustomPainter {
  _VesselPainter({
    required this.vessel,
    required this.fill,
    required this.color,
    required this.water,
    required this.strokeWidth,
  });

  final Vessel vessel;
  final double fill;
  final Color color;
  final Color water;
  final double strokeWidth;

  /// Outline of the container in a box of [s]. The handle of the jug and
  /// the cup is drawn separately so it is not filled with water.
  static Path body(Vessel v, Size s) {
    final w = s.width, h = s.height;
    final p = Path();
    switch (v) {
      case Vessel.drop:
        p.moveTo(w * 0.5, 0);
        p.cubicTo(w * 0.5, h * 0.2, w, h * 0.45, w, h * 0.66);
        p.arcToPoint(Offset(0, h * 0.66),
            radius: Radius.circular(w * 0.5), clockwise: true);
        p.cubicTo(0, h * 0.45, w * 0.5, h * 0.2, w * 0.5, 0);
        p.close();
      case Vessel.glass:
        p.moveTo(w * 0.06, 0);
        p.lineTo(w * 0.94, 0);
        p.lineTo(w * 0.8, h);
        p.lineTo(w * 0.2, h);
        p.close();
      case Vessel.cup:
        p.moveTo(0, h * 0.18);
        p.lineTo(w * 0.78, h * 0.18);
        p.lineTo(w * 0.7, h * 0.92);
        p.quadraticBezierTo(w * 0.69, h, w * 0.6, h);
        p.lineTo(w * 0.18, h);
        p.quadraticBezierTo(w * 0.09, h, w * 0.08, h * 0.92);
        p.close();
      case Vessel.bottle:
      case Vessel.bigBottle:
        final neck = v == Vessel.bottle ? 0.36 : 0.38;
        final shoulder = v == Vessel.bottle ? 0.3 : 0.24;
        p.moveTo(w * neck, 0);
        p.lineTo(w * (1 - neck), 0);
        p.lineTo(w * (1 - neck), h * 0.1);
        p.quadraticBezierTo(w * 0.92, h * 0.14, w * 0.92, h * shoulder);
        p.lineTo(w * 0.92, h * 0.94);
        p.quadraticBezierTo(w * 0.92, h, w * 0.84, h);
        p.lineTo(w * 0.16, h);
        p.quadraticBezierTo(w * 0.08, h, w * 0.08, h * 0.94);
        p.lineTo(w * 0.08, h * shoulder);
        p.quadraticBezierTo(w * 0.08, h * 0.14, w * neck, h * 0.1);
        p.close();
      case Vessel.jar:
        p.addRRect(RRect.fromLTRBR(
            w * 0.06, h * 0.16, w * 0.94, h, Radius.circular(w * 0.16)));
      case Vessel.jug:
        p.moveTo(0, h * 0.06);
        p.lineTo(w * 0.72, 0);
        p.lineTo(w * 0.72, h * 0.94);
        p.quadraticBezierTo(w * 0.72, h, w * 0.64, h);
        p.lineTo(w * 0.16, h);
        p.quadraticBezierTo(w * 0.08, h, w * 0.08, h * 0.94);
        p.lineTo(w * 0.08, h * 0.2);
        p.close();
    }
    return p;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final outline = body(vessel, size);
    if (fill > 0) {
      canvas.save();
      canvas.clipPath(outline);
      final top = size.height * (1 - fill.clamp(0.0, 1.0));
      canvas.drawRect(Rect.fromLTRB(0, top, size.width, size.height),
          Paint()..color = water);
      canvas.restore();
    }
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(outline, stroke);
    final w = size.width, h = size.height;
    switch (vessel) {
      case Vessel.jar:
        canvas.drawRRect(
            RRect.fromLTRBR(
                w * 0.16, 0, w * 0.84, h * 0.1, const Radius.circular(2)),
            stroke);
      case Vessel.jug:
        final handle = Path()
          ..moveTo(w * 0.72, h * 0.22)
          ..quadraticBezierTo(w, h * 0.24, w * 0.98, h * 0.5)
          ..quadraticBezierTo(w * 0.96, h * 0.72, w * 0.72, h * 0.74);
        canvas.drawPath(handle, stroke);
      case Vessel.cup:
        final handle = Path()
          ..moveTo(w * 0.76, h * 0.36)
          ..quadraticBezierTo(w, h * 0.38, w * 0.97, h * 0.56)
          ..quadraticBezierTo(w * 0.94, h * 0.74, w * 0.72, h * 0.74);
        canvas.drawPath(handle, stroke);
      case Vessel.bigBottle:
        canvas.drawLine(Offset(w * 0.08, h * 0.5), Offset(w * 0.92, h * 0.5),
            stroke..strokeWidth = strokeWidth * 0.75);
      default:
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _VesselPainter old) =>
      old.vessel != vessel ||
      old.fill != fill ||
      old.color != color ||
      old.water != water;
}

/// The AquaTrack name set in condensed capitals, with a drop for the dot.
class Wordmark extends StatelessWidget {
  const Wordmark({super.key, this.size = 22, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.onSurface;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        VesselGlyph(Vessel.drop,
            width: size * 0.62,
            height: size * 0.86,
            fill: 1,
            color: c,
            waterColor: AppColors.turquoise,
            strokeWidth: size * 0.07),
        SizedBox(width: size * 0.32),
        Text(
          'AQUATRACK',
          style: TextStyle(
            fontFamily: 'Barlow Condensed',
            fontWeight: FontWeight.w700,
            fontSize: size,
            letterSpacing: size * 0.16,
            color: c,
            height: 1,
          ),
        ),
      ],
    );
  }
}
