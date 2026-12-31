import 'package:flutter/material.dart';
import '../theme/prx_theme.dart';
import '../theme/prx_tokens.dart';
import '../theme/prx_typography.dart';

/// Chamfered corner clipper matching the PRX racing hardware UI aesthetic.
class ChamferClipper extends CustomClipper<Path> {
  const ChamferClipper({this.cut = 12});

  final double cut;

  @override
  Path getClip(Size size) {
    final c = cut.clamp(0.0, size.shortestSide / 2);
    return Path()
      ..moveTo(c, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height - c)
      ..lineTo(size.width - c, size.height)
      ..lineTo(0, size.height)
      ..lineTo(0, c)
      ..close();
  }

  @override
  bool shouldReclip(ChamferClipper oldClipper) => oldClipper.cut != cut;
}

class PrxChamferCard extends StatelessWidget {
  const PrxChamferCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(PrxSpacing.md),
    this.color = PrxColors.surfacePanel,
    this.borderColor = PrxColors.borderDefault,
    this.borderWidth = 1,
    this.cut = 12,
    this.gradient,
    this.glowColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color borderColor;
  final double borderWidth;
  final double cut;
  final Gradient? gradient;
  final Color? glowColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: glowColor != null
          ? BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: glowColor!,
                  blurRadius: 18,
                  spreadRadius: 1,
                ),
              ],
            )
          : null,
      child: CustomPaint(
        painter: _ChamferBorderPainter(
          cut: cut,
          color: borderColor,
          strokeWidth: borderWidth,
        ),
        child: ClipPath(
          clipper: ChamferClipper(cut: cut),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: gradient == null ? color : null,
              gradient: gradient,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _ChamferBorderPainter extends CustomPainter {
  const _ChamferBorderPainter({
    required this.cut,
    required this.color,
    required this.strokeWidth,
  });

  final double cut;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final c = cut.clamp(0.0, size.shortestSide / 2);
    final path = Path()
      ..moveTo(c, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height - c)
      ..lineTo(size.width - c, size.height)
      ..lineTo(0, size.height)
      ..lineTo(0, c)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );
  }

  @override
  bool shouldRepaint(_ChamferBorderPainter old) =>
      old.cut != cut || old.color != color || old.strokeWidth != strokeWidth;
}

class PrxButton extends StatelessWidget {
  const PrxButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.color,
    this.outlined = false,
    this.compact = false,
    this.trailingChevron = false,
    this.textColor,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color? color;
  final bool outlined;
  final bool compact;
  final bool trailingChevron;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    final prx = context.prx;
    final enabled = onPressed != null;
    final bg = outlined ? PrxColors.surfaceRaised : (color ?? prx.accent);
    final border = outlined ? PrxColors.borderDefault : bg;
    final fg = textColor ?? (outlined ? PrxColors.textPrimary : PrxColors.textOnAccent);

    return Opacity(
      opacity: enabled ? 1.0 : PrxSizes.disabledOpacity,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          child: PrxChamferCard(
            cut: 8,
            color: bg,
            borderColor: border,
            padding: EdgeInsets.symmetric(
              horizontal: compact ? PrxSpacing.sm : PrxSpacing.md,
              vertical: compact ? PrxSpacing.xs : 10,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18, color: fg),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    label.toUpperCase(),
                    style: PrxTypography.button(color: fg),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
                if (trailingChevron) ...[
                  const SizedBox(width: 6),
                  Icon(Icons.chevron_right_rounded, size: 18, color: fg),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PrxBackButton extends StatelessWidget {
  const PrxBackButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 40,
        height: 36,
        decoration: BoxDecoration(
          color: PrxColors.surfaceRaised,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: PrxColors.borderDefault),
        ),
        child: const Icon(Icons.chevron_left_rounded, color: PrxColors.textPrimary, size: 22),
      ),
    );
  }
}

class PrxStatusChip extends StatelessWidget {
  const PrxStatusChip({
    super.key,
    required this.icon,
    required this.label,
    this.iconColor = PrxColors.success,
    this.borderColor = PrxColors.borderDefault,
    this.backgroundColor = const Color(0xCC0D1016),
    this.onTap,
  });

  final IconData icon;
  final String label;
  final Color iconColor;
  final Color borderColor;
  final Color backgroundColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: iconColor),
            const SizedBox(width: 5),
            Text(label, style: PrxTypography.telemetryChip()),
          ],
        ),
      ),
    );
  }
}

class PrxStepper extends StatelessWidget {
  const PrxStepper({
    super.key,
    required this.label,
    required this.valueText,
    required this.onDecrement,
    required this.onIncrement,
  });

  final String label;
  final String valueText;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(label.toUpperCase(), style: PrxTypography.caption(color: PrxColors.textSecondary)),
        ),
        _StepBtn(icon: Icons.remove_rounded, onTap: onDecrement),
        Container(
          constraints: const BoxConstraints(minWidth: 68),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          margin: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: PrxColors.surfaceSunken,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: PrxColors.borderDefault),
          ),
          child: Text(valueText, style: PrxTypography.bodyStrong()),
        ),
        _StepBtn(icon: Icons.add_rounded, onTap: onIncrement),
      ],
    );
  }
}

class _StepBtn extends StatelessWidget {
  const _StepBtn({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Opacity(
      opacity: enabled ? 1.0 : PrxSizes.disabledOpacity,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          width: 34,
          height: 32,
          decoration: BoxDecoration(
            color: PrxColors.surfaceRaised,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: PrxColors.borderDefault),
          ),
          child: Icon(icon, size: 18, color: PrxColors.textPrimary),
        ),
      ),
    );
  }
}

class PrxWordmark extends StatelessWidget {
  const PrxWordmark({super.key, this.fontSize = 18, this.color});

  final double fontSize;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Text(
      'PRX',
      style: PrxTypography.title(color: color ?? context.prx.chassisRim).copyWith(
        fontSize: fontSize,
        fontWeight: FontWeight.w900,
        letterSpacing: 3.5,
      ),
    );
  }
}

class PrxToggleRow extends StatelessWidget {
  const PrxToggleRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final String label;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final accent = context.prx.accent;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: PrxTypography.bodyStrong()),
              if (subtitle != null)
                Text(subtitle!, style: PrxTypography.meta()),
            ],
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: PrxColors.textPrimary,
          activeTrackColor: accent,
          inactiveThumbColor: PrxColors.textSecondary,
          inactiveTrackColor: PrxColors.surfaceRaised,
        ),
      ],
    );
  }
}
