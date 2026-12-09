import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'mock_failure_controller.g.dart';

/// Holds one-shot failure simulation flags (no random errors).
class MockFailureConfig {
  const MockFailureConfig({
    this.failNextLoadOnce = false,
    this.failNextSaveOnce = false,
  });

  final bool failNextLoadOnce;
  final bool failNextSaveOnce;

  MockFailureConfig copyWith({bool? failNextLoadOnce, bool? failNextSaveOnce}) {
    return MockFailureConfig(
      failNextLoadOnce: failNextLoadOnce ?? this.failNextLoadOnce,
      failNextSaveOnce: failNextSaveOnce ?? this.failNextSaveOnce,
    );
  }

  bool get hasArmedFailure => failNextLoadOnce || failNextSaveOnce;
}

/// Riverpod controller for deterministic one-shot failure simulation.
@Riverpod(keepAlive: true)
class MockFailureController extends _$MockFailureController {
  @override
  MockFailureConfig build() => const MockFailureConfig();

  void armNextLoadFailure(bool enabled) {
    state = state.copyWith(failNextLoadOnce: enabled);
  }

  void armNextSaveFailure(bool enabled) {
    state = state.copyWith(failNextSaveOnce: enabled);
  }

  bool consumeLoadFailure() {
    if (!state.failNextLoadOnce) return false;
    state = state.copyWith(failNextLoadOnce: false);
    return true;
  }

  bool consumeSaveFailure() {
    if (!state.failNextSaveOnce) return false;
    state = state.copyWith(failNextSaveOnce: false);
    return true;
  }
}
