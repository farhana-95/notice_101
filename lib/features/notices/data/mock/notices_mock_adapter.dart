import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:notice_101/core/debug/failure_switch.dart';

/// In-memory fake API behind Dio. Read flags live here for the session;
/// the repository additionally persists them locally.
class MockNoticesAdapter implements HttpClientAdapter {
  MockNoticesAdapter(this._failures);

  static const loadLatency = Duration(seconds: 5);
  static const saveLatency = Duration(milliseconds: 500);
  static const _asset = 'assets/data/notices.json';
  static final _savePath = RegExp(r'^/notices/([^/]+)/(read|unread)$');

  final FailureSwitch _failures;
  final _isRead = <String, bool>{};
  Map<String, dynamic>? _feed;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.path;
    final isGet = options.method == 'GET';

    // Read the debug switch when the request starts, so a save that is
    // already in flight cannot consume a failure meant for the next one.
    final shouldFail =
        isGet ? _failures.takeLoadFailure() : _failures.takeSaveFailure();

    await Future<void>.delayed(isGet ? loadLatency : saveLatency);
    final feed = await _loadFeed();

    if (shouldFail || !await _isOnline()) {
      return _response(500, {'error': 'mock'});
    }

    if (isGet && path == '/notices') {
      if (_failures.emptyList) {
        return _response(200, {
          'server_time': feed['server_time'],
          'notices': <Object>[],
        });
      }

      final notices = [
        for (final json in _noticeJson(feed))
          {...json, 'is_read': _isRead[json['id']]},
      ];
      final onlyUnread = options.queryParameters['filter'] == 'unread';
      return _response(200, {
        'server_time': feed['server_time'],
        'notices': onlyUnread
            ? notices.where((n) => n['is_read'] == false).toList()
            : notices,
      });
    }

    if (!isGet && path == '/notices/read-all') {
      final updated = _isRead.values.where((isRead) => !isRead).length;
      _isRead.updateAll((_, __) => true);
      return _response(200, {'updated': updated});
    }

    final match = _savePath.firstMatch(path);
    if (!isGet && match != null) {
      final id = match.group(1)!;
      final isRead = match.group(2) == 'read';
      _isRead[id] = isRead;
      return _response(200, {'id': id, 'is_read': isRead});
    }

    return _response(404, {'error': 'not_found'});
  }

  /// The data is local, so check the device is really online to make the
  /// brief's "turn off the internet" error test work.
  Future<bool> _isOnline() async {
    try {
      final result = await InternetAddress.lookup('example.com')
          .timeout(const Duration(seconds: 3));
      return result.isNotEmpty;
    } on Exception {
      return false;
    }
  }

  Future<Map<String, dynamic>> _loadFeed() async {
    if (_feed case final feed?) return feed;
    final feed =
        jsonDecode(await rootBundle.loadString(_asset)) as Map<String, dynamic>;
    for (final json in _noticeJson(feed)) {
      _isRead[json['id'] as String] = json['is_read'] as bool;
    }
    return _feed = feed;
  }

  List<Map<String, dynamic>> _noticeJson(Map<String, dynamic> feed) =>
      (feed['notices'] as List).cast<Map<String, dynamic>>();

  ResponseBody _response(int status, Map<String, dynamic> body) {
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
