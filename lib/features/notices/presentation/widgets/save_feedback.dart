import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// Runs a save and, if it fails, shows a kind snackbar offering Retry.
Future<void> runSave(
  ScaffoldMessengerState messenger,
  Future<bool> Function() save,
) async {
  if (await save()) return;
  messenger
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text('notices.save_failed'.tr()),
        action: SnackBarAction(
          label: 'common.retry'.tr(),
          onPressed: () => runSave(messenger, save),
        ),
      ),
    );
}
