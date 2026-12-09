import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice_101/core/theme/app_spacing.dart';
import 'package:notice_101/features/notices/presentation/providers/notices_controller.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_list.dart';
import 'package:notice_101/features/notices/presentation/widgets/notices_skeleton.dart';
import 'package:notice_101/features/notices/presentation/widgets/overflow_menu.dart';
import 'package:notice_101/features/notices/presentation/widgets/save_feedback.dart';
import 'package:notice_101/features/notices/presentation/widgets/state_view.dart';

class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notices = ref.watch(noticesControllerProvider);
    final unread = ref.watch(unreadCountProvider);
    final controller = ref.read(noticesControllerProvider.notifier);

    final hasNotices = notices.maybeWhen(
      data: (list) => list.isNotEmpty,
      orElse: () => false,
    );
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('notices.title'.tr()),
            const SizedBox(width: AppSpacing.sm),
            if (hasNotices) ...[
              const SizedBox(width: AppSpacing.sm),
              Badge.count(count: unread, isLabelVisible: unread > 0),
            ],
          ],
        ),
        actions: [
          if (hasNotices)
            TextButton(
              onPressed: unread > 0
                  ? () => runSave(ScaffoldMessenger.of(context), controller.markAllRead)
                  : null,
              child: Text('notices.mark_all_read'.tr()),
            ),
          const OverflowMenu(),
        ],
      ),
      body: notices.when(
        skipLoadingOnRefresh: false,
        loading: () => const NoticesSkeleton(),
        error: (_, __) => StateView(
          icon: Icons.warning_amber_rounded,
          isError: true,
          title: 'error.title'.tr(),
          message: 'error.message'.tr(),
          actionLabel: 'common.retry'.tr(),
          onAction: () => ref.invalidate(noticesControllerProvider),
        ),
        data: (list) => NoticeList(notices: list),
      ),
    );
  }
}
