import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import '../../core/theme/prx_theme.dart';
import '../../core/theme/prx_tokens.dart';
import '../../core/theme/prx_typography.dart';

/// Smooth multi-touch virtual steering wheel using:
/// - Raw `Listener` pointer-ID isolation (safe alongside Gas/Brake pedals)
/// - Relative `atan2` rotational tracking from the initial grab angle
/// - `Ticker`-driven exponential smoothing while dragging + spring-return on release
/// - Small center deadzone + deadband emit to avoid jitter and unnecessary rebuilds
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

class _PrxSteeringWheelState extends State<PrxSteeringWheel>
    with SingleTickerProviderStateMixin {
  static const double _maxLockRad = math.pi * 0.62; // ~112° left/right lock
  static const double _deadzone = 0.04;

  late final Ticker _ticker;
  int? _activePointerId;
  double _lastPointerAngle = 0;
  double _targetAngle = 0;
  double _currentAngle = 0;
  double _lastEmitted = 0;
  bool _hitMaxLock = false;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _onTick(Duration _) {
    final stiffness = _activePointerId == null ? 0.18 : 0.36;
    final next = _currentAngle + (_targetAngle - _currentAngle) * stiffness;

    if ((next - _currentAngle).abs() < 0.001 && (_targetAngle - next).abs() < 0.001) {
      if (_currentAngle == _targetAngle) return;
      _currentAngle = _targetAngle;
    } else {
      _currentAngle = next;
    }

    final rawNorm = (_currentAngle / _maxLockRad).clamp(-1.0, 1.0);
    final norm = rawNorm.abs() < _deadzone ? 0.0 : rawNorm;

    if ((norm - _lastEmitted).abs() > 0.01 || (norm == 0.0 && _lastEmitted != 0.0)) {
      _lastEmitted = norm;
      widget.onChanged(norm);
    }

    setState(() {});
  }

  double _angleFromCenter(Offset localPosition) {
    final center = Offset(widget.size / 2, widget.size / 2);
    final delta = localPosition - center;
    return math.atan2(delta.dy, delta.dx);
  }

  double _shortestDelta(double current, double previous) {
    var d = current - previous;
    while (d > math.pi) {
      d -= 2 * math.pi;
    }
    while (d < -math.pi) {
      d += 2 * math.pi;
    }
    return d;
  }

  void _onPointerDown(PointerDownEvent e) {
    if (_activePointerId != null) return;
    _activePointerId = e.pointer;
    _lastPointerAngle = _angleFromCenter(e.localPosition);
    _hitMaxLock = false;
    HapticFeedback.selectionClick();
  }

  void _onPointerMove(PointerMoveEvent e) {
    if (e.pointer != _activePointerId) return;
    final center = Offset(widget.size / 2, widget.size / 2);
    if ((e.localPosition - center).distance < widget.size * 0.12) return;

    final angle = _angleFromCenter(e.localPosition);
    final delta = _shortestDelta(angle, _lastPointerAngle);
    _lastPointerAngle = angle;

    final clamped = (_targetAngle + delta).clamp(-_maxLockRad, _maxLockRad);
    if (clamped.abs() >= _maxLockRad - 0.01 && !_hitMaxLock) {
      _hitMaxLock = true;
      HapticFeedback.lightImpact();
    } else if (clamped.abs() < _maxLockRad * 0.9) {
      _hitMaxLock = false;
    }
    _targetAngle = clamped;
  }

  void _release(int pointer) {
    if (pointer != _activePointerId) return;
    _activePointerId = null;
    _targetAngle = 0;
    _hitMaxLock = false;
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: _onPointerDown,
        onPointerMove: _onPointerMove,
        onPointerUp: (e) => _release(e.pointer),
        onPointerCancel: (e) => _release(e.pointer),
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: Transform.rotate(
            angle: _currentAngle,
            child: CustomPaint(
              size: Size.square(widget.size),
              painter: _SteeringPainter(
                color: PrxColors.chassisSlate,
                accent: context.prx.accent,
                active: _activePointerId != null || _currentAngle.abs() > 0.05,
              ),
            ),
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
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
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
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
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
