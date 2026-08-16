import 'package:flutter/material.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';

/// Shared fade + slight scale for every modal dialog.
abstract final class AppDialogTransitions {
  static const Duration duration = Duration(milliseconds: 220);
  static const Curve curve = Curves.easeOutCubic;
  static const Curve reverseCurve = Curves.easeInCubic;
  static const double scaleBegin = 0.92;

  @visibleForTesting
  static const scaleKey = Key('appDialogScaleTransition');

  static Widget build({
    required Animation<double> animation,
    required Widget child,
  }) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: curve,
      reverseCurve: reverseCurve,
    );
    return FadeTransition(
      opacity: curved,
      child: ScaleTransition(
        key: scaleKey,
        scale: Tween<double>(begin: scaleBegin, end: 1).animate(curved),
        child: child,
      ),
    );
  }
}

/// Presents [builder] with [AppDialogTransitions] enter/exit motion.
///
/// Matches [showDialog] defaults (`useRootNavigator`, SafeArea, theme capture)
/// and uses [AppColorScheme.modalBarrier] unless [barrierColor] is set.
Future<T?> showAppDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  bool useRootNavigator = true,
  bool useSafeArea = true,
  Color? barrierColor,
}) {
  assert(debugCheckHasMaterialLocalizations(context));

  final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  final capturedBarrierColor = barrierColor ?? context.colorScheme.modalBarrier;
  final barrierLabel = MaterialLocalizations.of(
    context,
  ).modalBarrierDismissLabel;

  return navigator.push<T>(
    RawDialogRoute<T>(
      pageBuilder: (dialogContext, animation, secondaryAnimation) {
        Widget dialog = Builder(builder: builder);
        dialog = themes.wrap(dialog);
        if (useSafeArea) {
          dialog = SafeArea(child: dialog);
        }
        return dialog;
      },
      barrierDismissible: barrierDismissible,
      barrierLabel: barrierLabel,
      barrierColor: capturedBarrierColor,
      transitionDuration: AppDialogTransitions.duration,
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return AppDialogTransitions.build(animation: animation, child: child);
      },
    ),
  );
}
