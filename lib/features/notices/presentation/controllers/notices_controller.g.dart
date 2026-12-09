// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notices_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Holds the latest one-shot [NoticeUiEvent] for the screen to display a snackbar.

@ProviderFor(NoticeUiEventNotifier)
final noticeUiEventProvider = NoticeUiEventNotifierProvider._();

/// Holds the latest one-shot [NoticeUiEvent] for the screen to display a snackbar.
final class NoticeUiEventNotifierProvider
    extends $NotifierProvider<NoticeUiEventNotifier, NoticeUiEvent?> {
  /// Holds the latest one-shot [NoticeUiEvent] for the screen to display a snackbar.
  NoticeUiEventNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeUiEventProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeUiEventNotifierHash();

  @$internal
  @override
  NoticeUiEventNotifier create() => NoticeUiEventNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticeUiEvent? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticeUiEvent?>(value),
    );
  }
}

String _$noticeUiEventNotifierHash() =>
    r'e3d6377ea414004270ce4238fb7a6b78900d4315';

/// Holds the latest one-shot [NoticeUiEvent] for the screen to display a snackbar.

abstract class _$NoticeUiEventNotifier extends $Notifier<NoticeUiEvent?> {
  NoticeUiEvent? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<NoticeUiEvent?, NoticeUiEvent?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<NoticeUiEvent?, NoticeUiEvent?>,
              NoticeUiEvent?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Manages fetching, filtering, in-place expansion, and optimistic read updates.

@ProviderFor(NoticesController)
final noticesControllerProvider = NoticesControllerProvider._();

/// Manages fetching, filtering, in-place expansion, and optimistic read updates.
final class NoticesControllerProvider
    extends $AsyncNotifierProvider<NoticesController, NoticesViewState> {
  /// Manages fetching, filtering, in-place expansion, and optimistic read updates.
  NoticesControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticesControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesControllerHash();

  @$internal
  @override
  NoticesController create() => NoticesController();
}

String _$noticesControllerHash() => r'8f87bd69a95a2eb803aa8c5833cdb198371dc3d3';

/// Manages fetching, filtering, in-place expansion, and optimistic read updates.

abstract class _$NoticesController extends $AsyncNotifier<NoticesViewState> {
  FutureOr<NoticesViewState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<NoticesViewState>, NoticesViewState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<NoticesViewState>, NoticesViewState>,
              AsyncValue<NoticesViewState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
