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
///
/// Also hides the "update now?" prompt when the update is mandatory.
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
  Widget alertDialog(
    Key? key,
    String title,
    String message,
    String? releaseNotes,
    BuildContext context,
    bool cupertino,
    UpgraderMessages messages,
  ) {
    final isBlocked = widget.upgrader.blocked();
    final showIgnore = isBlocked ? false : widget.showIgnore;
    final showLater = isBlocked ? false : widget.showLater;
    // Mandatory updates are not a choice — omit "¿Quieres actualizar ahora?".
    final showPrompt = isBlocked ? false : widget.showPrompt;

    Widget? notes;
    if (releaseNotes != null) {
      notes = Padding(
        padding: const EdgeInsets.only(top: 15.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: cupertino
              ? CrossAxisAlignment.center
              : CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              messages.message(UpgraderMessage.releaseNotes) ?? '',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(releaseNotes),
          ],
        ),
      );
    }
    final textTitle = Text(title, key: const Key('upgrader.dialog.title'));
    final content = Container(
      constraints: const BoxConstraints(maxHeight: 400),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: cupertino
              ? CrossAxisAlignment.center
              : CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(message),
            if (showPrompt)
              Padding(
                padding: const EdgeInsets.only(top: 15.0),
                child: Text(messages.message(UpgraderMessage.prompt) ?? ''),
              ),
            if (notes != null) notes,
          ],
        ),
      ),
    );
    final actions = <Widget>[
      if (showIgnore)
        button(
          cupertino: cupertino,
          text: messages.message(UpgraderMessage.buttonTitleIgnore),
          context: context,
          onPressed: () => onUserIgnored(context, true),
          isDefaultAction: false,
        ),
      if (showLater)
        button(
          cupertino: cupertino,
          text: messages.message(UpgraderMessage.buttonTitleLater),
          context: context,
          onPressed: () => onUserLater(context, true),
          isDefaultAction: false,
        ),
      button(
        cupertino: cupertino,
        text: messages.message(UpgraderMessage.buttonTitleUpdate),
        context: context,
        onPressed: () => onUserUpdated(context, !widget.upgrader.blocked()),
        isDefaultAction: true,
      ),
    ];

    return cupertino
        ? CupertinoAlertDialog(
            key: key,
            title: textTitle,
            content: content,
            actions: actions,
          )
        : AlertDialog(
            key: key,
            title: textTitle,
            content: content,
            actions: actions,
          );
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
