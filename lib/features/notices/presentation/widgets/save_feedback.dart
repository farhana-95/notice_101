import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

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
      messenger
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(undoMessage),
            action: SnackBarAction(
              label: 'common.undo'.tr(),
              onPressed: () => runSave(messenger, undo),
            ),
          ),
        );
    }
    return;
  }

  messenger
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text('notices.save_failed'.tr()),
        action: SnackBarAction(
          label: 'common.retry'.tr(),
          onPressed: () => runSave(
            messenger,
            save,
            undoMessage: undoMessage,
            undo: undo,
          ),
        ),
      ),
    );
}