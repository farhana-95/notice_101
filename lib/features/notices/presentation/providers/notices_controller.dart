import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/domain/notices_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:notice_101/core/network/connectivity.dart';

part 'notices_controller.g.dart';

@riverpod
class NoticesController extends _$NoticesController {
  final _saving = <String>{};
  var _savingAll = false;

  NoticesRepository get _repository => ref.read(noticesRepositoryProvider);

  @override
  Future<List<Notice>> build() {
    // Losing the connection shows the error state straight away.
    ref.listen(isOnlineProvider, (_, next) {
      if (next.valueOrNull == false) {
        state = AsyncError('offline', StackTrace.current);
      }
    });
    return _repository.fetchNotices();
  }

  Future<void> refresh() async {
    state = await AsyncValue.guard(_repository.fetchNotices);
  }

  /// Optimistically marks one notice read. Returns false if the save failed
  /// and the notice was rolled back to unread.
  Future<bool> setRead(String id, {required bool isRead}) async {
    final notice =
        (state.valueOrNull ?? []).where((n) => n.id == id).firstOrNull;
    if (notice == null || notice.isRead == isRead || !_saving.add(id))
      return true;

    _setRead({id}, isRead: isRead);
    try {
      await (isRead ? _repository.markRead(id) : _repository.markUnread(id));
      return true;
    } catch (_) {
      _setRead({id}, isRead: !isRead);
      return false;
    } finally {
      _saving.remove(id);
    }
  }

  /// Optimistically marks every unread notice read, with rollback on failure.
  Future<bool> markAllRead() async {
    final ids = {
      for (final n in state.valueOrNull ?? <Notice>[])
        if (!n.isRead) n.id,
    };
    if (ids.isEmpty || _savingAll) return true;

    _savingAll = true;
    _setRead(ids, isRead: true);
    try {
      await _repository.markAllRead(ids);
      return true;
    } catch (_) {
      _setRead(ids, isRead: false);
      return false;
    } finally {
      _savingAll = false;
    }
  }

  void _setRead(Set<String> ids, {required bool isRead}) {
    state = AsyncData([
      for (final n in state.valueOrNull ?? <Notice>[])
        ids.contains(n.id) ? n.copyWith(isRead: isRead) : n,
    ]);
  }
}

@riverpod
int unreadCount(Ref ref) {
  final notices = ref.watch(noticesControllerProvider).valueOrNull;
  return notices?.where((n) => !n.isRead).length ?? 0;
}
