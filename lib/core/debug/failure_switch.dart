import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'failure_switch.g.dart';

/// Debug switch that makes the next mock load or save fail exactly once.
class FailureSwitch {
  bool failNextLoad = false;
  bool failNextSave = false;
  bool emptyList = false;

  bool takeLoadFailure() {
    final shouldFail = failNextLoad;
    failNextLoad = false;
    return shouldFail;
  }

  bool takeSaveFailure() {
    final shouldFail = failNextSave;
    failNextSave = false;
    return shouldFail;
  }

  bool _take(bool value, void Function() reset) {
    reset();
    return value;
  }
}

@Riverpod(keepAlive: true)
FailureSwitch failureSwitch(Ref ref) => FailureSwitch();
