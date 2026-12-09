import 'dart:convert';
import 'dart:typed_data';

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
  static final _readPath = RegExp(r'^/notices/([^/]+)/read$');

  final FailureSwitch _failures;
  final _readIds = <String>{};
  Map<String, dynamic>? _feed;

  @override
  Future<ResponseBody> fetch(
      RequestOptions options,
      Stream<Uint8List>? requestStream,
      Future<void>? cancelFuture,
      ) async {
    final path = options.path;
    final isGet = options.method == 'GET';


    final shouldFail =
    isGet ? _failures.takeLoadFailure() : _failures.takeSaveFailure();

    await Future<void>.delayed(isGet ? loadLatency : saveLatency);
    final feed = _feed ??=
    jsonDecode(await rootBundle.loadString(_asset)) as Map<String, dynamic>;
    final notices = [
      for (final json in (feed['notices'] as List).cast<Map<String, dynamic>>())
        {...json, 'is_read': json['is_read'] == true || _readIds.contains(json['id'])},
    ];

    if (shouldFail) return _response(500, {'error': 'mock'});

    if (isGet && path == '/notices') {
      final onlyUnread = options.queryParameters['filter'] == 'unread';
      return _response(200, {
        'server_time': feed['server_time'],
        'notices': onlyUnread
            ? notices.where((n) => n['is_read'] == false).toList()
            : notices,
      });
    }

    if (!isGet && path == '/notices/read-all') {
      final unread = notices.where((n) => n['is_read'] == false).toList();
      _readIds.addAll(unread.map((n) => n['id'] as String));
      return _response(200, {'updated': unread.length});
    }

    final id = _readPath.firstMatch(path)?.group(1);
    if (!isGet && id != null) {
      _readIds.add(id);
      return _response(200, {'id': id, 'is_read': true});
    }

    return _response(404, {'error': 'not_found'});
  }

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