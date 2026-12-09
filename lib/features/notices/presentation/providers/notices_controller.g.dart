// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notices_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$unreadCountHash() => r'50fd837971456807aab2f60107564a3114c14516';

/// See also [unreadCount].
@ProviderFor(unreadCount)
final unreadCountProvider = AutoDisposeProvider<int>.internal(
  unreadCount,
  name: r'unreadCountProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$unreadCountHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef UnreadCountRef = AutoDisposeProviderRef<int>;
String _$noticesControllerHash() => r'95a21587b7319fc4e5417554c4d0eaa3ee34d098';

/// See also [NoticesController].
@ProviderFor(NoticesController)
final noticesControllerProvider =
    AutoDisposeAsyncNotifierProvider<NoticesController, List<Notice>>.internal(
  NoticesController.new,
  name: r'noticesControllerProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$noticesControllerHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$NoticesController = AutoDisposeAsyncNotifier<List<Notice>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
