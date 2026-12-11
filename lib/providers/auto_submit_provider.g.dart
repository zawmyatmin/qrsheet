// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auto_submit_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Manages whether scanned QR codes are posted automatically or require manual submit.

@ProviderFor(AutoSubmit)
final autoSubmitProvider = AutoSubmitProvider._();

/// Manages whether scanned QR codes are posted automatically or require manual submit.
final class AutoSubmitProvider
    extends $AsyncNotifierProvider<AutoSubmit, bool> {
  /// Manages whether scanned QR codes are posted automatically or require manual submit.
  AutoSubmitProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'autoSubmitProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$autoSubmitHash();

  @$internal
  @override
  AutoSubmit create() => AutoSubmit();
}

String _$autoSubmitHash() => r'1c923ad40750902e693c2a16e64d41e653382fb4';

/// Manages whether scanned QR codes are posted automatically or require manual submit.

abstract class _$AutoSubmit extends $AsyncNotifier<bool> {
  FutureOr<bool> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<bool>, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<bool>, bool>,
              AsyncValue<bool>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
