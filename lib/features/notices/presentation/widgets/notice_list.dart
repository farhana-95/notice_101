import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice_101/core/theme/app_spacing.dart';
import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/domain/notice_filter.dart';
import 'package:notice_101/features/notices/presentation/providers/notices_controller.dart';
import 'package:notice_101/features/notices/presentation/providers/notices_ui_state.dart';
import 'package:notice_101/features/notices/presentation/widgets/filter_chips.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_card.dart';
import 'package:notice_101/features/notices/presentation/widgets/save_feedback.dart';
import 'package:notice_101/features/notices/presentation/widgets/state_view.dart';

class NoticeList extends ConsumerWidget {
  const NoticeList({super.key, required this.notices});

  final List<Notice> notices;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(selectedFilterProvider);
    final expandedId = ref.watch(expandedNoticeIdProvider);
    final controller = ref.read(noticesControllerProvider.notifier);
    final visible = notices.where(filter.matches).toList();

    return Column(
      children: [
        if (notices.isNotEmpty)
          FilterChips(
            selected: filter,
            onSelected: ref.read(selectedFilterProvider.notifier).select,
          ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: controller.refresh,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                if (visible.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _emptyView(filter),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    sliver: SliverList.separated(
                      itemCount: visible.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: AppSpacing.sm + 4),
                      itemBuilder: (context, index) {
                        final notice = visible[index];
                        final messenger = ScaffoldMessenger.of(context);
                        return Dismissible(
                          key: ValueKey(notice.id),
                          background: _SwipeBackground(
                            isRead: notice.isRead,
                            alignment: Alignment.centerLeft,
                          ),
                          secondaryBackground: _SwipeBackground(
                            isRead: notice.isRead,
                            alignment: Alignment.centerRight,
                          ),
                          // Swiping toggles read state; the card never leaves the list.
                          confirmDismiss: (_) async {
                            _toggleRead(messenger, controller, notice);
                            return false;
                          },
                          child: NoticeCard(
                            notice: notice,
                            expanded: notice.id == expandedId,
                            onTap: () {
                              ref
                                  .read(expandedNoticeIdProvider.notifier)
                                  .toggle(notice.id);
                              // Only opening (not collapsing) marks the notice read.
                              if (notice.id != expandedId) {
                                runSave(
                                  messenger,
                                  () => controller.setRead(notice.id,
                                      isRead: true),
                                );
                              }
                            },
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _toggleRead(
    ScaffoldMessengerState messenger,
    NoticesController controller,
    Notice notice,
  ) {
    final toRead = !notice.isRead;
    runSave(
      messenger,
      () => controller.setRead(notice.id, isRead: toRead),
      undoMessage:
          (toRead ? 'notices.marked_read' : 'notices.marked_unread').tr(),
      undo: () => controller.setRead(notice.id, isRead: !toRead),
    );
  }

  Widget _emptyView(NoticeFilter filter) {
    if (notices.isEmpty) {
      return StateView(
        icon: Icons.campaign_outlined,
        title: 'empty.none_title'.tr(),
        message: 'empty.none_message'.tr(),
      );
    }
    if (filter == NoticeFilter.unread) {
      return StateView(
        icon: Icons.check_circle_outline,
        title: 'empty.caught_up_title'.tr(),
        message: 'empty.caught_up_message'.tr(),
      );
    }
    return StateView(
      icon: Icons.inbox_outlined,
      title: 'empty.category_title'.tr(),
      message: 'empty.category_message'.tr(),
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({required this.isRead, required this.alignment});

  final bool isRead;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isRead
                ? Icons.mark_email_unread_outlined
                : Icons.mark_email_read_outlined,
            color: scheme.onPrimaryContainer,
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            (isRead ? 'notices.mark_unread' : 'notices.mark_read').tr(),
            style: TextStyle(
              color: scheme.onPrimaryContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
