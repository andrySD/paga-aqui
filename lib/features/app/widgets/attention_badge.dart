import 'package:flutter/material.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';

/// Small red attention dot used on Profile nav and My places.
class AttentionBadge extends StatelessWidget {
  const AttentionBadge({super.key, this.size = 8, this.semanticsLabel});

  final double size;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticsLabel ?? context.l10n.profileAttentionBadgeSemantics,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: context.colorScheme.attentionBadge,
          shape: BoxShape.circle,
        ),
        child: SizedBox(width: size, height: size),
      ),
    );
  }
}
