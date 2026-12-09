import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice_101/core/debug/failure_switch.dart';

enum _MenuAction { language, failLoad, failSave }

/// Language switch, plus debug-only switches that fail the next load/save once.
class OverflowMenu extends ConsumerWidget {
  const OverflowMenu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopupMenuButton<_MenuAction>(
      onSelected: (action) {
        final failures = ref.read(failureSwitchProvider);
        switch (action) {
          case _MenuAction.language:
            final next = context.locale.languageCode == 'en' ? 'bn' : 'en';
            context.setLocale(Locale(next));
          case _MenuAction.failLoad:
            failures.failNextLoad = true;
          case _MenuAction.failSave:
            failures.failNextSave = true;
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem(
          value: _MenuAction.language,
          child: Text('menu.switch_language'.tr()),
        ),
        if (kDebugMode) ...[
          PopupMenuItem(
            value: _MenuAction.failLoad,
            child: Text('debug.fail_next_load'.tr()),
          ),
          PopupMenuItem(
            value: _MenuAction.failSave,
            child: Text('debug.fail_next_save'.tr()),
          ),
        ],
      ],
    );
  }
}
