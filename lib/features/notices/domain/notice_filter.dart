import 'package:notice_101/features/notices/domain/notice.dart';

enum NoticeFilter {
  all,
  unread,
  exams,
  classes,
  general;

  bool matches(Notice notice) => switch (this) {
        all => true,
        unread => !notice.isRead,
        exams => notice.category == NoticeCategory.exams,
        classes => notice.category == NoticeCategory.classes,
        general => notice.category == NoticeCategory.general,
      };
}
