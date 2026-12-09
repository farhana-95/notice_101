import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:notice_101/app/app.dart';
import 'package:notice_101/core/debug/failure_switch.dart';
import 'package:notice_101/features/notices/data/mock/notices_mock_adapter.dart';
import 'package:notice_101/features/notices/data/notices_local_source.dart';
import 'package:notice_101/features/notices/data/notices_repository_impl.dart';
import 'package:notice_101/features/notices/domain/notices_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await initializeDateFormatting();

  // Composition root: the only place that wires data implementations.
  final failures = FailureSwitch();
  final dio = Dio(BaseOptions(baseUrl: 'https://mock.notice101.app'))
    ..httpClientAdapter = MockNoticesAdapter(failures);
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        failureSwitchProvider.overrideWithValue(failures),
        noticesRepositoryProvider.overrideWithValue(
          NoticesRepositoryImpl(dio, NoticesLocalSource(prefs)),
        ),
      ],
      child: EasyLocalization(
        supportedLocales: const [Locale('en'), Locale('bn')],
        fallbackLocale: const Locale('en'),
        path: 'assets/translations',
        child: const App(),
      ),
    ),
  );
}
