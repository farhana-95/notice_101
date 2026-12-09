import 'package:dio/dio.dart';
import 'package:notice_101/features/notices/data/notices_local_source.dart';
import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/domain/notices_repository.dart';

class NoticesRepositoryImpl implements NoticesRepository {
  NoticesRepositoryImpl(this._dio, this._local);

  final Dio _dio;
  final NoticesLocalSource _local;

  @override
  Future<List<Notice>> fetchNotices() async {
    final response = await _dio.get<Map<String, dynamic>>('/notices');
    final data = response.data!;

    // Align server timestamps with the device clock so relative times
    // ("2 h ago") are correct whatever clock the server reports.
    final serverTime = DateTime.parse(data['server_time'] as String);
    final shift = DateTime.now().difference(serverTime);
    final overrides = _local.readOverrides();

    final notices = [
      for (final json in (data['notices'] as List).cast<Map<String, dynamic>>())
        Notice.fromJson(json),
    ].map(
          (notice) => notice.copyWith(
        publishedAt: notice.publishedAt.add(shift),
        isRead: overrides[notice.id] ?? notice.isRead,
      ),
    );

    return notices.toList()
      ..sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
  }

  @override
  Future<void> markRead(String id) async {
    await _dio.post<void>('/notices/$id/read');
    await _local.saveRead([id], isRead: true);
  }

  @override
  Future<void> markUnread(String id) async {
    await _dio.post<void>('/notices/$id/unread');
    await _local.saveRead([id], isRead: false);
  }

  @override
  Future<void> markAllRead(Set<String> ids) async {
    await _dio.post<void>('/notices/read-all');
    await _local.saveRead(ids, isRead: true);
  }
}