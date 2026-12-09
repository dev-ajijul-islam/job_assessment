// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mock_failure_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Riverpod controller for deterministic one-shot failure simulation.

@ProviderFor(MockFailureController)
final mockFailureControllerProvider = MockFailureControllerProvider._();

/// Riverpod controller for deterministic one-shot failure simulation.
final class MockFailureControllerProvider
    extends $NotifierProvider<MockFailureController, MockFailureConfig> {
  /// Riverpod controller for deterministic one-shot failure simulation.
  MockFailureControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mockFailureControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mockFailureControllerHash();

  @$internal
  @override
  MockFailureController create() => MockFailureController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MockFailureConfig value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MockFailureConfig>(value),
    );
  }
}

String _$mockFailureControllerHash() =>
    r'd603d04ae314655e97ab5f3b631d96bd8037c694';

/// Riverpod controller for deterministic one-shot failure simulation.

abstract class _$MockFailureController extends $Notifier<MockFailureConfig> {
  MockFailureConfig build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<MockFailureConfig, MockFailureConfig>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<MockFailureConfig, MockFailureConfig>,
              MockFailureConfig,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
