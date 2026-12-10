import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice_101/core/debug/failure_switch.dart';

import '../providers/notices_controller.dart';

enum _MenuAction { language, failLoad, failSave, toggleEmpty }

/// Language switch, plus debug-only switches that fail the next load/save once.
class OverflowMenu extends ConsumerWidget {
  const OverflowMenu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final failures = ref.read(failureSwitchProvider);

    return PopupMenuButton<_MenuAction>(
      onSelected: (action) {
        switch (action) {
          case _MenuAction.language:
            final next = context.locale.languageCode == 'en' ? 'bn' : 'en';
            context.setLocale(Locale(next));
          case _MenuAction.failLoad:
            failures.failNextLoad = true;
          case _MenuAction.failSave:
            failures.failNextSave = true;
          case _MenuAction.toggleEmpty:
            failures.emptyList = !failures.emptyList;
            ref.invalidate(noticesControllerProvider);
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
          PopupMenuItem(
            value: _MenuAction.toggleEmpty,
            child: Text(
              (failures.emptyList ? 'debug.show_notices' : 'debug.show_empty')
                  .tr(),
            ),
          ),
        ],
      ],
    );
  }
}
