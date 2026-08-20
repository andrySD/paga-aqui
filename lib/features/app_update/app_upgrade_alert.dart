import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:upgrader/upgrader.dart';

// Debug lines mirror stock UpgradeAlert (gated by upgrader.debugLogging).
// ignore_for_file: avoid_print

/// [UpgradeAlert] that only remembers "remind later" when the user taps Later.
///
/// Stock upgrader calls [Upgrader.saveLastAlerted] as soon as the dialog is
/// shown, so killing the app while the dialog is open suppresses optional
/// updates for [Upgrader.durationUntilAlertAgain] (default 3 days). Critical
/// updates still always show via [Upgrader.blocked].
final class AppUpgradeAlert extends UpgradeAlert {
  AppUpgradeAlert({
    super.key,
    super.upgrader,
    super.barrierDismissible,
    super.dialogStyle,
    super.onIgnore,
    super.onLater,
    super.onUpdate,
    super.shouldPopScope,
    super.showPrompt,
    super.showIgnore,
    super.showLater,
    super.showReleaseNotes,
    super.cupertinoButtonTextStyle,
    super.dialogKey,
    super.navigatorKey,
    super.child,
  });

  @override
  UpgradeAlertState createState() => _AppUpgradeAlertState();
}

final class _AppUpgradeAlertState extends UpgradeAlertState {
  @override
  void onUserLater(BuildContext context, bool shouldPop) {
    // Only "Más tarde" starts the snooze window — not merely showing the dialog.
    widget.upgrader.saveLastAlerted();
    super.onUserLater(context, shouldPop);
  }

  @override
  void showTheDialog({
    Key? key,
    required BuildContext context,
    required String? title,
    required String message,
    required String? releaseNotes,
    required bool barrierDismissible,
    required UpgraderMessages messages,
  }) {
    if (widget.upgrader.state.debugLogging) {
      print('upgrader: showTheDialog title: $title');
      print('upgrader: showTheDialog message: $message');
      print('upgrader: showTheDialog releaseNotes: $releaseNotes');
    }

    if (!context.mounted) {
      if (widget.upgrader.state.debugLogging) {
        print('upgrader: showTheDialog context not mounted - dialog not shown');
      }
      return;
    }

    final isCupertinoApp =
        context.findAncestorWidgetOfExactType<CupertinoApp>() != null;

    dialogBuilder(BuildContext context) => PopScope(
      canPop: onCanPop(),
      onPopInvokedWithResult: (didPop, result) {
        if (widget.upgrader.state.debugLogging) {
          print('upgrader: showTheDialog onPopInvoked: $didPop');
        }
      },
      child: alertDialog(
        key,
        title ?? '',
        message,
        releaseNotes,
        context,
        widget.dialogStyle == UpgradeDialogStyle.cupertino,
        messages,
      ),
    );

    if (isCupertinoApp) {
      showCupertinoDialog(
        barrierDismissible: barrierDismissible,
        context: context,
        builder: dialogBuilder,
      );
    } else {
      showDialog(
        barrierDismissible: barrierDismissible,
        context: context,
        builder: dialogBuilder,
      );
    }
  }
}
