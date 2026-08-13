import 'package:flutter/material.dart';
import 'package:paga_aqui/generated/assets.gen.dart';

/// Monochrome app SVG tinted with a theme color.
class AppSvgIcon extends StatelessWidget {
  const AppSvgIcon({
    required this.asset,
    required this.color,
    super.key,
    this.size = 24,
  });

  final SvgGenImage asset;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return asset.svg(
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    );
  }
}
