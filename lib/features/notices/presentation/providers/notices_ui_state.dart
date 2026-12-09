import 'package:notice_101/features/notices/domain/notice_filter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notices_ui_state.g.dart';

@riverpod
class SelectedFilter extends _$SelectedFilter {
  @override
  NoticeFilter build() => NoticeFilter.all;

  void select(NoticeFilter filter) => state = filter;
}

@riverpod
class ExpandedNoticeId extends _$ExpandedNoticeId {
  @override
  String? build() => null;

  void toggle(String id) => state = state == id ? null : id;
}
