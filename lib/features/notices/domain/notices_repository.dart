import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notices_repository.g.dart';

abstract interface class NoticesRepository {
  Future<List<Notice>> fetchNotices();

  Future<void> markRead(String id);

  Future<void> markUnread(String id);

  Future<void> markAllRead(Set<String> ids);
}

/// Bound to the data-layer implementation in `main.dart` (composition root),
/// so the presentation layer never imports the data layer.
@Riverpod(keepAlive: true)
NoticesRepository noticesRepository(Ref ref) =>
    throw UnimplementedError('Override noticesRepositoryProvider in main()');
