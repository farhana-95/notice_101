import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/network/connectivity.dart';
import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/domain/notices_repository.dart';
import 'package:notice_101/features/notices/presentation/providers/notices_controller.dart';

class _FakeRepository implements NoticesRepository {
  bool failSaves = false;
  int markReadCalls = 0;

  final _notices = [
    Notice(
      id: 'a',
      category: NoticeCategory.exams,
      titleEn: 'Exam',
      titleBn: 'পরীক্ষা',
      bodyEn: 'Body',
      bodyBn: 'বিবরণ',
      publishedAt: DateTime(2026),
      isRead: false,
    ),
  ];

  @override
  Future<List<Notice>> fetchNotices() async => _notices;

  @override
  Future<void> markRead(String id) async {
    markReadCalls++;
    if (failSaves) throw Exception('save failed');
  }

  @override
  Future<void> markUnread(String id) async {
    if (failSaves) throw Exception('save failed');
  }

  @override
  Future<void> markAllRead(Set<String> ids) async {
    if (failSaves) throw Exception('save failed');
  }
}

void main() {
  late _FakeRepository repository;
  late ProviderContainer container;

  setUp(() async {
    repository = _FakeRepository();
    container = ProviderContainer(
      overrides: [
        noticesRepositoryProvider.overrideWithValue(repository),
        isOnlineProvider.overrideWith((ref) => Stream.value(true)),
      ],
    );
    addTearDown(container.dispose);
    container.listen(noticesControllerProvider, (_, __) {});
    await container.read(noticesControllerProvider.future);
  });

  bool isRead() =>
      container.read(noticesControllerProvider).requireValue.single.isRead;

  test('marks a notice read and the unread count drops', () async {
    final saved = await container
        .read(noticesControllerProvider.notifier)
        .setRead('a', isRead: true);

    expect(saved, isTrue);
    expect(isRead(), isTrue);
    expect(container.read(unreadCountProvider), 0);
  });

  test('rolls back to unread when the save fails', () async {
    repository.failSaves = true;

    final saved = await container
        .read(noticesControllerProvider.notifier)
        .setRead('a', isRead: true);

    expect(saved, isFalse);
    expect(isRead(), isFalse);
    expect(container.read(unreadCountProvider), 1);
  });

  test('a double tap saves only once', () async {
    final controller = container.read(noticesControllerProvider.notifier);

    await Future.wait([
      controller.setRead('a', isRead: true),
      controller.setRead('a', isRead: true),
    ]);

    expect(repository.markReadCalls, 1);
  });
}