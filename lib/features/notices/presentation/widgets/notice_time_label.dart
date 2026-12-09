import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

String noticeTimeLabel(DateTime publishedAt, String locale) {
  final now = DateTime.now();
  final diff = now.difference(publishedAt);

  if (diff.inMinutes < 1) return 'time.just_now'.tr();
  if (diff.inHours < 1) {
    return 'time.minutes_ago'.tr(args: ['${diff.inMinutes}']);
  }
  if (diff.inHours < 24) return 'time.hours_ago'.tr(args: ['${diff.inHours}']);

  final local = publishedAt.toLocal();
  final days =
      DateUtils.dateOnly(now).difference(DateUtils.dateOnly(local)).inDays;
  if (days == 1) return 'time.yesterday'.tr();
  if (days < 7) return DateFormat.E(locale).format(local);
  return DateFormat.MMMd(locale).format(local);
}
