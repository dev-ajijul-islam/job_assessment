// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mock_notices_api.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(mockNoticesInterceptor)
final mockNoticesInterceptorProvider = MockNoticesInterceptorProvider._();

final class MockNoticesInterceptorProvider
    extends
        $FunctionalProvider<
          MockNoticesInterceptor,
          MockNoticesInterceptor,
          MockNoticesInterceptor
        >
    with $Provider<MockNoticesInterceptor> {
  MockNoticesInterceptorProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mockNoticesInterceptorProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mockNoticesInterceptorHash();

  @$internal
  @override
  $ProviderElement<MockNoticesInterceptor> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  MockNoticesInterceptor create(Ref ref) {
    return mockNoticesInterceptor(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MockNoticesInterceptor value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MockNoticesInterceptor>(value),
    );
  }
}

String _$mockNoticesInterceptorHash() =>
    r'9f270bfddf7803bf5c3223d1a1b8d428e392863f';

@ProviderFor(noticesDio)
final noticesDioProvider = NoticesDioProvider._();

final class NoticesDioProvider extends $FunctionalProvider<Dio, Dio, Dio>
    with $Provider<Dio> {
  NoticesDioProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticesDioProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesDioHash();

  @$internal
  @override
  $ProviderElement<Dio> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Dio create(Ref ref) {
    return noticesDio(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Dio value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Dio>(value),
    );
  }
}

String _$noticesDioHash() => r'9750bde3225eae1c190f50b3063a3176e7be5927';
