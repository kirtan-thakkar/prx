import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/prx_theme.dart';
import '../../core/theme/prx_tokens.dart';
import '../../core/theme/prx_typography.dart';

/// Interactive rotating steering wheel control matching the Figma cockpit.
class PrxSteeringWheel extends StatefulWidget {
  const PrxSteeringWheel({
    super.key,
    required this.onChanged,
    this.size = 162,
  });

  final ValueChanged<double> onChanged;
  final double size;

  @override
  State<PrxSteeringWheel> createState() => _PrxSteeringWheelState();
}

class _PrxSteeringWheelState extends State<PrxSteeringWheel> {
  double _angle = 0; // radians, clamped -pi/2 .. pi/2

  void _updateFromLocal(Offset local) {
    final center = Offset(widget.size / 2, widget.size / 2);
    final dx = (local.dx - center.dx).clamp(-widget.size / 2, widget.size / 2);
    final norm = (dx / (widget.size * 0.42)).clamp(-1.0, 1.0);
    setState(() => _angle = norm * (math.pi * 0.42));
    widget.onChanged(norm);
  }

  void _reset() {
    setState(() => _angle = 0);
    widget.onChanged(0);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanStart: (d) {
        HapticFeedback.selectionClick();
        _updateFromLocal(d.localPosition);
      },
      onPanUpdate: (d) => _updateFromLocal(d.localPosition),
      onPanEnd: (_) => _reset(),
      onPanCancel: _reset,
      child: Transform.rotate(
        angle: _angle,
        child: CustomPaint(
          size: Size.square(widget.size),
          painter: _SteeringPainter(
            color: PrxColors.chassisSlate,
            accent: context.prx.accent,
            active: _angle.abs() > 0.05,
          ),
        ),
      ),
    );
  }
}

class _SteeringPainter extends CustomPainter {
  const _SteeringPainter({
    required this.color,
    required this.accent,
    required this.active,
  });

  final Color color;
  final Color accent;
  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width * 0.43;

    // Outer rim
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = active ? color.withValues(alpha: 0.95) : color
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.105,
    );

    // Top marker stripe
    canvas.drawLine(
      Offset(c.dx, c.dy - r - size.width * 0.05),
      Offset(c.dx, c.dy - r + size.width * 0.05),
      Paint()
        ..color = accent
        ..strokeWidth = 5,
    );

    // Spokes
    final spokePaint = Paint()
      ..color = color
      ..strokeCap = StrokeCap.round
      ..strokeWidth = size.width * 0.12;
    canvas.drawLine(Offset(c.dx - r * 0.85, c.dy + 6), Offset(c.dx + r * 0.85, c.dy + 6), spokePaint);
    canvas.drawLine(Offset(c.dx, c.dy + 6), Offset(c.dx, c.dy + r * 0.88), spokePaint);

    // Center hub
    canvas.drawCircle(c, size.width * 0.15, Paint()..color = color);
    canvas.drawCircle(
      c,
      size.width * 0.11,
      Paint()
        ..color = PrxColors.surfaceBase
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(_SteeringPainter old) =>
      old.active != active || old.accent != accent || old.color != color;
}

/// Interactive thumb joystick for Joystick 1 & Joystick 2 layouts.
class PrxJoystick extends StatefulWidget {
  const PrxJoystick({
    super.key,
    required this.onChanged,
    this.label = 'STEER',
    this.size = 136,
    this.horizontalOnly = false,
  });

  final ValueChanged<Offset> onChanged;
  final String label;
  final double size;
  final bool horizontalOnly;

  @override
  State<PrxJoystick> createState() => _PrxJoystickState();
}

class _PrxJoystickState extends State<PrxJoystick> {
  Offset _knob = Offset.zero;

  void _update(Offset local) {
    final maxR = widget.size * 0.32;
    final center = Offset(widget.size / 2, widget.size / 2);
    var delta = local - center;
    if (widget.horizontalOnly) delta = Offset(delta.dx, 0);
    if (delta.distance > maxR) {
      delta = Offset.fromDirection(delta.direction, maxR);
    }
    setState(() => _knob = delta);
    widget.onChanged(Offset(delta.dx / maxR, -delta.dy / maxR));
  }

  void _reset() {
    setState(() => _knob = Offset.zero);
    widget.onChanged(Offset.zero);
  }

  @override
  Widget build(BuildContext context) {
    final prx = context.prx;
    final active = _knob.distance > 3;

    return GestureDetector(
      onPanStart: (d) {
        HapticFeedback.selectionClick();
        _update(d.localPosition);
      },
      onPanUpdate: (d) => _update(d.localPosition),
      onPanEnd: (_) => _reset(),
      onPanCancel: _reset,
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: PrxColors.chassisDark.withValues(alpha: 0.72),
          border: Border.all(
            color: active ? prx.accent : PrxColors.chassisSlate,
            width: 2.5,
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(
              widget.label,
              style: PrxTypography.caption(color: PrxColors.textTertiary),
            ),
            Transform.translate(
              offset: _knob,
              child: Container(
                width: widget.size * 0.42,
                height: widget.size * 0.42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: active ? prx.accent : PrxColors.chassisSlate,
                  boxShadow: active
                      ? [BoxShadow(color: prx.glowAccent, blurRadius: 16)]
                      : null,
                  border: Border.all(color: Colors.white.withValues(alpha: 0.35), width: 1.5),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Glowing GAS throttle pedal matching S04a.
class PrxGasPedal extends StatefulWidget {
  const PrxGasPedal({super.key, required this.onChanged, this.scale = 1.0});

  final ValueChanged<double> onChanged;
  final double scale;

  @override
  State<PrxGasPedal> createState() => _PrxGasPedalState();
}

class _PrxGasPedalState extends State<PrxGasPedal> {
  bool _pressed = false;

  void _set(bool v) {
    if (_pressed == v) return;
    setState(() => _pressed = v);
    if (v) HapticFeedback.lightImpact();
    widget.onChanged(v ? 1.0 : 0.0);
  }

  @override
  Widget build(BuildContext context) {
    final prx = context.prx;
    return GestureDetector(
      onTapDown: (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      onPanStart: (_) => _set(true),
      onPanEnd: (_) => _set(false),
      onPanCancel: () => _set(false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 90),
        width: 82 * widget.scale,
        height: 118 * widget.scale,
        decoration: BoxDecoration(
          color: _pressed ? prx.accent : prx.accent.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: _pressed ? Colors.white : prx.accentHover,
            width: 1.8,
          ),
          boxShadow: [
            BoxShadow(
              color: prx.glowAccent.withValues(alpha: _pressed ? 0.9 : 0.45),
              blurRadius: _pressed ? 24 : 14,
              spreadRadius: _pressed ? 2 : 0,
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                4,
                (_) => Container(
                  width: 6 * widget.scale,
                  height: 54 * widget.scale,
                  margin: EdgeInsets.symmetric(horizontal: 3 * widget.scale),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
            SizedBox(height: 8 * widget.scale),
            Text('GAS', style: PrxTypography.caption(color: Colors.white)),
          ],
        ),
      ),
    );
  }
}

/// Perforated slate-blue Brake pedal matching S04a.
class PrxBrakePedal extends StatefulWidget {
  const PrxBrakePedal({super.key, required this.onChanged, this.scale = 1.0});

  final ValueChanged<double> onChanged;
  final double scale;

  @override
  State<PrxBrakePedal> createState() => _PrxBrakePedalState();
}

class _PrxBrakePedalState extends State<PrxBrakePedal> {
  bool _pressed = false;

  void _set(bool v) {
    if (_pressed == v) return;
    setState(() => _pressed = v);
    if (v) HapticFeedback.mediumImpact();
    widget.onChanged(v ? 1.0 : 0.0);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      onPanStart: (_) => _set(true),
      onPanEnd: (_) => _set(false),
      onPanCancel: () => _set(false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 90),
        width: 68 * widget.scale,
        height: 62 * widget.scale,
        decoration: BoxDecoration(
          color: _pressed ? PrxColors.danger : PrxColors.chassisSlate,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: _pressed ? Colors.white : PrxColors.chassisNavy,
            width: 1.5,
          ),
        ),
        child: GridView.count(
          crossAxisCount: 3,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.all(10 * widget.scale),
          mainAxisSpacing: 4 * widget.scale,
          crossAxisSpacing: 4 * widget.scale,
          children: List.generate(
            9,
            (_) => Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: PrxColors.surfaceBase,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
