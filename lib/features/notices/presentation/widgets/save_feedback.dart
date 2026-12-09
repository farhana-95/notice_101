import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

const _snackBarDuration = Duration(seconds: 4);

/// Runs a save. On failure, shows a kind snackbar offering Retry. On success,
/// shows an Undo snackbar when [undo] is given.
Future<void> runSave(
    ScaffoldMessengerState messenger,
    Future<bool> Function() save, {
      String? undoMessage,
      Future<bool> Function()? undo,
    }) async {
  if (await save()) {
    if (undoMessage != null && undo != null) {
      _show(
        messenger,
        message: undoMessage,
        actionLabel: 'common.undo'.tr(),
        onAction: () => runSave(messenger, undo),
      );
    }
    return;
  }

  _show(
    messenger,
    message: 'notices.save_failed'.tr(),
    actionLabel: 'common.retry'.tr(),
    onAction: () => runSave(messenger, save, undoMessage: undoMessage, undo: undo),
  );
}

/// Shows a snackbar and closes it ourselves, because Flutter keeps
/// snackbars that have an action open on some devices (accessibility).
void _show(
    ScaffoldMessengerState messenger, {
      required String message,
      required String actionLabel,
      required VoidCallback onAction,
    }) {
  messenger.clearSnackBars();
  final controller = messenger.showSnackBar(
    SnackBar(
      content: Text(message),
      duration: _snackBarDuration,
      action: SnackBarAction(label: actionLabel, onPressed: onAction),
    ),
  );

  var closed = false;
  controller.closed.then((_) => closed = true);
  Future<void>.delayed(_snackBarDuration, () {
    if (!closed) controller.close();
  });
}