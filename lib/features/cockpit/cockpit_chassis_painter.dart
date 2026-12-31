import 'package:flutter/material.dart';
import '../../core/theme/prx_tokens.dart';

/// Paints the curved PRX cockpit chassis frame matching S04a / UI Map controller.
class CockpitChassisPainter extends CustomPainter {
  const CockpitChassisPainter({required this.rimColor});

  final Color rimColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Outer slate-blue chassis shell
    final outerShell = Paint()..color = PrxColors.chassisNavy;
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), outerShell);

    // Inner curved rim (red/orange/blue per active mode)
    final rimPath = Path()
      ..moveTo(w * 0.012, h * 0.72)
      ..quadraticBezierTo(w * 0.01, h * 0.14, w * 0.25, h * 0.05)
      ..lineTo(w * 0.75, h * 0.05)
      ..quadraticBezierTo(w * 0.99, h * 0.14, w * 0.988, h * 0.72)
      ..quadraticBezierTo(w * 0.97, h * 0.94, w * 0.76, h * 0.94)
      ..lineTo(w * 0.62, h * 0.94)
      ..lineTo(w * 0.59, h * 0.54)
      ..quadraticBezierTo(w * 0.585, h * 0.49, w * 0.555, h * 0.49)
      ..lineTo(w * 0.445, h * 0.49)
      ..quadraticBezierTo(w * 0.415, h * 0.49, w * 0.41, h * 0.54)
      ..lineTo(w * 0.38, h * 0.94)
      ..lineTo(w * 0.24, h * 0.94)
      ..quadraticBezierTo(w * 0.03, h * 0.94, w * 0.012, h * 0.72)
      ..close();
    canvas.drawPath(rimPath, Paint()..color = rimColor);

    // Pure black inner driving viewport
    final innerPath = Path()
      ..moveTo(w * 0.085, h * 0.68)
      ..quadraticBezierTo(w * 0.075, h * 0.17, w * 0.29, h * 0.095)
      ..lineTo(w * 0.71, h * 0.095)
      ..quadraticBezierTo(w * 0.925, h * 0.17, w * 0.915, h * 0.68)
      ..quadraticBezierTo(w * 0.90, h * 0.87, w * 0.74, h * 0.87)
      ..lineTo(w * 0.615, h * 0.87)
      ..lineTo(w * 0.58, h * 0.56)
      ..quadraticBezierTo(w * 0.57, h * 0.515, w * 0.545, h * 0.515)
      ..lineTo(w * 0.455, h * 0.515)
      ..quadraticBezierTo(w * 0.43, h * 0.515, w * 0.42, h * 0.56)
      ..lineTo(w * 0.385, h * 0.87)
      ..lineTo(w * 0.26, h * 0.87)
      ..quadraticBezierTo(w * 0.10, h * 0.87, w * 0.085, h * 0.68)
      ..close();
    canvas.drawPath(innerPath, Paint()..color = PrxColors.surfaceBase);

    // Bottom speedometer console pod
    final podPath = Path()
      ..moveTo(w * 0.405, h * 0.885)
      ..lineTo(w * 0.435, h * 0.565)
      ..quadraticBezierTo(w * 0.445, h * 0.535, w * 0.468, h * 0.535)
      ..lineTo(w * 0.532, h * 0.535)
      ..quadraticBezierTo(w * 0.555, h * 0.535, w * 0.565, h * 0.565)
      ..lineTo(w * 0.595, h * 0.885)
      ..close();
    final podGrad = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [const Color(0xFF2B2E36), const Color(0xFF101216)],
    ).createShader(Rect.fromLTWH(w * 0.40, h * 0.53, w * 0.20, h * 0.36));
    canvas.drawPath(podPath, Paint()..shader = podGrad);

    // Bottom PRX bar strip
    final bottomBar = Path()
      ..moveTo(w * 0.18, h)
      ..quadraticBezierTo(w * 0.5, h * 0.915, w * 0.82, h)
      ..close();
    canvas.drawPath(bottomBar, Paint()..color = PrxColors.surfaceBase);

    // Top-left & top-right headlight accent vents
    final leftVent = Path()
      ..moveTo(w * 0.045, h * 0.04)
      ..lineTo(w * 0.185, h * 0.03)
      ..lineTo(w * 0.165, h * 0.11)
      ..lineTo(w * 0.075, h * 0.14)
      ..close();
    canvas.drawPath(leftVent, Paint()..color = const Color(0xFFDADCE0));

    final rightVent = Path()
      ..moveTo(w * 0.955, h * 0.04)
      ..lineTo(w * 0.815, h * 0.03)
      ..lineTo(w * 0.835, h * 0.11)
      ..lineTo(w * 0.925, h * 0.14)
      ..close();
    canvas.drawPath(rightVent, Paint()..color = const Color(0xFFDADCE0));
  }

  @override
  bool shouldRepaint(CockpitChassisPainter oldDelegate) =>
      oldDelegate.rimColor != rimColor;
}
