import 'package:flutter/material.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/features/app/widgets/app_svg_icon.dart';
import 'package:paga_aqui/generated/assets.gen.dart';

/// Compact type chip. The check slot is always reserved so selecting does not
/// shift neighbors. The check uses Flutter [FilterChip]'s stroke animation,
/// without the avatar circle.
class PlaceTypeChip extends StatefulWidget {
  const PlaceTypeChip({
    required this.label,
    required this.selected,
    super.key,
    this.onPressed,
    this.onDeleted,
    this.deleteSemanticsLabel,
  });

  static const double checkSlotSize = 18;
  static const Duration selectDuration = Duration(milliseconds: 195);
  static const Duration checkmarkDuration = Duration(milliseconds: 150);

  final String label;
  final bool selected;
  final VoidCallback? onPressed;
  final VoidCallback? onDeleted;
  final String? deleteSemanticsLabel;

  @override
  State<PlaceTypeChip> createState() => _PlaceTypeChipState();
}

class _PlaceTypeChipState extends State<PlaceTypeChip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _selectController;
  late final CurvedAnimation _selectionFade;
  late final CurvedAnimation _checkmarkAnimation;

  @override
  void initState() {
    super.initState();
    _selectController = AnimationController(
      duration: PlaceTypeChip.selectDuration,
      value: widget.selected ? 1.0 : 0.0,
      vsync: this,
    );
    _selectionFade = CurvedAnimation(
      parent: _selectController,
      curve: Curves.fastOutSlowIn,
    );
    final checkmarkPercentage =
        PlaceTypeChip.checkmarkDuration.inMilliseconds /
        PlaceTypeChip.selectDuration.inMilliseconds;
    // Same interval in reverse so the stroke undraws instead of fading.
    final checkInterval = Interval(
      1.0 - checkmarkPercentage,
      1.0,
      curve: Curves.fastOutSlowIn,
    );
    _checkmarkAnimation = CurvedAnimation(
      parent: _selectController,
      curve: checkInterval,
      reverseCurve: checkInterval,
    );
  }

  @override
  void didUpdateWidget(PlaceTypeChip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected == widget.selected) return;
    if (widget.selected) {
      _selectController.forward();
    } else {
      _selectController.reverse();
    }
  }

  @override
  void dispose() {
    _checkmarkAnimation.dispose();
    _selectionFade.dispose();
    _selectController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final primary = Theme.of(context).colorScheme.primary;
    final radius = BorderRadius.circular(22);
    final selectedFill = primary.withValues(alpha: 0.12);

    return AnimatedBuilder(
      animation: _selectController,
      builder: (context, child) {
        final t = _selectionFade.value;
        final fill = Color.lerp(colors.inputFill, selectedFill, t)!;
        final borderColor = Color.lerp(colors.inputBorder, primary, t)!;
        final foreground = Color.lerp(colors.inputLabel, primary, t)!;
        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: [
              BoxShadow(
                color: colors.navBarShadow,
                blurRadius: 6,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Material(
            color: fill,
            borderRadius: radius,
            child: InkWell(
              onTap: widget.onPressed,
              borderRadius: radius,
              child: Ink(
                decoration: BoxDecoration(
                  borderRadius: radius,
                  border: Border.all(color: borderColor),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: PlaceTypeChip.checkSlotSize,
                        height: PlaceTypeChip.checkSlotSize,
                        child: CustomPaint(
                          painter: _ChipCheckmarkPainter(
                            progress: _checkmarkAnimation.value,
                            color: foreground,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        widget.label,
                        style: textTheme.labelMedium?.copyWith(
                          color: foreground,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (widget.onDeleted != null) ...[
                        const SizedBox(width: 4),
                        SizedBox(
                          width: PlaceTypeChip.checkSlotSize,
                          height: PlaceTypeChip.checkSlotSize,
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            visualDensity: VisualDensity.compact,
                            constraints: const BoxConstraints.tightFor(
                              width: PlaceTypeChip.checkSlotSize,
                              height: PlaceTypeChip.checkSlotSize,
                            ),
                            iconSize: 14,
                            tooltip: widget.deleteSemanticsLabel,
                            onPressed: widget.onDeleted,
                            icon: AppSvgIcon(
                              asset: Assets.icons.close,
                              color: foreground,
                              size: 14,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Strokes the FilterChip check path as [progress] goes 0→1, and undraws
/// the same path as [progress] goes 1→0.
class _ChipCheckmarkPainter extends CustomPainter {
  const _ChipCheckmarkPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress;
    if (t == 0.0) return;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final start = Offset(size.width * 0.15, size.height * 0.45);
    final mid = Offset(size.width * 0.4, size.height * 0.7);
    final end = Offset(size.width * 0.85, size.height * 0.25);
    final path = Path();
    if (t < 0.5) {
      final drawMid = Offset.lerp(start, mid, t * 2.0)!;
      path
        ..moveTo(start.dx, start.dy)
        ..lineTo(drawMid.dx, drawMid.dy);
    } else {
      final drawEnd = Offset.lerp(mid, end, (t - 0.5) * 2.0)!;
      path
        ..moveTo(start.dx, start.dy)
        ..lineTo(mid.dx, mid.dy)
        ..lineTo(drawEnd.dx, drawEnd.dy);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_ChipCheckmarkPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}
